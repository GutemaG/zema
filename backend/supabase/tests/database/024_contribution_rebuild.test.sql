-- Rebuilt contributions (intent 014): parts and revisions, levels, the wait,
-- locks, undo, reports, points and the wanted list.
begin;
create extension if not exists pgtap with schema extensions;

select plan(63);

insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'new@example.com'),
  ('00000000-0000-0000-0000-0000000000b1', 'trusted@example.com'),
  ('00000000-0000-0000-0000-0000000000d1', 'mod@example.com');
insert into public.user_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000d1', 'moderator');

create function pg_temp.as_user(who text) returns void language sql as $$
  select set_config('request.jwt.claims',
    format('{"sub": "00000000-0000-0000-0000-0000000000%s", "role": "authenticated"}', who), true)
$$;
-- Sings 4 lines: verse (2), chorus (1) twice.
create function pg_temp.song(id text, title text default 'Selam', chorus text[] default '{c}')
returns jsonb language sql as $$
  select jsonb_build_object(
    'id', id, 'title', title,
    'sections', jsonb_build_array(
      jsonb_build_object('id', 'v', 'kind', 'verse', 'lines',
        jsonb_build_array(jsonb_build_object('text', 'a'), jsonb_build_object('text', 'b'))),
      jsonb_build_object('id', 'c', 'kind', 'chorus', 'lines',
        (select jsonb_agg(jsonb_build_object('text', t)) from unnest(chorus) t))),
    'playOrder', jsonb_build_array('v', 'c', 'c'))
$$;
create function pg_temp.rec(id text, song text) returns jsonb language sql as $$
  select jsonb_build_object('id', id, 'songId', song, 'source', 'localFile',
    'durationMs', 60000, 'fileName', id || '.mp3')
$$;
create function pg_temp.timing(rec text, starts int[] default '{1000,2000,3000,4000}')
returns jsonb language sql as $$
  select jsonb_build_object('recordingId', rec, 'startsMs', to_jsonb(starts))
$$;
create function pg_temp.status(id uuid) returns text language sql as $$
  select status::text from public.contributions where contributions.id = $1
$$;
create function pg_temp.state(song text, key text) returns text language sql as $$
  select state::text from public.parts where song_id = song and parts.key = $2
$$;
create function pg_temp.points(who text) returns integer language sql as $$
  select coalesce(sum(points), 0)::integer from public.points_ledger
  where user_id = ('00000000-0000-0000-0000-0000000000' || who)::uuid
$$;
create function pg_temp.version(song text) returns integer language sql as $$
  select version from public.songs where id = song
$$;

-- An approved song (4 sung lines) with a timed recording and an untimed one.
select public.seed_song(jsonb_build_object(
  'song', pg_temp.song('selam'),
  'recordings', jsonb_build_array(pg_temp.rec('selam-rec', 'selam'), pg_temp.rec('selam-rec2', 'selam')),
  'timings', jsonb_build_array(pg_temp.timing('selam-rec'))));
select public.record_missing_parts('selam');

-- b1 becomes Trusted: 5 accepted contributions and 50 points.
insert into public.contributions (author_id, kind, payload, status, reviewed_at)
select '00000000-0000-0000-0000-0000000000b1', 'translation', '{}', 'approved', now()
from generate_series(1, 5);
insert into public.points_ledger (user_id, points, reason)
values ('00000000-0000-0000-0000-0000000000b1', 50, 'new_lyrics');

-- Parts and levels. ----------------------------------------------------------------------

select results_eq(
  $$select key || ' ' || current || ' ' || state from public.parts where song_id = 'selam' order by key$$,
  array['lyrics 1 open', 'sync:selam-rec 1 open'],
  'a song from before parts has revision 1 of its lyrics and its sync');
select is(public.user_level('00000000-0000-0000-0000-0000000000a1'), 'new', 'a new user is New');
select is(public.user_level('00000000-0000-0000-0000-0000000000b1'), 'trusted', 'enough points and accepted edits make Trusted');
select is(public.user_level('00000000-0000-0000-0000-0000000000d1'), 'reviewer', 'a moderator is a Reviewer');
insert into public.contributions (author_id, kind, payload, status, reviewed_at)
select '00000000-0000-0000-0000-0000000000b1', 'translation', '{}', 'rejected', now() + interval '1 second'
from generate_series(1, 2);
select is(public.user_level('00000000-0000-0000-0000-0000000000b1'), 'new',
  '2 of the last 7 rejected is over 20 %: no longer Trusted');
delete from public.contributions where status = 'rejected';
select pg_temp.as_user('b1');
select is(public.my_standing() ->> 'level', 'trusted', 'my_standing gives the caller''s level');
select is((public.my_standing() ->> 'points')::int, 50, 'and points');
select is((public.contribution_rules() ->> 'wait_days')::int, 3, 'the rules are served');

-- Trusted: live at once. -----------------------------------------------------------------

select pg_temp.as_user('b1');
create temp table sent (name text primary key, id uuid);
insert into sent values ('trusted-sync', public.submit_contribution('sync_timing',
  jsonb_build_object('timings', jsonb_build_array(pg_temp.timing('selam-rec2'))), 'selam'));
