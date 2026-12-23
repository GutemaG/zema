-- Limits by network for what anyone may send without an account, and a cheap
-- way for phones to see that the song index hasn't changed.
--
-- The install ID that reports, feedback and shared sounds are counted by is
-- made up by the sender, so a script can use a new one each time. Each IP
-- address (stored only as a hash) now has a daily limit too, high enough for a
-- church's phones on one network. Two installs' matching sounds publish
-- themselves only when they came from different networks; otherwise they wait
-- for a third install or a moderator.
--
-- Errors: PT429  too_many_today

-- A hash of the caller's IP address, or null when the request has none (the
-- seed tools, tests). The proxy's own header comes first: a caller can put
-- anything at the start of x-forwarded-for.
create function public.sender_ip_key()
returns text
language sql
stable
set search_path = ''
as $$
  select encode(extensions.digest(ip, 'sha256'), 'hex')
  from (
    select coalesce(
      nullif(trim(h ->> 'cf-connecting-ip'), ''),
      nullif(trim(split_part(h ->> 'x-forwarded-for', ',', 1)), '')) as ip
    from (select nullif(current_setting('request.headers', true), '')::json as h) headers
  ) sender
  where ip is not null
$$;

-- Before a row is added: counts it against the sender's address, as
-- limit_sender_ip('name', most a day).
create function public.limit_sender_ip()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  ip_key text := public.sender_ip_key();
begin
  if ip_key is not null
     and not public.count_identify(tg_argv[0] || '-ip:' || ip_key, tg_argv[1]::integer) then
    raise exception 'too_many_today' using errcode = 'PT429';
  end if;
  return new;
end
$$;

create trigger limit_sender_ip before insert on public.reports
  for each row execute function public.limit_sender_ip('report', '100');
create trigger limit_sender_ip before insert on public.feedback
  for each row execute function public.limit_sender_ip('feedback', '50');
create trigger limit_sender_ip before insert on public.pending_fingerprints
  for each row when (new.install_key is not null)
  execute function public.limit_sender_ip('share', '500');
create trigger limit_sender_ip before insert on public.track_prints
  for each row when (new.install_key is not null)
  execute function public.limit_sender_ip('print-share', '500');

-- Which network a shared sound came from, while it waits.
alter table public.pending_fingerprints add column ip_key text;
alter table public.track_prints add column ip_key text;

create function public.keep_sender_ip()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.install_key is null then
    new.ip_key := null;
  elsif tg_op = 'INSERT' then
    new.ip_key := public.sender_ip_key();
  end if;
  return new;
end
$$;

create trigger keep_sender_ip before insert or update on public.pending_fingerprints
  for each row execute function public.keep_sender_ip();
create trigger keep_sender_ip before insert or update on public.track_prints
  for each row execute function public.keep_sender_ip();

-- Whether two senders were on different networks, as far as is known.
create function public.other_network(a text, b text)
returns boolean
language sql
immutable
set search_path = ''
as $$ select a is null or b is null or a <> b $$;

revoke all on function public.sender_ip_key from public, anon, authenticated;
revoke all on function public.limit_sender_ip from public, anon, authenticated;
revoke all on function public.keep_sender_ip from public, anon, authenticated;
revoke all on function public.other_network from public, anon, authenticated;

