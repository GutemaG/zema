-- Importing again replaces the lyrics of songs already there, when asked.
begin;
create extension if not exists pgtap with schema extensions;

select plan(11);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com', '{}');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

create function pg_temp.song(id text, title text, artist text, lines text[])
returns jsonb language sql as $$
  select jsonb_build_object('song', jsonb_build_object(
    'id', id, 'title', title, 'artist', artist,
    'sections', jsonb_build_array(jsonb_build_object('id', 'v1', 'kind', 'verse',
      'lines', (select jsonb_agg(jsonb_build_object('text', l)) from unnest(lines) l))),
    'playOrder', jsonb_build_array('v1')))
$$;

select set_config('request.jwt.claims',
  json_build_object('sub', '00000000-0000-0000-0000-0000000000d1', 'role', 'authenticated')::text, true);
set local role authenticated;

select is(public.import_songs(jsonb_build_array(
    pg_temp.song('eotc-1', 'Selam', 'Tewodros', array['a', 'b']),
    pg_temp.song('eotc-2', 'Fikir', null, array['c']),
    pg_temp.song('eotc-3', 'Tesfa', null, array['d']))) -> 0 ->> 'result',
  'created', 'songs are imported');

select throws_ok($$ select public.import_songs('[]', 'overwrite') $$, 'bad_payload',
  'the mode is skip or replace');

select is(public.import_songs(jsonb_build_array(
    pg_temp.song('eotc-1', 'Selam', 'Tewodros', array['a', 'b', 'b']))) -> 0,
  '{"id": "eotc-1", "result": "exists"}', 'by default a song already there is skipped');
select is(jsonb_array_length(public.get_song('eotc-1') -> 'song' -> 'sections' -> 0 -> 'lines'), 2,
  'and left as it is');

reset role;
update public.parts set state = 'locked' where song_id = 'eotc-3' and key = 'lyrics';
set local role authenticated;

create temp table result as select public.import_songs(jsonb_build_array(
  pg_temp.song('eotc-1', 'Selam!', 'Tewodros', array['a', 'b', 'b']),
  pg_temp.song('eotc-2', 'Fikir', null, array['c']),
  pg_temp.song('eotc-3', 'Tesfa', null, array['changed']),
  pg_temp.song('eotc-4', 'New', null, array['e'])), 'replace') as r;

select is((select r -> 0 from result), '{"id": "eotc-1", "result": "replaced"}',
  'replace puts the new lyrics in');
select is(public.get_song('eotc-1') -> 'song' ->> 'title', 'Selam!', 'with the new title');
select is(jsonb_array_length(public.get_song('eotc-1') -> 'song' -> 'sections' -> 0 -> 'lines'), 3,
  'and the new lines');
select is((select r -> 1 from result), '{"id": "eotc-2", "result": "exists"}',
  'the same lyrics are left as they are');
select is((select r -> 2 from result), '{"id": "eotc-3", "result": "exists", "error": "locked"}',
  'locked lyrics are left as they are');
select is((select r -> 3 from result), '{"id": "eotc-4", "result": "created"}',
  'a new song is still created');

reset role;
select results_eq(
  $$ select number, source from public.part_revisions
     where song_id = 'eotc-1' and key = 'lyrics' order by number $$,
  $$ values (1, 'move'), (2, 'edit') $$,
  'the replaced lyrics are a new revision, so they can be undone');

select * from finish();
rollback;
