-- Feedback about the app: anyone sends, only moderators read and close.
begin;
create extension if not exists pgtap with schema extensions;

delete from public.feedback;

select plan(16);

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000a1', 'a@example.com', '{}'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com', '{}');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

create function pg_temp.act_as(user_id text) returns void language sql as $$
  select set_config('request.jwt.claims',
    json_build_object('sub', user_id, 'role', 'authenticated')::text, true)
$$;

-- Sending. ----------------------------------------------------------------------------

set local role anon;

select lives_ok(
  $$select public.submit_feedback('idea', '  Add Oromo search  ', 'install-bbbb',
      ' me@example.com ', 'Zema 1.0.0 (3) · android 15 · am',
      'bbbbbbbb-0000-4000-8000-000000000001')$$,
  'anyone can send feedback without an account'
);
select is((select count(*)::int from public.feedback), 0,
  'but the table itself shows nothing');
reset role;
select is(
  (select row(kind, message, contact, app_info)::text from public.feedback),
  row('idea'::public.feedback_kind, 'Add Oromo search', 'me@example.com',
    'Zema 1.0.0 (3) · android 15 · am')::text,
  'it is stored trimmed'
);
select isnt((select install_hash from public.feedback), 'install-bbbb',
  'with only a hash of the install ID');

create temporary table first_id on commit drop as select id from public.feedback;
grant select on first_id to anon;
set local role anon;
select is(
  public.submit_feedback('idea', 'Add Oromo search', 'install-bbbb', null, null,
    'bbbbbbbb-0000-4000-8000-000000000001'),
  (select id from first_id),
  'sending it again answers with the first id'
);
reset role;
select is((select count(*)::int from public.feedback), 1, 'and stores nothing more');

set local role anon;
select throws_ok(
  $$select public.submit_feedback('problem', '   ', 'install-bbbb')$$,
  '22023', 'bad_feedback', 'an empty message is refused'
);
select throws_ok(
  $$select public.submit_feedback('problem', repeat('a', 2001), 'install-bbbb')$$,
  '22023', 'bad_feedback', 'so is one over 2000 characters'
);
select throws_ok(
  $$select public.submit_feedback('problem', 'hi', 'install-bbbb', repeat('a', 201))$$,
  '22023', 'bad_feedback', 'and a contact over 200 characters'
);

select public.submit_feedback('problem', 'Crash ' || n, 'install-bbbb')
  from generate_series(2, 5) n;
select throws_ok(
  $$select public.submit_feedback('problem', 'Sixth', 'install-bbbb')$$,
  'PT429', null, 'at most 5 a day from one install'
);
select lives_ok(
  $$select public.submit_feedback('other', 'Hello', 'install-cccc')$$,
  'another install can still send'
);
reset role;
-- One transaction, one now(): make the last one newer.
update public.feedback set created_at = now() + interval '1 minute' where message = 'Hello';

-- Reading and closing. ------------------------------------------------------------------

set local role authenticated;
select pg_temp.act_as('00000000-0000-0000-0000-0000000000a1');
select throws_ok(
  $$select * from public.moderator_feedback()$$, '42501', 'not_moderator',
  'listeners can''t read feedback'
);

select pg_temp.act_as('00000000-0000-0000-0000-0000000000d1');
select is((select count(*)::int from public.moderator_feedback()), 6,
  'moderators see the open feedback');
select is((select message from public.moderator_feedback() limit 1), 'Hello',
  'newest first');

select lives_ok(
  $$select public.resolve_feedback(
      (select id from public.moderator_feedback() where message = 'Hello'), 'resolved')$$,
  'a moderator closes feedback'
);
select is((select count(*)::int from public.moderator_feedback('resolved')), 1,
  'and finds it among the resolved');

select * from finish();
rollback;
