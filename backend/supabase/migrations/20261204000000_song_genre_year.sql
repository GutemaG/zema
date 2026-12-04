-- A song's genre and year (contribute Info tab): optional, shared with the
-- catalog like the album. Song documents carry them; corrections and new songs
-- set them; changing either is a new version of the song.

alter table public.songs
  add column genre text check (char_length(genre) between 1 and 200),
  add column year smallint check (year between 1000 and 2100);

CREATE OR REPLACE FUNCTION public.song_document(target slug)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $$
  select jsonb_strip_nulls(jsonb_build_object(
    'song', jsonb_build_object(
      'id', s.id,
      'title', s.title,
      'transliteration', s.transliteration,
      'artist', s.artist,
      'album', s.album,
      'genre', s.genre,
      'year', s.year,
      'sections', coalesce((
        select jsonb_agg(jsonb_build_object(
          'id', sec.id,
          'kind', sec.kind,
          'lines', coalesce((
            select jsonb_agg(jsonb_build_object(
              'text', l.text, 'transliteration', l.transliteration
            ) order by l.position)
            from public.lines l
            where l.song_id = s.id and l.section_id = sec.id
          ), '[]'::jsonb)
        ) order by sec.position)
        from public.sections sec where sec.song_id = s.id
      ), '[]'::jsonb),
      'playOrder', (
        select jsonb_agg(p.section_id order by p.position)
        from public.play_order p where p.song_id = s.id
      )
    ),
    'recordings', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', r.id,
        'songId', r.song_id,
        'source', public.recording_source_name(r.source),
        'artist', r.artist,
        'durationMs', r.duration_ms,
        'offsetMs', nullif(r.offset_ms, 0),
        'youtubeId', r.youtube_id,
        'fileName', r.file_name
      ) order by r.created_at, r.id)
      from public.recordings r where r.song_id = s.id
    ), '[]'::jsonb),
    'timings', coalesce((
      select jsonb_agg(jsonb_build_object(
        'recordingId', t.recording_id,
        'startsMs', to_jsonb(t.starts_ms)
      ) order by r.created_at, r.id)
      from public.sync_timings t
      join public.recordings r on r.id = t.recording_id
      where r.song_id = s.id
    ), '[]'::jsonb)
  ))
  from public.songs s
  where s.id = target
$$;

CREATE OR REPLACE FUNCTION public.song_payload_error(song jsonb)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $$
declare
  section jsonb;
  line jsonb;
  entry jsonb;
  ids text[] := '{}';
  written integer := 0;
