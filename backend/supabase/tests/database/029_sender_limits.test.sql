-- Daily limits by network, sounds confirmed from two networks, and the index stamp.
begin;
create extension if not exists pgtap with schema extensions;

select plan(16);

create function pg_temp.song(id text, status public.song_status default 'approved')
returns void language sql as $$
  select public.seed_song(jsonb_build_object(
    'song', jsonb_build_object('id', id, 'title', id || ' title',
      'sections', jsonb_build_array(jsonb_build_object('id', 'v', 'kind', 'verse',
        'lines', jsonb_build_array(jsonb_build_object('text', 'a')))),
      'playOrder', jsonb_build_array('v')),
    'recordings', jsonb_build_array(jsonb_build_object('id', id || '-rec', 'songId', id,
      'source', 'localFile', 'fileName', id || '.mp3', 'durationMs', 200000))), status)
$$;
-- 2,000 random values (92 s), the same for the same seed.
create function pg_temp.print(seed float) returns int[] language sql as $$
  select setseed(seed);
  select array_agg((floor(random() * 4294967296) - 2147483648)::bigint::int order by i)
  from generate_series(1, 2000) i
$$;
create function pg_temp.from_ip(ip text) returns void language sql as $$
  select set_config('request.headers', json_build_object('x-forwarded-for', ip)::text, true)
$$;

-- The index stamp. ----------------------------------------------------------------------

create temporary table stamps on commit drop as
  select 0 as n, public.song_index_stamp() as stamp;
select pg_temp.song('limit-song');
insert into stamps select 1, public.song_index_stamp();
select is(public.song_index_stamp(), (select stamp from stamps where n = 1),
  'the stamp stays while nothing changes');
select isnt((select stamp from stamps where n = 1), (select stamp from stamps where n = 0),
  'a new song changes it');
update public.songs set title = 'Renamed' where id = 'limit-song';
insert into stamps select 2, public.song_index_stamp();
select isnt((select stamp from stamps where n = 2), (select stamp from stamps where n = 1),
  'so does a changed one');
update public.songs set status = 'draft' where id = 'limit-song';
select is(public.song_index_stamp(), (select stamp from stamps where n = 0),
  'and one taken away');
update public.songs set status = 'approved' where id = 'limit-song';
set local role anon;
select lives_ok($$select public.song_index_stamp()$$, 'anyone may ask for it');
reset role;

-- Feedback and reports. -----------------------------------------------------------------

select pg_temp.from_ip('203.0.113.1');
select lives_ok(
  $$select public.submit_feedback('idea', 'hi', 'install-' || n) from generate_series(1, 50) n$$,
  'a network may send 50 feedback a day');
select throws_ok($$select public.submit_feedback('idea', 'hi', 'install-new')$$,
  'PT429', 'too_many_today', 'a new install ID doesn''t get past it');
select pg_temp.from_ip('203.0.113.2');
select lives_ok($$select public.submit_feedback('idea', 'hi', 'install-new')$$,
  'another network still can');
select is((select count(*)::int from public.identify_counts where key like '%203.0.113%'), 0,
  'addresses are kept only as hashes');

select lives_ok(
  $$select public.submit_report('limit-song', 'wrong_words', 'install-' || n)
    from generate_series(1, 100) n$$, 'a network may send 100 reports a day');
select throws_ok($$select public.submit_report('limit-song', 'wrong_words', 'install-new')$$,
  'PT429', 'too_many_today', 'and no more');

select set_config('request.headers',
  '{"cf-connecting-ip": "203.0.113.1", "x-forwarded-for": "198.51.100.7"}', true);
select throws_ok($$select public.submit_feedback('idea', 'hi', 'install-spoof')$$,
  'PT429', 'too_many_today', 'a made-up x-forwarded-for doesn''t help');

-- Shared sounds. ------------------------------------------------------------------------

create temporary table p on commit drop as select pg_temp.print(0.5) as print;
select pg_temp.from_ip('203.0.113.3');
select is(public.share_track_print('limit-song', 1, (select print from p), 200000, 'install-aaaa'),
  'pending', 'a first print waits');
select is(public.share_track_print('limit-song', 1, (select print from p), 200000, 'install-bbbb'),
  'pending', 'a second install on the same network doesn''t confirm it');
select pg_temp.from_ip('203.0.113.4');
select is(public.share_track_print('limit-song', 1, (select print from p), 200000, 'install-cccc'),
  'published', 'one on another network does');
select is((select count(*)::int from public.track_prints where status = 'published' and ip_key is not null),
  0, 'and the published print keeps no sender');

select * from finish();
rollback;
