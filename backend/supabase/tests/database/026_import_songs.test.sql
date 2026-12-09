-- Moderators import songs from the admin site.
begin;
create extension if not exists pgtap with schema extensions;

select plan(12);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', 'a@example.com', '{}'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com', '{}');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

create function pg_temp.song(id text, title text, artist text default null)
returns jsonb language sql as $$
  select jsonb_build_object('song', jsonb_build_object(
    'id', id, 'title', title, 'artist', artist,
    'sections', jsonb_build_array(jsonb_build_object('id', 'v1', 'kind', 'verse',
      'lines', jsonb_build_array(jsonb_build_object('text', 'a'),
        jsonb_build_object('text', 'b')))),
    'playOrder', jsonb_build_array('v1')))
$$;
select public.seed_song(pg_temp.song('selam', 'Selam', 'Tewodros'));

create function pg_temp.act_as(user_id text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', user_id, 'role', 'authenticated')::text, true)
$$;

set local role authenticated;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select throws_ok($$ select public.import_songs('[]') $$, 'not_moderator',
  'only moderators import');

select pg_temp.act_as('00000000-0000-0000-0000-0000000000d1');
select throws_ok(
  format('select public.import_songs(%L)', (
    select jsonb_agg(pg_temp.song('s' || i, 'S')) from generate_series(1, 201) i)),
  'bad_payload', 'at most 200 a call');

create temp table result as select public.import_songs(jsonb_build_array(
  pg_temp.song('fikir', 'Fikir', 'Someone'),
  pg_temp.song('selam', 'Changed'),
  pg_temp.song('selam', ' selam ', 'TEWODROS') || '{"newId": true}',
  pg_temp.song('selam', 'Selam', 'Other') || '{"newId": true}',
  pg_temp.song('bad', ''),
  jsonb_build_object('song', jsonb_build_object('id', 'synced', 'title', 'Synced',
    'sections', jsonb_build_array(jsonb_build_object('id', 'v1', 'kind', 'verse',
      'lines', jsonb_build_array(jsonb_build_object('text', 'a')))), 'playOrder', '["v1"]'::jsonb),
    'recordings', jsonb_build_array(jsonb_build_object('id', 'synced-rec',
      'songId', 'synced', 'source', 'localFile', 'fileName', 'synced.lrc')),
    'timings', jsonb_build_array(jsonb_build_object('recordingId', 'synced-rec',
      'startsMs', jsonb_build_array(1000))))
)) as r;

select is((select r -> 0 from result), '{"id": "fikir", "result": "created"}',
  'a new song is created');
select is((select r -> 1 from result), '{"id": "selam", "result": "exists"}',
  'a taken id is left as it is');
select is((select title from public.songs where id = 'selam'), 'Selam',
  'the song already there is unchanged');
select is((select r -> 2 from result), '{"id": "selam", "result": "exists"}',
  'a made-up id finds the same title and artist');
select is((select r -> 3 from result), '{"id": "selam-2", "result": "created"}',
  'a made-up id that is taken gets a number');
select is((select r -> 4 ->> 'result' from result), 'failed', 'a bad song fails');
select is((select r -> 4 ->> 'error' from result), 'title_required',
  'with the contribution error');
select is((select r -> 5 from result), '{"id": "synced", "result": "created"}',
  'a synced song is created');
select is(public.get_song('synced') -> 'timings' -> 0 -> 'startsMs', '[1000]',
  'with its timing');
reset role;
select is((select count(*)::integer from public.part_revisions
  where song_id = 'fikir' and author_id is null), 1,
  'its lyrics are revision 1, credited to no one');

select * from finish();
rollback;
