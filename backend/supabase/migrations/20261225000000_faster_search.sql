-- search_songs, with the same results for less work. On the full catalog
-- (3,300 songs, 130,000 lines) it could take longer than the API's 3 seconds:
--
-- - the planner expected 20 million word matches and spilled to disk;
-- - a short query matches tens of thousands of lines, and each line's song and
--   section were looked up before the best songs were known.
--
-- Now the best songs are chosen first, from an index that holds everything
-- needed, and only their lines are looked at closely. Weak word matches (under
-- 0.5), which are most of them, are left out at first: they only matter for
-- the few entries whose other words nearly reach the threshold.

create index search_entries_song_of_idx
  on public.search_entries (id) include (song_id);

create or replace function public.search_songs(query text, max_results integer default 20)
returns table (
  song_id text,
  title text,
  transliteration text,
  artist text,
  score double precision,
  line_text text,
  line_transliteration text
)
language plpgsql
stable
security definer
set search_path = ''
set work_mem = '16MB'
as $$
declare
  query_words text[] := public.zema_search_words(query);
  query_skeletons text[] := public.zema_skeletons(query_words);
  n integer := cardinality(query_words);
  threshold double precision := public.zema_match_threshold();
  -- An entry reaches the threshold t only if every query word scores at least
  -- t·n − (n − 1) in it (the others can add at most 1 each): 0.75 for one word
  -- and 0.5 for two, so nothing weaker counts. With more words it can.
  strong double precision := greatest(threshold * n - (n - 1), 0.5);
  -- Per query word, what a match that was left out as weak could still add. Only
  -- near spellings score under 0.5, and those need three consonants.
  allowances double precision[] := array(
    select case when n > 2 and length(k) >= 3 then 0.5 else 0.0 end
    from unnest(query_skeletons) with ordinality as x(k, i) order by i
  );
  allowance double precision := (select sum(a) from unnest(allowances) as a);
begin
  if n = 0 then
    return;
  end if;
  return query
  with useful as materialized (
    -- Each query word against each distinct word in the catalog, scored once.
    select ws.i, ws.word, ws.s
    from (
      select q.i, v.word, public.zema_word_score(q.word, q.skeleton, v.word, v.skeleton) as s
      from unnest(query_words, query_skeletons) with ordinality as q(word, skeleton, i)
      cross join public.search_vocab v
      offset 0 -- Keeps the score from being worked out once per condition.
    ) ws
    where ws.s >= strong
  ),
  entry_best as (
    select ew.entry_id, u.i, max(u.s) as best
    from useful u
    join public.search_entry_words ew on ew.word = u.word
    group by ew.entry_id, u.i
  ),
  candidates as materialized (
    -- Entries that reach the threshold if their missing words add all they
    -- can (with a little room for rounding).
    select eb.entry_id, sum(eb.best order by eb.i) / n as s,
      sum(allowances[eb.i]) < allowance as incomplete
    from entry_best eb
    group by eb.entry_id
    having sum(eb.best) + allowance - sum(allowances[eb.i]) >= threshold * n - 1e-9
  ),
  entry_scores as materialized (
    select c.entry_id, c.s from candidates c where not c.incomplete and c.s >= threshold
    union all
    select x.entry_id, x.s
    from (
      select c.entry_id,
        public.zema_match_score(query_words, query_skeletons, e.words, e.skeletons) as s
      from candidates c
      join public.search_entries e on e.id = c.entry_id
      where c.incomplete
      offset 0
    ) x
    where x.s >= threshold
  ),
  song_scores as (
    select e.song_id, max(es.s) as s
    from entry_scores es
    join public.search_entries e on e.id = es.entry_id
    group by e.song_id
  ),
  top as materialized (
    select so.id, so.title, so.transliteration, so.artist, ss.s
    from song_scores ss
    join public.songs so on so.id = ss.song_id and so.status = 'approved'
    order by ss.s desc, so.id collate "C"
    limit greatest(max_results, 0)
  ),
  top_entries as materialized (
    select t.id as song_id, t.s, e.id, e.section_id, e.line_position
    from top t
    join public.search_entries e on e.song_id = t.id
  ),
  best as (
    -- The title wins ties; then the earliest line, as zema_core keeps the
    -- first best line.
    select distinct on (e.song_id) e.song_id, e.section_id, e.line_position
    from top_entries e
    join entry_scores es on es.entry_id = e.id and es.s = e.s
    left join public.sections sec on sec.song_id = e.song_id and sec.id = e.section_id
    order by e.song_id, (e.section_id is not null), sec.position, e.line_position
  )
  select t.id::text, t.title, t.transliteration, t.artist, t.s,
    l.text, l.transliteration
  from top t
  join best b on b.song_id = t.id
  left join public.lines l
    on l.song_id = t.id and l.section_id = b.section_id and l.position = b.line_position
  order by t.s desc, t.id collate "C";
end
$$;