select is(pg_temp.status((select id from sent where name = 'trusted-sync')), 'approved', 'a Trusted sync goes live at once');
select is((select starts_ms from public.sync_timings where recording_id = 'selam-rec2'),
  '{1000,2000,3000,4000}'::int[], 'and is in the catalog');
select is(pg_temp.points('b1'), 60, 'and earns a sync''s 10 points');
select is((select number from public.part_revisions where song_id = 'selam' and key = 'sync:selam-rec2'),
  1, 'it is revision 1 of the new part');

-- New: waits, then goes live. -------------------------------------------------------------

select pg_temp.as_user('a1');
insert into sent values ('new-edit', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Selam!')), 'selam', pg_temp.version('selam')));
select is(pg_temp.status((select id from sent where name = 'new-edit')), 'pending', 'a New user''s edit waits');
select ok((select go_live_at between now() + interval '71 hours' and now() + interval '73 hours'
  from public.contributions where id = (select id from sent where name = 'new-edit')), 'for 3 days');
select is((select title from public.songs where id = 'selam'), 'Selam', 'the catalog is unchanged meanwhile');

select pg_temp.as_user('b1');
select is((select count(*)::int from public.moderator_queue(waiting => true)), 1,
  'Trusted users see waiting edits');
select pg_temp.as_user('a1');
select throws_ok($$select * from public.moderator_queue(waiting => true)$$, 'not_trusted',
  'New users don''t');
select pg_temp.as_user('d1');
select is((select count(*)::int from public.moderator_queue()), 0, 'Reviewers'' queue has nothing to decide');

update public.contributions set go_live_at = now() - interval '1 minute'
where id = (select id from sent where name = 'new-edit');
select is(public.tick() ->> 'published', '1', 'tick publishes it when its wait is over');
select is(pg_temp.status((select id from sent where name = 'new-edit')), 'approved', 'it is live');
select is((select title from public.songs where id = 'selam'), 'Selam!', 'in the catalog');
select is(pg_temp.points('a1'), 2, 'a correction earns 2 points');
select is(pg_temp.state('selam', 'sync:selam-rec'), 'open', 'same line count: the sync stays');

-- Objection. --------------------------------------------------------------------------------

select pg_temp.as_user('a1');
insert into sent values ('objected', public.submit_contribution('translation',
  jsonb_build_object('translations', jsonb_build_array(jsonb_build_object('language', 'en',
    'lines', jsonb_build_array(jsonb_build_object('text', 'a', 'translation', 'A'))))), 'selam'));
select pg_temp.as_user('b1');
select throws_ok(format('select public.object_contribution(%L, %L)', (select id from sent where name = 'objected'), ' '),
  'note_required', 'an objection needs a note');
select lives_ok(format('select public.object_contribution(%L, %L)', (select id from sent where name = 'objected'), 'Wrong'),
  'a Trusted user objects');
select pg_temp.as_user('d1');
select is((select review_reason || ': ' || objection_note from public.moderator_queue()), 'objection: Wrong',
  'it goes to a Reviewer with the note');

-- Stale edits. ------------------------------------------------------------------------------

select pg_temp.as_user('a1');
insert into sent values ('stale', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Old base')), 'selam', 1));
select is((select review_reason from public.contributions where id = (select id from sent where name = 'stale')),
  'stale', 'an edit based on an older lyrics revision goes to a Reviewer');
select pg_temp.as_user('b1');
insert into sent values ('current-base', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Selam!!')), 'selam', pg_temp.version('selam')));
select is(pg_temp.status((select id from sent where name = 'current-base')), 'approved',
  'one based on the current revision goes live (a sync since doesn''t make it stale)');

-- Syncs follow the lyrics. ------------------------------------------------------------------

select pg_temp.as_user('b1');
insert into sent values ('longer', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Selam!!', '{c,d}')), 'selam', pg_temp.version('selam')));
select is(pg_temp.state('selam', 'sync:selam-rec'), 'needs_resync', 'more sung lines: the sync needs a re-sync');
select is((select count(*)::int from public.sync_timings t join public.recordings r on r.id = t.recording_id
  where r.song_id = 'selam'), 0, 'and leaves the catalog');
select is((select count(*)::int from public.part_revisions where song_id = 'selam' and key = 'sync:selam-rec'), 1,
  'its revision is kept');
select ok(exists (select 1 from public.wanted_songs() where song_id = 'selam' and need = 'resync'
  and part_key = 'sync:selam-rec'), 'it is wanted');

select pg_temp.as_user('b1');
select lives_ok(format('select public.undo_contribution(%L)', (select id from sent where name = 'longer')),
  'a Trusted author undoes their own edit');
select is(pg_temp.state('selam', 'sync:selam-rec'), 'open', 'the lines match again: the sync is back');
select is((select starts_ms from public.sync_timings where recording_id = 'selam-rec'),
  '{1000,2000,3000,4000}'::int[], 'in the catalog');
select is(pg_temp.status((select id from sent where name = 'longer')), 'undone', 'the edit is undone');
select is((select source || ' ' || number from public.part_revisions
  where song_id = 'selam' and key = 'lyrics' order by number desc limit 1), 'undo 5',
  'undo is a new revision');
select is(pg_temp.points('b1'), 62, 'undoing your own costs only what it earned');

select pg_temp.as_user('a1');
select throws_ok(format('select public.undo_contribution(%L)', (select id from sent where name = 'current-base')),
  'not_allowed', 'a New user can''t undo');
select pg_temp.as_user('d1');
select throws_ok(format('select public.undo_contribution(%L)', (select id from sent where name = 'new-edit')),
  'changed_since', 'an edit changed since can''t be undone');
select lives_ok(format('select public.undo_contribution(%L, %L)', (select id from sent where name = 'trusted-sync'), 'Off'),
  'a Reviewer undoes someone''s sync');
select is((select count(*)::int from public.sync_timings where recording_id = 'selam-rec2'), 0, 'it leaves the catalog');
select is(pg_temp.points('b1'), 47, 'its points go, and 5 more');
select is(public.user_level('00000000-0000-0000-0000-0000000000b1'), 'new', 'under 50 points: no longer Trusted');
insert into public.points_ledger (user_id, points, reason)
values ('00000000-0000-0000-0000-0000000000b1', 20, 'new_lyrics');

-- Locks. ------------------------------------------------------------------------------------

update public.parts set changed_at = now() - interval '15 days' where song_id = 'selam';
select is((public.tick() ->> 'locked')::int, 2, 'tick locks lyrics with a sync and the sync after 14 days');
select is(pg_temp.state('selam', 'lyrics'), 'locked', 'the lyrics are locked');
select is(public.part_states('selam') ->> 'lyrics', 'locked', 'part_states tells the app');
select is(public.part_states('no-such-song'), '{}'::jsonb, 'and nothing for an unknown song');
select pg_temp.as_user('b1');
insert into sent values ('locked', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Locked edit')), 'selam', pg_temp.version('selam')));
select is((select review_reason from public.contributions where id = (select id from sent where name = 'locked')),
  'locked', 'an edit to a locked part is a change request, even from a Trusted user');
insert into sent values ('open-sync', public.submit_contribution('sync_timing',
  jsonb_build_object('timings', jsonb_build_array(pg_temp.timing('selam-rec2'))), 'selam'));
select is(pg_temp.status((select id from sent where name = 'open-sync')), 'approved',
  'syncing a recording without a sync is open on a locked song');
select pg_temp.as_user('d1');
select lives_ok(format('select public.review_contribution(%L, %L)', (select id from sent where name = 'locked'), 'approved'),
  'a Reviewer approves the change request');
select is((select title from public.songs where id = 'selam'), 'Locked edit', 'it is live');
select is(pg_temp.state('selam', 'lyrics'), 'locked', 'and the lyrics stay locked');

-- Reports. ----------------------------------------------------------------------------------

select public.submit_report('selam', 'wrong_words', 'install-' || n) from generate_series(1, 2) n;
select is(pg_temp.state('selam', 'lyrics'), 'locked', 'two reports leave it locked');
select public.submit_report('selam', 'wrong_words', 'install-3');
select is(pg_temp.state('selam', 'lyrics'), 'open', 'a third install''s report unlocks it');
select ok(exists (select 1 from public.wanted_songs() where song_id = 'selam' and need = 'reported'), 'it is wanted');
select pg_temp.as_user('b1');
insert into sent values ('fix', public.submit_contribution('edit_lyrics',
  jsonb_build_object('song', pg_temp.song('selam', 'Fixed')), 'selam', pg_temp.version('selam')));
select is(pg_temp.status((select id from sent where name = 'fix')), 'approved', 'a Trusted user fixes it');
select is((select count(*)::int from public.reports where song_id = 'selam' and status = 'resolved'
  and confirmed_at is not null), 3, 'the fix confirms the reports');
select is((select count(*)::int from public.points_ledger where reason = 'report'), 1,
  'the reported revision''s author loses points once');
select is((select user_id::text from public.points_ledger where reason = 'report'),
  '00000000-0000-0000-0000-0000000000b1', 'the author of the change request, not the Reviewer who approved it');

-- New songs, wanted list, fetches. ------------------------------------------------------------

select pg_temp.as_user('b1');
insert into sent values ('dup', public.submit_contribution('new_song',
  jsonb_build_object('song', pg_temp.song('fixed-again', ' fixed '))));
select is((select review_reason from public.contributions where id = (select id from sent where name = 'dup')),
  'duplicate', 'a new song like an existing one goes to a Reviewer');
select ok(exists (select 1 from public.wanted_songs('fr') where song_id = 'selam' and need = 'translation'),
  'songs without a translation into the asked language are wanted');
select public.get_song('selam');
select is((select count from public.song_fetches where song_id = 'selam'), 1, 'get_song counts the fetch');

select * from finish();
rollback;
