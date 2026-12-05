-- Translations of songs' lyrics (intent 014): a song's lyrics in another language,
-- each written line's translation found by the line's text, so a correction that
-- keeps a line keeps its translation. One per song and language; contributors
-- send them as 'translation' contributions and moderators approve them, which
-- replaces the song's translation in that language. get_song serves them in the
-- song document as "translations": [{"language", "lines": [{"text",
-- "translation"}]}]; a change is a new version of the song, so phones fetch it.
--
-- The payload is {"translations": [one translation]} with song_id; lines the song
-- doesn't write are dropped when it is published.
--
-- Errors (adding to submit_contributions'):
--   22023  missing_translation, bad_language, empty_translation

create table public.song_translations (
  song_id public.slug not null references public.songs (id) on delete cascade,
  language text not null
    check (char_length(language) <= 35 and language ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'),
  lines jsonb not null check (jsonb_typeof(lines) = 'array'),
  updated_at timestamptz not null default now(),
  primary key (song_id, language)
);

create trigger song_translations_bump_version
  after insert or update or delete on public.song_translations
  for each row execute function public.bump_song_version_from_child();

-- Read through get_song only.
alter table public.song_translations enable row level security;

-- The first rule [translations] (a payload's list) breaks as a translation of
-- [song] (a document's song), or null.
create function public.translation_payload_error(translations jsonb, song jsonb)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  translation jsonb := translations -> 0;
  line jsonb;
  known text[];
  written integer := 0;
  matched integer := 0;
begin
  if translation is null then
    return 'missing_translation';
  end if;
  if jsonb_typeof(translation) <> 'object'
     or jsonb_typeof(translation -> 'lines') is distinct from 'array' then
    return 'bad_payload';
  end if;
  if jsonb_typeof(translation -> 'language') is distinct from 'string'
     or char_length(translation ->> 'language') > 35
     or (translation ->> 'language') !~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$' then
    return 'bad_language';
  end if;
  known := array(
    select btrim(l ->> 'text')
    from jsonb_array_elements(song -> 'sections') s,
      jsonb_array_elements(s -> 'lines') l);
  for line in select * from jsonb_array_elements(translation -> 'lines') loop
    if jsonb_typeof(line) <> 'object'
       or jsonb_typeof(line -> 'text') is distinct from 'string'
       or jsonb_typeof(line -> 'translation') is distinct from 'string'
       or btrim(line ->> 'translation') = '' then
      return 'bad_payload';
    end if;
    if char_length(line ->> 'text') > 500 or char_length(line ->> 'translation') > 500 then
      return 'field_too_long';
    end if;
    written := written + 1;
    if btrim(line ->> 'text') = any (known) then
      matched := matched + 1;
    end if;
  end loop;
  if written > 300 then
    return 'too_many_lines';
  end if;
  if matched = 0 then
    return 'empty_translation';
  end if;
  return null;
end
$$;

-- The lines of [translation] that song [target] writes, trimmed, in its order.
create function public.translation_lines(translation jsonb, target public.slug)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'text', btrim(x.line ->> 'text'),
    'translation', btrim(x.line ->> 'translation')
  ) order by x.position), '[]'::jsonb)
  from jsonb_array_elements(translation -> 'lines') with ordinality as x(line, position)
  where btrim(x.line ->> 'text') in (
    select btrim(l.text) from public.lines l where l.song_id = target)
$$;

revoke all on function public.translation_payload_error from public, anon, authenticated;
revoke all on function public.translation_lines from public, anon, authenticated;

create or replace function public.contribution_error(
  kind public.contribution_kind,
  song_id text,
  base_version integer,
  payload jsonb
)
returns text
language plpgsql
stable
set search_path = ''
as $$
declare
  song jsonb := payload -> 'song';
  recordings jsonb := payload -> 'recordings';
  timings jsonb := payload -> 'timings';
  translations jsonb := payload -> 'translations';
  recording jsonb;
  error text;
  current_version integer;
  stored public.recordings;
begin
  if jsonb_typeof(payload) is distinct from 'object'
     or jsonb_typeof(coalesce(song, '{}')) <> 'object'
     or jsonb_typeof(coalesce(recordings, '[]')) <> 'array'
     or jsonb_typeof(coalesce(timings, '[]')) <> 'array'
     or jsonb_array_length(coalesce(recordings, '[]')) > 1
     or jsonb_array_length(coalesce(timings, '[]')) > 1
     or jsonb_typeof(coalesce(translations, '[]')) <> 'array'
     or jsonb_array_length(coalesce(translations, '[]')) > 1
     or (kind <> 'translation' and translations is not null) then
    return 'bad_payload';
  end if;
  recording := recordings -> 0;

  if kind = 'new_song' then
    if song_id is not null then
      return 'song_not_allowed';
    end if;
    if base_version is not null then
      return 'bad_base_version';
    end if;
    if song is null then
      return 'missing_song';
    end if;
    error := public.song_payload_error(song);
    if error is not null then
      return error;
    end if;
    if recording is null then
      return case when timings -> 0 is null then null else 'missing_recording' end;
    end if;
    error := public.recording_payload_error(recording, song ->> 'id');
    if error is not null or timings -> 0 is null then
      return error;
    end if;
    return public.timing_payload_error(
      timings -> 0, recording ->> 'id', recording ->> 'source',
      (recording ->> 'durationMs')::integer, public.sung_line_count(song));
  end if;

  -- The other kinds change an approved song; an unknown and a hidden song get the
  -- same answer, as in submit_report.
  select s.version into current_version
  from public.songs s
  where s.id = song_id and s.status = 'approved';
  if current_version is null then
    return 'unknown_song';
  end if;

  if kind = 'edit_lyrics' then
    if base_version is null or base_version < 1 or base_version > current_version then
      return 'bad_base_version';
    end if;
    if song is null then
      return 'missing_song';
    end if;
    if recordings is not null or timings is not null
       or (song ->> 'id') is distinct from song_id then
      return 'bad_payload';
    end if;
    return public.song_payload_error(song);
  end if;

  if base_version is not null then
    return 'bad_base_version';
  end if;
  if song is not null then
    return 'bad_payload';
  end if;

  if kind = 'translation' then
    if recordings is not null or timings is not null then
      return 'bad_payload';
    end if;
    return public.translation_payload_error(
      translations, public.song_document(song_id) -> 'song');
  end if;

  if kind = 'recording' then
    if recording is null then
      return 'missing_recording';
    end if;
    error := public.recording_payload_error(recording, song_id);
    if error is not null then
      return error;
    end if;
    if exists (select 1 from public.recordings r where r.id = recording ->> 'id') then
      return 'bad_recording';
    end if;
    if timings -> 0 is null then
      return null;
    end if;
    return public.timing_payload_error(
      timings -> 0, recording ->> 'id', recording ->> 'source',
      (recording ->> 'durationMs')::integer,
      public.sung_line_count(public.song_document(song_id) -> 'song'));
  end if;

  -- sync_timing
  if recordings is not null then
    return 'bad_payload';
  end if;
  if timings -> 0 is null then
    return 'missing_timing';
  end if;
  select * into stored
  from public.recordings r
  where r.id = timings -> 0 ->> 'recordingId' and r.song_id = contribution_error.song_id;
  if stored.id is null then
    return 'unknown_recording';
  end if;
  return public.timing_payload_error(
    timings -> 0, stored.id, public.recording_source_name(stored.source),
    stored.duration_ms,
    public.sung_line_count(public.song_document(song_id) -> 'song'));
end
$$;


create or replace function public.publish_contribution(contribution contributions)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO ''
AS $$
declare
  payload jsonb := contribution.payload;
  song jsonb := payload -> 'song';
  recording jsonb := payload -> 'recordings' -> 0;
  timing jsonb := payload -> 'timings' -> 0;
  target text := contribution.song_id;
  base text;
  suffix integer := 2;
  sung integer;
begin
  perform public.check_contribution(
    contribution.kind, contribution.song_id, contribution.base_version, payload);
  if recording is not null
     and exists (select 1 from public.recordings r where r.id = recording ->> 'id') then
    raise exception 'bad_recording' using errcode = '22023';
  end if;

  if contribution.kind = 'translation' then
    insert into public.song_translations (song_id, language, lines)
    values (target, payload -> 'translations' -> 0 ->> 'language',
      public.translation_lines(payload -> 'translations' -> 0, target))
    on conflict (song_id, language) do update
      set lines = excluded.lines, updated_at = now();
    return target;
  end if;

  if contribution.kind = 'new_song' then
    base := song ->> 'id';
    target := base;
    while exists (select 1 from public.songs s where s.id = target) loop
      target := left(base, 120 - char_length('-' || suffix)) || '-' || suffix;
      suffix := suffix + 1;
    end loop;
    song := jsonb_set(song, '{id}', to_jsonb(target));
    song := jsonb_set(song, '{title}', to_jsonb(btrim(song ->> 'title')));
    payload := jsonb_set(payload, '{song}', song);
    if recording is not null then
      payload := jsonb_set(payload, '{recordings,0,songId}', to_jsonb(target));
    end if;
    perform public.seed_song(payload, 'approved');
    return target;
  end if;

  if contribution.kind = 'edit_lyrics' then
    update public.songs s
    set title = btrim(song ->> 'title'),
        transliteration = song ->> 'transliteration',
        artist = song ->> 'artist',
        album = song ->> 'album',
        genre = song ->> 'genre',
        year = (song ->> 'year')::smallint
    where s.id = target;
    -- Lines and the play order go with their sections.
    delete from public.sections s where s.song_id = target;
    insert into public.sections (song_id, id, kind, position)
    select target, s.value ->> 'id', (s.value ->> 'kind')::public.section_kind, s.ordinality - 1
    from jsonb_array_elements(song -> 'sections') with ordinality as s;
    insert into public.lines (song_id, section_id, position, text, transliteration)
    select target, s.value ->> 'id', l.ordinality - 1, l.value ->> 'text', l.value ->> 'transliteration'
    from jsonb_array_elements(song -> 'sections') with ordinality as s,
      jsonb_array_elements(s.value -> 'lines') with ordinality as l;
    insert into public.play_order (song_id, position, section_id)
    select target, p.ordinality - 1, p.value
    from jsonb_array_elements_text(song -> 'playOrder') with ordinality as p;
    -- Timings that no longer have one start per sung line can't be shown.
    sung := public.sung_line_count(song);
    delete from public.sync_timings t
    using public.recordings r
    where r.id = t.recording_id and r.song_id = target
      and cardinality(t.starts_ms) <> sung;
    return target;
  end if;

  if contribution.kind = 'recording' then
    insert into public.recordings
      (id, song_id, source, artist, duration_ms, youtube_id, file_name)
    values (recording ->> 'id', target,
      public.recording_source_from_name(recording ->> 'source'),
      recording ->> 'artist', (recording ->> 'durationMs')::integer,
      recording ->> 'youtubeId', recording ->> 'fileName');
  end if;

  -- recording (with its timing) and sync_timing
  if timing is not null then
    insert into public.sync_timings (recording_id, starts_ms)
    values (timing ->> 'recordingId',
      array(select jsonb_array_elements_text(timing -> 'startsMs')::integer))
    on conflict (recording_id) do update set starts_ms = excluded.starts_ms;
  end if;
  return target;
end
$$;


-- The song's document, with its translations when it has any.
create or replace function public.get_song(song_id text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select public.song_document(s.id) || coalesce((
    select jsonb_build_object('translations', jsonb_agg(
      jsonb_build_object('language', t.language, 'lines', t.lines)
      order by t.language))
    from public.song_translations t
    where t.song_id = s.id
    having count(*) > 0
  ), '{}'::jsonb)
  from public.songs s
  where s.id = get_song.song_id and s.status = 'approved'
$$;
