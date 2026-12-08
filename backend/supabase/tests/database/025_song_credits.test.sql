-- song_credits: who made each part of a song.
begin;
create extension if not exists pgtap with schema extensions;

select plan(6);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', 'abebe@example.com',
    '{"full_name": "Abebe", "avatar_url": "https://example.com/a.png"}'),
  ('00000000-0000-0000-0000-0000000000b1', 'sara@example.com', '{"full_name": "Sara"}');

select public.seed_song(jsonb_build_object(
  'song', jsonb_build_object('id', 'selam', 'title', 'Selam',
    'sections', jsonb_build_array(jsonb_build_object('id', 'v', 'kind', 'verse',
      'lines', jsonb_build_array(jsonb_build_object('text', 'a')))),
    'playOrder', jsonb_build_array('v'))));
select public.record_missing_parts('selam');
insert into public.parts (song_id, key, state) values ('selam', 'translation:en', 'locked');

insert into public.part_revisions (song_id, key, number, content, source, author_id, song_version, undone_at) values
  ('selam', 'lyrics', 2, '{}', 'edit', '00000000-0000-0000-0000-0000000000b1', 1, null),
  ('selam', 'lyrics', 3, '{}', 'edit', '00000000-0000-0000-0000-0000000000a1', 1, null),
  ('selam', 'lyrics', 4, '{}', 'edit', '00000000-0000-0000-0000-0000000000b1', 1, null),
  ('selam', 'translation:en', 1, '{}', 'move', '00000000-0000-0000-0000-0000000000a1', 1, null),
  ('selam', 'translation:en', 2, '{}', 'edit', '00000000-0000-0000-0000-0000000000b1', 1, now()),
  ('selam', 'translation:en', 3, '{}', 'undo', '00000000-0000-0000-0000-0000000000b1', 1, null);

set local role anon;

select is(jsonb_array_length(public.song_credits('selam')), 2, 'a part per key with live work');
select is(
  (select jsonb_agg(c ->> 'name') from jsonb_array_elements(public.song_credits('selam') -> 0 -> 'contributors') c),
  '["Sara", "Abebe"]'::jsonb,
  'each contributor once, first contributor first');
select is(public.song_credits('selam') -> 1 ->> 'state', 'locked', 'with the part''s state');
select is(
  (select jsonb_agg(c ->> 'name') from jsonb_array_elements(public.song_credits('selam') -> 1 -> 'contributors') c),
  '["Abebe"]'::jsonb,
  'undone revisions and undos don''t count');
select ok(
  (public.song_credits('selam') -> 1 -> 'contributors' -> 0 ->> 'avatarUrl') = 'https://example.com/a.png'
    and (public.song_credits('selam')::text not like '%00000000-0000%'),
  'the photo, but never the user id');
select is(public.song_credits('no-such-song'), '[]'::jsonb, 'nothing for an unknown song');

select * from finish();
rollback;
