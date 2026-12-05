-- Translation languages: listed for everyone, the app's four first; moderators
-- add them; a translation's language must be listed.
begin;
create extension if not exists pgtap with schema extensions;

select plan(6);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'a@example.com'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

select is(
  (select jsonb_agg(l ->> 'code') from jsonb_array_elements(public.translation_languages()) with ordinality as x(l, i) where i <= 4),
  '["en", "am", "om", "ti"]'::jsonb, 'the app''s four come first');

select is(public.translation_payload_error(
    '[{"language": "xx", "lines": [{"text": "a", "translation": "b"}]}]',
    '{"sections": [{"id": "v", "lines": [{"text": "a"}]}]}'),
  'bad_language', 'a language not listed is refused');

set local role authenticated;
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000a1", "role": "authenticated"}';
select throws_ok($$ select public.add_translation_language('xx', 'Example', 'Ex') $$,
  '42501', 'not_moderator', 'only moderators add languages');

set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000d1", "role": "authenticated"}';
select lives_ok($$ select public.add_translation_language('xx', ' Example ', 'Ex') $$,
  'a moderator adds one');
reset role;

select is((select english from public.translation_languages where code = 'xx'), 'Example',
  'trimmed');
select is(public.translation_payload_error(
    '[{"language": "xx", "lines": [{"text": "a", "translation": "b"}]}]',
    '{"sections": [{"id": "v", "lines": [{"text": "a"}]}]}'),
  null, 'and translations into it are accepted');

select * from finish();
rollback;
