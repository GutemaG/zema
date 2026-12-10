-- Importing again can replace the lyrics of songs already there.

-- import_songs(songs) as before, with [mode]: 'skip' (the default) leaves a
-- song already there as it is (`exists`); 'replace' puts the imported lyrics
-- (title, artist, sections, play order) in its place as a new lyrics
-- revision, as an edit would, so it can be undone and syncs that no longer
-- fit wait for a re-sync (`replaced`). Same lyrics, or a locked lyrics part,
-- leave it as it is (`exists`, with error `locked` for the latter). Its
-- recordings, syncs and translations are kept.
drop function public.import_songs(jsonb);

create function public.import_songs(songs jsonb, mode text default 'skip')
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  doc jsonb;
  song jsonb;
  error text;
  target text;
  base text;
  suffix integer;
  results jsonb := '[]';
  now_there jsonb;
begin
  perform public.require_moderator();
  if jsonb_typeof(songs) is distinct from 'array' or jsonb_array_length(songs) > 200
     or mode is null or mode not in ('skip', 'replace') then
    raise exception 'bad_payload' using errcode = '22023';
  end if;

  for doc in select * from jsonb_array_elements(songs) loop
    song := doc -> 'song';
    target := song ->> 'id';
    begin
      if octet_length(doc::text) > 262144 then
        raise exception 'payload_too_large';
      end if;
      error := public.contribution_error('new_song', null, null, doc - 'newId');
      if error is not null then
        raise exception '%', error;
      end if;

      if coalesce((doc ->> 'newId')::boolean, false) then
        select s.id into target from public.songs s
        where lower(btrim(s.title)) = lower(btrim(song ->> 'title'))
          and lower(coalesce(btrim(s.artist), '')) = lower(coalesce(btrim(song ->> 'artist'), ''))
        limit 1;
        if target is null then
          base := song ->> 'id';
          target := base;
          suffix := 2;
          while exists (select 1 from public.songs s where s.id = target) loop
            target := left(base, 120 - char_length('-' || suffix)) || '-' || suffix;
            suffix := suffix + 1;
          end loop;
          doc := jsonb_set(doc, '{song,id}', to_jsonb(target));
          if doc -> 'recordings' -> 0 is not null then
            doc := jsonb_set(doc, '{recordings,0,songId}', to_jsonb(target));
          end if;
        end if;
      end if;

      if exists (select 1 from public.songs s where s.id = target) then
        if mode = 'skip' then
          results := results || jsonb_build_object('id', target, 'result', 'exists');
          continue;
        end if;
        if exists (select 1 from public.parts p
                   where p.song_id = target and p.key = 'lyrics' and p.state = 'locked') then
          results := results || jsonb_build_object(
            'id', target, 'result', 'exists', 'error', 'locked');
          continue;
        end if;
        song := jsonb_strip_nulls(jsonb_set(song, '{id}', to_jsonb(target)));
        now_there := jsonb_strip_nulls(public.song_document(target) -> 'song');
        if now_there ->> 'title' = song ->> 'title'
           and now_there ->> 'artist' is not distinct from song ->> 'artist'
           and now_there -> 'sections' = song -> 'sections'
           and coalesce(now_there -> 'playOrder', '[]') = coalesce(song -> 'playOrder', '[]') then
          results := results || jsonb_build_object('id', target, 'result', 'exists');
          continue;
        end if;
        perform public.put_part(target, 'lyrics', song, null, auth.uid(), 'edit');
        results := results || jsonb_build_object('id', target, 'result', 'replaced');
        continue;
      end if;

      if doc -> 'recordings' -> 0 is not null
         and exists (select 1 from public.recordings r
           where r.id = doc -> 'recordings' -> 0 ->> 'id') then
        raise exception 'bad_recording';
      end if;
      perform public.seed_song(doc - 'newId', 'approved');
      perform public.record_missing_parts(target);
      results := results || jsonb_build_object('id', target, 'result', 'created');
    exception when others then
      results := results || jsonb_build_object(
        'id', song ->> 'id', 'result', 'failed', 'error', sqlerrm);
    end;
  end loop;
  return results;
end
$$;
revoke all on function public.import_songs from public, anon;
grant execute on function public.import_songs to authenticated;
