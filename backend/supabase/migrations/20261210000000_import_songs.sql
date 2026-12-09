-- Moderators add songs in bulk from the admin site's Import page.

-- Adds each of [songs] (`[{song, recordings?, timings?, newId?}]`, the shape of
-- a new-song contribution) to the catalog, approved, and returns one
-- `{id, result, error?}` per song in order: `created`; `exists` when a song
-- with its id (or, for an id the importer made up, `newId`, with its title
-- and artist) is already there, which is left as it is; or `failed` with the
-- contribution error code. A made-up id that is taken gets a number. At most
-- 200 songs a call.
create function public.import_songs(songs jsonb)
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
begin
  perform public.require_moderator();
  if jsonb_typeof(songs) is distinct from 'array' or jsonb_array_length(songs) > 200 then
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
        if target is not null then
          results := results || jsonb_build_object('id', target, 'result', 'exists');
          continue;
        end if;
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
      elsif exists (select 1 from public.songs s where s.id = target) then
        results := results || jsonb_build_object('id', target, 'result', 'exists');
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