-- As before, but the two installs must be on different networks.
create or replace function public.share_fingerprint(
  recording text,
  version integer,
  frame_count integer,
  hashes integer[],
  frames integer[],
  install_id text
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  sender text;
  target public.recordings;
  mine public.pending_fingerprints;
  other public.pending_fingerprints;
begin
  if install_id is null or length(install_id) not between 8 and 64 then
    raise exception 'Invalid install ID' using errcode = '22023';
  end if;
  sender := encode(extensions.digest(install_id, 'sha256'), 'hex');
  if not public.count_identify('share:' || sender, 30) then
    raise exception 'too_many_today' using errcode = 'PT429';
  end if;
  select r.* into target
  from public.recordings r
  join public.songs s on s.id = r.song_id and s.status = 'approved'
  where r.id = recording;
  if target.id is null or exists (
    select 1 from public.recording_fingerprints fp
    where fp.recording_id = target.id and fp.version = share_fingerprint.version
  ) then
    return 'not_needed';
  end if;
  if public.fingerprint_error(version, frame_count, hashes, frames, target.duration_ms)
      is not null then
    raise exception 'bad_fingerprint' using errcode = '22023';
  end if;

  insert into public.pending_fingerprints
    (recording_id, install_key, version, frame_count, hashes, frames)
  values (target.id, sender, version, frame_count, hashes, frames)
  on conflict (recording_id, install_key) where install_key is not null do update set
    version = excluded.version,
    frame_count = excluded.frame_count,
    hashes = excluded.hashes,
    frames = excluded.frames,
    created_at = clock_timestamp()
  returning * into mine;

  for other in
    select * from public.pending_fingerprints p
    where p.recording_id = target.id and p.install_key is not null
      and p.install_key <> mine.install_key and p.version = mine.version
      and public.other_network(p.ip_key, mine.ip_key)
    order by p.created_at
  loop
    if public.fingerprint_agreement(other.hashes, other.frames, mine.hashes, mine.frames)
        >= public.fingerprint_min_agreement() then
      perform public.publish_pending_fingerprint(other, target.id);
      return 'published';
    end if;
  end loop;
  return 'pending';
end
$$;

-- As before, but the two installs must be on different networks.
create or replace function public.share_track_print(
  song text,
  version integer,
  print integer[],
  duration_ms integer,
  install_id text
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  sender text;
  conflict public.slug;
  mine public.track_prints;
  other public.track_prints;
begin
  if install_id is null or length(install_id) not between 8 and 64 then
    raise exception 'Invalid install ID' using errcode = '22023';
  end if;
  sender := encode(extensions.digest(install_id, 'sha256'), 'hex');
  if not public.count_identify('print-share:' || sender, 30) then
    raise exception 'too_many_today' using errcode = 'PT429';
  end if;
  if not exists (select 1 from public.songs s where s.id = song and s.status = 'approved') then
    return 'not_needed';
  end if;
  if public.track_print_error(version, share_track_print.print, share_track_print.duration_ms)
      is not null
    or (exists (
        select 1 from public.recordings r
        where r.song_id = song and r.duration_ms is not null)
      and not exists (
        select 1 from public.recordings r
        where r.song_id = song and r.duration_ms is not null
          and abs(r.duration_ms - share_track_print.duration_ms)
            <= greatest(3000, r.duration_ms * 0.05))) then
    raise exception 'bad_print' using errcode = '22023';
  end if;

  select c.song_id into conflict
  from public.track_print_candidates(version, share_track_print.print, 3) c
  order by c.song_id = song desc, c.bits
  limit 1;
  if conflict = song then
    return 'not_needed';
  end if;

  insert into public.track_prints
    (song_id, version, print, duration_ms, install_key, conflict_song_id)
  values (song, version, share_track_print.print, share_track_print.duration_ms, sender,
    conflict)
  on conflict (song_id, install_key) where status = 'pending' do update set
    version = excluded.version,
    print = excluded.print,
    duration_ms = excluded.duration_ms,
    conflict_song_id = excluded.conflict_song_id,
    created_at = clock_timestamp()
  returning * into mine;
  if conflict is not null then
    return 'pending';
  end if;

  for other in
    select * from public.track_prints p
    where p.song_id = song and p.status = 'pending' and p.install_key <> sender
      and p.version = mine.version and p.conflict_song_id is null
      and public.other_network(p.ip_key, mine.ip_key)
    order by p.created_at
  loop
    if (public.track_print_distance(mine.print, other.print)).bits
        <= public.track_print_match() then
      perform public.publish_track_print(other.id);
      return 'published';
    end if;
  end loop;
  return 'pending';
end
$$;

-- Changes whenever song_index would answer something else (every change to a
-- song raises its version), so phones download the index only then.
create function public.song_index_stamp()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select md5(coalesce(string_agg(s.id || ':' || s.version, ',' order by s.id collate "C"), ''))
  from public.songs s
  where s.status = 'approved'
$$;

revoke all on function public.song_index_stamp from public;
grant execute on function public.song_index_stamp to anon, authenticated;