begin
  if jsonb_typeof(song) is distinct from 'object' then
    return 'bad_payload';
  end if;
  if jsonb_typeof(song -> 'id') is distinct from 'string'
     or (song ->> 'id') !~ '^[a-z0-9]+(-[a-z0-9]+)*$'
     or char_length(song ->> 'id') > 120 then
    return 'bad_payload';
  end if;
  if song -> 'title' is not null and jsonb_typeof(song -> 'title') <> 'string' then
    return 'bad_payload';
  end if;
  if coalesce(btrim(song ->> 'title'), '') = '' then
    return 'title_required';
  end if;
  if char_length(btrim(song ->> 'title')) > 200 then
    return 'title_too_long';
  end if;
  if not (public.is_optional_text(song -> 'transliteration', 200)
      and public.is_optional_text(song -> 'artist', 200)
      and public.is_optional_text(song -> 'album', 200)
      and public.is_optional_text(song -> 'genre', 200)) then
    return case
      when jsonb_typeof(coalesce(song -> 'transliteration', 'null')) not in ('string', 'null')
        or jsonb_typeof(coalesce(song -> 'artist', 'null')) not in ('string', 'null')
        or jsonb_typeof(coalesce(song -> 'album', 'null')) not in ('string', 'null')
        or jsonb_typeof(coalesce(song -> 'genre', 'null')) not in ('string', 'null')
      then 'bad_payload' else 'field_too_long' end;
  end if;
  if coalesce(jsonb_typeof(song -> 'year'), 'null') <> 'null'
     and (jsonb_typeof(song -> 'year') <> 'number'
       or (song ->> 'year') !~ '^[0-9]{4}$'
       or (song ->> 'year')::integer not between 1000 and 2100) then
    return 'bad_payload';
  end if;

  if song -> 'sections' is null or jsonb_typeof(song -> 'sections') = 'null' then
    return 'no_sections';
  end if;
  if jsonb_typeof(song -> 'sections') <> 'array' then
    return 'bad_payload';
  end if;
  if jsonb_array_length(song -> 'sections') = 0 then
    return 'no_sections';
  end if;
  for section in select * from jsonb_array_elements(song -> 'sections') loop
    if jsonb_typeof(section) <> 'object'
       or jsonb_typeof(section -> 'id') is distinct from 'string'
       or coalesce(section ->> 'id', '') = ''
       or char_length(section ->> 'id') > 120
       or (section ->> 'id') = any (ids)
       or coalesce(section ->> 'kind', '') not in ('verse', 'chorus', 'bridge', 'other') then
      return 'bad_section';
    end if;
    ids := ids || (section ->> 'id');
    if jsonb_typeof(section -> 'lines') is distinct from 'array' then
      return case when section -> 'lines' is null then 'empty_section' else 'bad_payload' end;
    end if;
    if jsonb_array_length(section -> 'lines') = 0 then
      return 'empty_section';
    end if;
    for line in select * from jsonb_array_elements(section -> 'lines') loop
      if jsonb_typeof(line) <> 'object'
         or jsonb_typeof(line -> 'text') is distinct from 'string'
         or not public.is_optional_text(line -> 'transliteration', 500) then
        return 'bad_payload';
      end if;
      if btrim(line ->> 'text') = '' then
        return 'empty_section';
      end if;
      if char_length(line ->> 'text') > 500 then
        return 'field_too_long';
      end if;
      written := written + 1;
    end loop;
  end loop;
  if written > 300 then
    return 'too_many_lines';
  end if;

  if song -> 'playOrder' is null or jsonb_typeof(song -> 'playOrder') = 'null' then
    return 'play_order_empty';
  end if;
  if jsonb_typeof(song -> 'playOrder') <> 'array' then
    return 'bad_payload';
  end if;
  if jsonb_array_length(song -> 'playOrder') = 0 then
    return 'play_order_empty';
  end if;
  for entry in select * from jsonb_array_elements(song -> 'playOrder') loop
    if jsonb_typeof(entry) <> 'string' then
      return 'bad_payload';
    end if;
    if not ((entry #>> '{}') = any (ids)) then
      return 'play_order_unknown_section';
    end if;
  end loop;
  return null;
end
$$;

CREATE OR REPLACE FUNCTION public.seed_song(doc jsonb, status song_status DEFAULT 'approved'::song_status)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO ''
AS $$
declare
  song jsonb := doc -> 'song';
  target public.slug := song ->> 'id';
  existed boolean;
  recording jsonb;
  timing jsonb;
  sung integer := 0;
  order_ids text[];
begin
  if song is null or target is null or coalesce(trim(song ->> 'title'), '') = '' then
    raise exception 'A song document needs song.id and song.title' using errcode = '22023';
  end if;
  if jsonb_typeof(song -> 'sections') is distinct from 'array' then
    raise exception 'Song % has no sections list', target using errcode = '22023';
  end if;

  -- One start per sung line, for every timing.
  order_ids := coalesce(
    array(select jsonb_array_elements_text(song -> 'playOrder')),
    array(select s ->> 'id' from jsonb_array_elements(song -> 'sections') s)
  );
  if cardinality(order_ids) = 0 then
    order_ids := array(select s ->> 'id' from jsonb_array_elements(song -> 'sections') s);
  end if;
  select coalesce(sum(jsonb_array_length(s -> 'lines')), 0) into sung
  from unnest(order_ids) as o(id)
  join jsonb_array_elements(song -> 'sections') as s on s ->> 'id' = o.id;
  for timing in select * from jsonb_array_elements(coalesce(doc -> 'timings', '[]')) loop
    if jsonb_array_length(timing -> 'startsMs') <> sung then
      raise exception 'Timing % has % starts for % sung lines of %',
        timing ->> 'recordingId', jsonb_array_length(timing -> 'startsMs'), sung, target
        using errcode = '22023';
    end if;
  end loop;

  select exists (select 1 from public.songs s where s.id = target) into existed;
  if existed and public.song_document(target) = jsonb_strip_nulls(doc) then
    if (select s.status from public.songs s where s.id = target) = status then
      return 'unchanged';
    end if;
    update public.songs s set status = seed_song.status where s.id = target;
    return 'updated';
  end if;

  insert into public.songs (id, title, transliteration, artist, album, genre, year, status)
  values (target, song ->> 'title', song ->> 'transliteration', song ->> 'artist',
    song ->> 'album', song ->> 'genre', (song ->> 'year')::smallint, status)
  on conflict (id) do update set
    title = excluded.title,
    transliteration = excluded.transliteration,
    artist = excluded.artist,
    album = excluded.album,
    genre = excluded.genre,
    year = excluded.year,
    status = excluded.status;

  delete from public.sections s where s.song_id = target;
  delete from public.recordings r where r.song_id = target;

  insert into public.sections (song_id, id, kind, position)
  select target, s.value ->> 'id', (s.value ->> 'kind')::public.section_kind, s.ordinality - 1
  from jsonb_array_elements(song -> 'sections') with ordinality as s;
  insert into public.lines (song_id, section_id, position, text, transliteration)
  select target, s.value ->> 'id', l.ordinality - 1, l.value ->> 'text', l.value ->> 'transliteration'
  from jsonb_array_elements(song -> 'sections') with ordinality as s,
    jsonb_array_elements(s.value -> 'lines') with ordinality as l;
  insert into public.play_order (song_id, position, section_id)
  select target, p.ordinality - 1, p.value
  from jsonb_array_elements_text(coalesce(song -> 'playOrder', '[]')) with ordinality as p;

  for recording in select * from jsonb_array_elements(coalesce(doc -> 'recordings', '[]')) loop
    insert into public.recordings
      (id, song_id, source, artist, duration_ms, offset_ms, youtube_id, file_name)
    values (recording ->> 'id', target,
      public.recording_source_from_name(recording ->> 'source'),
      recording ->> 'artist', (recording ->> 'durationMs')::integer,
      coalesce((recording ->> 'offsetMs')::integer, 0),
      recording ->> 'youtubeId', recording ->> 'fileName');
  end loop;
  insert into public.sync_timings (recording_id, starts_ms)
  select t ->> 'recordingId', array(select jsonb_array_elements_text(t -> 'startsMs')::integer)
  from jsonb_array_elements(coalesce(doc -> 'timings', '[]')) as t;

  return case when existed then 'updated' else 'created' end;
end
$$;

CREATE OR REPLACE FUNCTION public.publish_contribution(contribution contributions)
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

CREATE OR REPLACE FUNCTION public.songs_before_update()
 RETURNS trigger
 LANGUAGE plpgsql
AS $$
begin
  if (new.title, new.transliteration, new.artist, new.album, new.genre, new.year)
      is distinct from (old.title, old.transliteration, old.artist, old.album, old.genre, old.year)
     and new.version = old.version then
    new.version := old.version + 1;
  end if;
  if new.status = 'approved' and old.status is distinct from 'approved'
     and (old.status is distinct from 'hidden' or old.approved_at is null) then
    new.approved_at := now();
  end if;
  new.updated_at := now();
  return new;
end
$$;
