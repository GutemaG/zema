-- Translations: checked when sent, published on approval (only the song's
-- lines), served by get_song, one per language, and a new version of the song.
begin;
create extension if not exists pgtap with schema extensions;

select plan(12);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'a@example.com'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

select public.seed_song(jsonb_build_object('song', jsonb_build_object(
  'id', 'tr-song', 'title', 'Selam',
  'sections', jsonb_build_array(
    jsonb_build_object('id', 'v', 'kind', 'verse', 'lines', jsonb_build_array(
      jsonb_build_object('text', 'ሰላም ለዚህ ቤት'),
      jsonb_build_object('text', 'ሰላም ለእናንተ')))),
  'playOrder', jsonb_build_array('v'))));

create function pg_temp.payload(language text, lines jsonb) returns jsonb language sql as $$
  select jsonb_build_object('translations', jsonb_build_array(
    jsonb_build_object('language', language, 'lines', lines)))
$$;

create function pg_temp.error(payload jsonb) returns text language sql as $$
  select public.contribution_error('translation', 'tr-song', null, payload)
$$;

select is(pg_temp.error(pg_temp.payload('en', '[{"text": "ሰላም ለዚህ ቤት", "translation": "Peace to this house"}]')),
  null, 'a translation of a line of the song is fine');
select is(pg_temp.error('{}'), 'missing_translation', 'a translation is needed');
select is(pg_temp.error(pg_temp.payload('English', '[{"text": "ሰላም ለዚህ ቤት", "translation": "x"}]')),
  'bad_language', 'the language is a code');
select is(pg_temp.error(pg_temp.payload('en', '[{"text": "other", "translation": "x"}]')),
  'empty_translation', 'at least one line must be the song''s');
select is(pg_temp.error(pg_temp.payload('en', '[{"text": "ሰላም ለዚህ ቤት", "translation": " "}]')),
  'bad_payload', 'a blank translation is refused');
select is(public.contribution_error('sync_timing', 'tr-song', null,
    pg_temp.payload('en', '[]') || '{"timings": []}'),
  'bad_payload', 'other kinds carry no translations');

set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000a1", "role": "authenticated"}';
create temp table sent as select public.submit_contribution('translation',
  pg_temp.payload('en', '[{"text": "ሰላም ለዚህ ቤት ", "translation": " Peace to this house"},
                         {"text": "gone", "translation": "Gone"}]'), 'tr-song') as id;
select is((public.get_song('tr-song') ? 'translations'), false,
  'nothing shows before approval');

create temp table before as select version from public.songs where id = 'tr-song';
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000d1", "role": "authenticated"}';
select lives_ok($$ select public.review_contribution((select id from sent), 'approved') $$,
  'a moderator approves it');

select is(public.get_song('tr-song') -> 'translations',
  '[{"language": "en", "lines": [{"text": "ሰላም ለዚህ ቤት", "translation": "Peace to this house"}]}]'::jsonb,
  'get_song serves it, trimmed, with only the song''s lines');
select cmp_ok((select version from public.songs where id = 'tr-song'), '>',
  (select version from before), 'the song has a new version');

insert into public.contributions (author_id, kind, payload, song_id) values
  ('00000000-0000-0000-0000-0000000000a1', 'translation',
   pg_temp.payload('en', '[{"text": "ሰላም ለእናንተ", "translation": "Peace to you"}]'), 'tr-song');
select public.review_contribution(
  (select id from public.contributions where payload::text like '%Peace to you%'), 'approved');
select is(public.get_song('tr-song') #>> '{translations,0,lines,0,translation}', 'Peace to you',
  'a newer translation in the language replaces it');
select is((select count(*)::int from public.song_translations where song_id = 'tr-song'), 1,
  'one per language');

select * from finish();
rollback;
