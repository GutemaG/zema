-- A song's genre and year: in its document, set by new songs and corrections,
-- checked, and a new version when they change.
begin;
create extension if not exists pgtap with schema extensions;

select plan(7);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'a@example.com'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000d1", "role": "authenticated"}';

create function pg_temp.song(extra jsonb default '{}') returns jsonb language sql as $$
  select jsonb_build_object(
    'id', 'gy-song', 'title', 'Selam',
    'sections', jsonb_build_array(
      jsonb_build_object('id', 'v', 'kind', 'verse', 'lines',
        jsonb_build_array(jsonb_build_object('text', 'a')))),
    'playOrder', jsonb_build_array('v')) || extra
$$;

select public.seed_song(jsonb_build_object(
  'song', pg_temp.song('{"genre": "Mezmur", "year": 2004}')));

select is(public.song_document('gy-song') -> 'song' ->> 'genre', 'Mezmur',
  'the document carries the genre');
select is((public.song_document('gy-song') -> 'song' ->> 'year')::int, 2004,
  'and the year');

select is(public.song_payload_error(pg_temp.song('{"year": 99}')), 'bad_payload',
  'a year that is not four digits is refused');
select is(public.song_payload_error(pg_temp.song(jsonb_build_object('genre', repeat('g', 201)))),
  'field_too_long', 'a genre over 200 characters is refused');
select is(public.song_payload_error(pg_temp.song('{"genre": "Mezmur", "year": 2004}')), null,
  'a genre and a year are fine');

create function pg_temp.correct(song jsonb) returns uuid language sql as $$
  insert into public.contributions (author_id, kind, payload, song_id, base_version)
  values ('00000000-0000-0000-0000-0000000000a1', 'edit_lyrics',
    jsonb_build_object('song', song), 'gy-song',
    (select version from public.songs where id = 'gy-song'))
  returning id
$$;

select lives_ok(
  $$ select public.review_contribution(
       pg_temp.correct(pg_temp.song('{"genre": "Wereb", "year": 2010}')), 'approved') $$,
  'a correction of the genre and year is approved');

select is((select (genre, year)::text from public.songs where id = 'gy-song'), '(Wereb,2010)',
  'the correction set them');

select * from finish();
rollback;
