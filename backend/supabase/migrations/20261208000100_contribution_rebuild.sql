-- Rebuilt contributions (intent 014).
--
-- A song is made of parts: its lyrics ('lyrics'), one sync per recording
-- ('sync:<recording id>') and one translation per language
-- ('translation:<code>'). Each change is a revision of one part; the catalog
-- tables (sections, lines, sync_timings, song_translations) stay the live state
-- that get_song, search and the index read, and part_revisions keeps the
-- history. Undo is a new revision restoring the one before.
--
-- Who publishes: Trusted users (earned from points) go live at once; New users
-- wait wait_days, unless a Trusted user or Reviewer objects; locked parts,
-- edits based on an old revision, and new songs that look like existing ones
-- go to a Reviewer (a moderator). tick(), run every 15 minutes, publishes what
-- waited, locks parts that are complete and stable, and records parts of
-- songs added by seeding.
--
-- Errors, raised with the code as the message (zema_core mirrors the list):
--   28000  not_signed_in
--   42501  not_moderator, not_trusted, not_allowed, own_contribution
--   22023  unknown_contribution, not_live, not_waiting, note_required,
--          note_too_long, unknown_part
--   PT409  changed_since, already_reviewed

-- Settings ------------------------------------------------------------------------

create table public.contribution_settings (
  key text primary key,
  value numeric not null
);

alter table public.contribution_settings enable row level security;

insert into public.contribution_settings (key, value) values
  ('wait_days', 3),
  ('lock_days', 14),
  ('unlock_reports', 3),
  ('report_fix_days', 7),
  ('trusted_points', 50),
  ('trusted_accepted', 5),
  ('trusted_max_bad_share', 0.2),
  ('trusted_window', 20),
  ('self_undo_hours', 24),
  ('points_new_lyrics', 10),
  ('points_sync', 10),
  ('points_translation', 5),
  ('points_correction', 2),
  ('points_recording', 2),
  ('points_undone', -5),
  ('points_rejected', -5),
  ('points_report', -5);

-- Setting [name].
create function public.setting(name text)
returns numeric
language sql
stable
set search_path = ''
as $$
  select s.value from public.contribution_settings s where s.key = setting.name
$$;

revoke all on function public.setting from public, anon, authenticated;

-- Every setting, for the app: {"wait_days": 3, ...}.
create function public.contribution_rules()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_object_agg(s.key, s.value), '{}'::jsonb)
  from public.contribution_settings s
$$;

revoke all on function public.contribution_rules from public;
grant execute on function public.contribution_rules to anon, authenticated;

-- Parts and revisions ---------------------------------------------------------------

create type public.part_state as enum ('open', 'locked', 'needs_resync');

create table public.parts (
  song_id public.slug not null references public.songs (id) on delete cascade,
  key text not null check (key = 'lyrics' or key ~ '^(sync|translation):.+$'),
  state public.part_state not null default 'open',
  current integer not null default 0 check (current >= 0),
  changed_at timestamptz not null default now(),
  locked_at timestamptz,
  primary key (song_id, key)
);

create index parts_state_idx on public.parts (state, changed_at);

create table public.part_revisions (
  id bigint generated always as identity primary key,
  song_id public.slug not null,
  key text not null,
  number integer not null check (number >= 1),
  content jsonb,
  source text not null check (source in ('edit', 'undo', 'move')),
  author_id uuid references auth.users (id) on delete set null,
  contribution_id uuid references public.contributions (id) on delete set null,
  song_version integer not null,
  undone_at timestamptz,
  created_at timestamptz not null default now(),
  unique (song_id, key, number),
  foreign key (song_id, key) references public.parts (song_id, key) on delete cascade
);

create index part_revisions_contribution_idx on public.part_revisions (contribution_id);
create index part_revisions_created_at_idx on public.part_revisions (created_at desc, id desc);

alter table public.parts enable row level security;
alter table public.part_revisions enable row level security;

alter table public.contributions
  add column base_revision integer check (base_revision >= 0),
  add column go_live_at timestamptz,
  add column review_reason text
    check (review_reason in ('locked', 'stale', 'duplicate', 'objection')),
  add column objection_note text check (char_length(objection_note) <= 1000),
  add column objector_id uuid references auth.users (id) on delete set null;

create index contributions_go_live_at_idx on public.contributions (go_live_at)
  where status = 'pending' and go_live_at is not null;

-- The part a [kind] contribution with [payload] changes; null for a new song
-- or recording, whose parts are new.
create function public.contribution_part_key(kind public.contribution_kind, payload jsonb)
returns text
language sql
immutable
set search_path = ''
as $$
  select case kind
    when 'edit_lyrics' then 'lyrics'
    when 'sync_timing' then 'sync:' || (payload -> 'timings' -> 0 ->> 'recordingId')
    when 'translation' then 'translation:' || (payload -> 'translations' -> 0 ->> 'language')
  end
$$;

-- Part [key]'s current revision number of song [target]; 0 when it has none.
create function public.part_current(target text, key text)
returns integer
language sql
stable
set search_path = ''
as $$
  select coalesce((
    select p.current from public.parts p
    where p.song_id = target and p.key = part_current.key
  ), 0)
$$;

-- The content of revision [number] of part [key]; null for 0 or none.
create function public.part_content(target text, key text, number integer)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select r.content from public.part_revisions r
  where r.song_id = target and r.key = part_content.key and r.number = part_content.number
$$;

revoke all on function public.contribution_part_key from public, anon, authenticated;
revoke all on function public.part_current from public, anon, authenticated;
revoke all on function public.part_content from public, anon, authenticated;

-- Applying content to the catalog tables ----------------------------------------------

-- Replaces song [target]'s details, sections, lines and play order with [song].
create function public.apply_lyrics(target public.slug, song jsonb)
returns void
language plpgsql
set search_path = ''
as $$
begin
  update public.songs s
  set title = btrim(song ->> 'title'),
      transliteration = song ->> 'transliteration',
      artist = song ->> 'artist',
      album = song ->> 'album',
      genre = song ->> 'genre',
      year = (song ->> 'year')::smallint
  where s.id = target;
  delete from public.sections s where s.song_id = target;
  insert into public.sections (song_id, id, kind, position)
  select target, s.value ->> 'id', (s.value ->> 'kind')::public.section_kind, s.ordinality - 1
  from jsonb_array_elements(song -> 'sections') with ordinality as s;
  insert into public.lines (song_id, section_id, position, text, transliteration)
  select target, s.value ->> 'id', l.ordinality - 1, l.value ->> 'text', l.value ->> 'transliteration'
  from jsonb_array_elements(song -> 'sections') with ordinality as s,
    jsonb_array_elements(s.value -> 'lines') with ordinality as l;
  insert into public.play_order (song_id, position, section_id)
  select target, p.ordinality - 1, p.value
  from jsonb_array_elements_text(coalesce(song -> 'playOrder', '[]')) with ordinality as p;
end
$$;

-- Sets recording [recording]'s timing to [timing] ({recordingId, startsMs}),
-- or removes it when null.
create function public.apply_sync(recording text, timing jsonb)
returns void
language plpgsql
set search_path = ''
as $$
begin
  if timing is null then
    delete from public.sync_timings t where t.recording_id = recording;
    return;
  end if;
  insert into public.sync_timings (recording_id, starts_ms)
  values (recording, array(select jsonb_array_elements_text(timing -> 'startsMs')::integer))
  on conflict (recording_id) do update set starts_ms = excluded.starts_ms;
end
$$;

-- Sets song [target]'s translation into [lang] to [translation]
-- ({language, lines}), or removes it when null.
create function public.apply_translation(target public.slug, lang text, translation jsonb)
returns void
language plpgsql
set search_path = ''
as $$
begin
  if translation is null then
    delete from public.song_translations t
    where t.song_id = target and t.language = lang;
    return;
  end if;
  insert into public.song_translations (song_id, language, lines)
  values (target, lang, translation -> 'lines')
  on conflict on constraint song_translations_pkey do update
    set lines = excluded.lines, updated_at = now();
end
$$;

revoke all on function public.apply_lyrics from public, anon, authenticated;
revoke all on function public.apply_sync from public, anon, authenticated;
revoke all on function public.apply_translation from public, anon, authenticated;

-- Revisions ---------------------------------------------------------------------------

-- Records what song [target] has in the catalog tables as revision 1 of each
-- part that has none yet (songs from before parts, or seeded).
create function public.record_missing_parts(target public.slug)
returns void
language plpgsql
set search_path = ''
as $$
declare
  part record;
  song_version integer;
begin
  select s.version into song_version from public.songs s where s.id = target;
  if song_version is null then
    return;
  end if;
  for part in
    select 'lyrics' as key, public.song_document(target) -> 'song' as content
    union all
    select 'sync:' || t.recording_id,
      jsonb_build_object('recordingId', t.recording_id, 'startsMs', to_jsonb(t.starts_ms))
    from public.sync_timings t
    join public.recordings r on r.id = t.recording_id
    where r.song_id = target
    union all
    select 'translation:' || t.language,
      jsonb_build_object('language', t.language, 'lines', t.lines)
    from public.song_translations t
    where t.song_id = target
  loop
    insert into public.parts (song_id, key, current) values (target, part.key, 1)
    on conflict do nothing;
    if found then
      insert into public.part_revisions (song_id, key, number, content, source, song_version)
      values (target, part.key, 1, part.content, 'move', song_version);
    end if;
  end loop;
end
$$;

-- Records [content] as the next revision of song [target]'s part [key] (whose
-- catalog tables already hold it); returns its number. A sync that needed a
-- re-sync is open again.
create function public.record_revision(
  target public.slug,
  key text,
  content jsonb,
  contribution uuid,
  author uuid,
  source text
)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  number integer;
begin
  insert into public.parts (song_id, key) values (target, key) on conflict do nothing;
  update public.parts p
  set current = p.current + 1,
      changed_at = now(),
      state = case
        when p.state = 'needs_resync' and content is not null then 'open'
        else p.state end::public.part_state
  where p.song_id = target and p.key = record_revision.key
  returning p.current into number;
  insert into public.part_revisions
    (song_id, key, number, content, source, author_id, contribution_id, song_version)
  values (target, key, number, content, source, author, contribution,
    (select s.version from public.songs s where s.id = target));
  return number;
end
$$;

-- Keeps song [target]'s syncs with its lyrics: a sync whose starts no longer
-- match the sung lines leaves the catalog and needs a re-sync; one that
-- matches again (after an undo) comes back.
create function public.fit_syncs(target public.slug)
returns void
language plpgsql
set search_path = ''
as $$
declare
  sung integer := public.sung_line_count(public.song_document(target) -> 'song');
  part record;
  recording text;
begin
  for part in
    select p.key, p.state, r.content
    from public.parts p
    join public.part_revisions r
      on r.song_id = p.song_id and r.key = p.key and r.number = p.current
    where p.song_id = target and p.key like 'sync:%' and r.content is not null
  loop
    recording := substr(part.key, 6);
    if jsonb_array_length(part.content -> 'startsMs') <> sung then
      if part.state <> 'needs_resync' then
        perform public.apply_sync(recording, null);
        update public.parts p set state = 'needs_resync', locked_at = null
        where p.song_id = target and p.key = part.key;
      end if;
    elsif part.state = 'needs_resync'
          and exists (select 1 from public.recordings r where r.id = recording) then
      perform public.apply_sync(recording, part.content);
      update public.parts p set state = 'open'
      where p.song_id = target and p.key = part.key;
    end if;
  end loop;
end
$$;

-- Open reports on song [target]'s part [key] (only [only_report] when given)
-- are confirmed: resolved, and the author of each reported revision loses
-- points once for it.
create function public.confirm_reports(target public.slug, key text, only_report uuid default null)
returns void
language plpgsql
set search_path = ''
as $$
begin
  with confirmed as (
    update public.reports r
    set status = 'resolved', confirmed_at = now()
    where r.song_id = target and r.part_key = confirm_reports.key and r.status = 'open'
      and (only_report is null or r.id = only_report)
    returning r.id, r.revision_id
  )
  insert into public.points_ledger (user_id, points, reason, song_id, report_id)
  select distinct on (v.id) v.author_id, public.setting('points_report')::integer,
    'report', target, c.id
  from confirmed c
  join public.part_revisions v on v.id = c.revision_id
  where v.author_id is not null
    and not exists (
      select 1 from public.points_ledger l
      join public.reports o on o.id = l.report_id
      where l.reason = 'report' and o.revision_id = v.id)
  order by v.id, c.id;
end
$$;

-- Puts [content] in song [target]'s part [key] (null removes a sync or a
-- translation) and records it; returns the revision number. An edit confirms
-- the part's open reports.
create function public.put_part(
  target public.slug,
  key text,
  content jsonb,
  contribution uuid,
  author uuid,
  source text
)
returns integer
language plpgsql
set search_path = ''
as $$
declare
  number integer;
begin
  perform public.record_missing_parts(target);
  if key = 'lyrics' then
    perform public.apply_lyrics(target, content);
    content := public.song_document(target) -> 'song';
  elsif key like 'sync:%' then
    perform public.apply_sync(substr(key, 6), content);
  elsif key like 'translation:%' then
    perform public.apply_translation(target, substr(key, 13), content);
  else
    raise exception 'unknown_part' using errcode = '22023';
  end if;
  number := public.record_revision(target, key, content, contribution, author, source);
  if key = 'lyrics' then
    perform public.fit_syncs(target);
  end if;
  if source = 'edit' then
    perform public.confirm_reports(target, key);
  end if;
  return number;
end
$$;

revoke all on function public.record_missing_parts from public, anon, authenticated;
revoke all on function public.record_revision from public, anon, authenticated;
revoke all on function public.fit_syncs from public, anon, authenticated;
revoke all on function public.confirm_reports from public, anon, authenticated;
revoke all on function public.put_part from public, anon, authenticated;

-- Points ------------------------------------------------------------------------------

create table public.points_ledger (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  points integer not null,
  reason text not null check (reason in
    ('new_lyrics', 'sync', 'translation', 'correction', 'recording', 'undone', 'rejected', 'report')),
  song_id text,
  contribution_id uuid references public.contributions (id) on delete set null,
  report_id uuid references public.reports (id) on delete set null,
  created_at timestamptz not null default now()
);

create index points_ledger_user_idx on public.points_ledger (user_id, created_at desc);

alter table public.points_ledger enable row level security;

create policy "Users read their own points" on public.points_ledger
  for select to authenticated
  using (user_id = auth.uid());

-- What contribution [c] earns when it goes live: one row per reason.
create function public.contribution_points(c public.contributions)
returns table (reason text, points integer)
language sql
stable
set search_path = ''
as $$
  select x.reason, public.setting('points_' || x.reason)::integer
  from (
    select 'new_lyrics' as reason where c.kind = 'new_song'
    union all select 'correction' where c.kind = 'edit_lyrics'
    union all select 'recording' where c.kind = 'recording'
    union all select 'translation' where c.kind = 'translation'
    union all select 'sync' where c.payload -> 'timings' -> 0 is not null
  ) x
$$;

-- Points follow a contribution's outcome: earned when it goes live, lost
-- (with points_undone when someone else did it) when undone, points_rejected
-- when rejected.
create function public.contribution_outcome()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  earned integer;
begin
  if new.author_id is null then
    return null;
  end if;
  if new.status = 'approved' then
    insert into public.points_ledger (user_id, points, reason, song_id, contribution_id)
    select new.author_id, p.points, p.reason, new.song_id, new.id
    from public.contribution_points(new) p;
  elsif new.status = 'rejected' then
    insert into public.points_ledger (user_id, points, reason, song_id, contribution_id)
    values (new.author_id, public.setting('points_rejected')::integer, 'rejected', new.song_id, new.id);
  elsif new.status = 'undone' then
    select coalesce(sum(l.points), 0) into earned
    from public.points_ledger l
    where l.contribution_id = new.id and l.reason not in ('undone', 'rejected');
    insert into public.points_ledger (user_id, points, reason, song_id, contribution_id)
    values (new.author_id,
      -earned + case when new.reviewer_id is distinct from new.author_id
        then public.setting('points_undone')::integer else 0 end,
      'undone', new.song_id, new.id);
  end if;
  return null;
end
$$;

revoke all on function public.contribution_points from public, anon, authenticated;
revoke all on function public.contribution_outcome from public, anon, authenticated;

create trigger contribution_outcome
  after update of status on public.contributions
  for each row
  when (old.status is distinct from new.status)
  execute function public.contribution_outcome();

-- Levels ------------------------------------------------------------------------------

-- [user_id]'s standing: level (new, trusted, reviewer, admin), points,
-- accepted (live) contributions, and of the last trusted_window decided ones
-- how many were rejected or undone by someone else.
create function public.standing(user_id uuid)
returns jsonb
language sql
stable
set search_path = ''
as $$
  with recent as (
    select c.status = 'rejected'
      or (c.status = 'undone' and c.reviewer_id is distinct from c.author_id) as bad
    from public.contributions c
    where c.author_id = standing.user_id and c.status in ('approved', 'undone', 'rejected')
    order by c.reviewed_at desc nulls last, c.created_at desc
    limit public.setting('trusted_window')::integer
  ),
  facts as (
    select
      coalesce((select sum(l.points) from public.points_ledger l
        where l.user_id = standing.user_id), 0)::integer as points,
      (select count(*) from public.contributions c
        where c.author_id = standing.user_id and c.status = 'approved')::integer as accepted,
      (select count(*) from recent)::integer as decided,
      (select count(*) from recent where recent.bad)::integer as bad
  )
  select jsonb_build_object(
    'level', case
      when exists (select 1 from public.user_roles r
        where r.user_id = standing.user_id and r.role = 'admin') then 'admin'
      when exists (select 1 from public.user_roles r
        where r.user_id = standing.user_id and r.role = 'moderator') then 'reviewer'
      when f.points >= public.setting('trusted_points')
        and f.accepted >= public.setting('trusted_accepted')
        and f.bad <= f.decided * public.setting('trusted_max_bad_share') then 'trusted'
      else 'new' end,
    'points', f.points,
    'accepted', f.accepted,
    'decided', f.decided,
    'undoneOrRejected', f.bad)
  from facts f
$$;

-- [user_id]'s level.
create function public.user_level(user_id uuid)
returns text
language sql
stable
set search_path = ''
as $$
  select public.standing(user_id) ->> 'level'
$$;

revoke all on function public.standing from public, anon, authenticated;
revoke all on function public.user_level from public, anon, authenticated;

-- The signed-in user's standing (see standing).
create function public.my_standing()
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  return public.standing(auth.uid());
end
$$;

revoke all on function public.my_standing from public, anon;
grant execute on function public.my_standing to authenticated;

-- Publishing --------------------------------------------------------------------------

-- Publishes [contribution] through revisions and returns its song's id. The
-- rules run again first, against the catalog as it is now.
create or replace function public.publish_contribution(contribution public.contributions)
returns text
language plpgsql
set search_path = ''
as $$
declare
  payload jsonb := contribution.payload;
  song jsonb := payload -> 'song';
  recording jsonb := payload -> 'recordings' -> 0;
  timing jsonb := payload -> 'timings' -> 0;
  translation jsonb := payload -> 'translations' -> 0;
  target text := contribution.song_id;
  base text;
  suffix integer := 2;
begin
  perform public.check_contribution(
    contribution.kind, contribution.song_id, contribution.base_version, payload);
  if recording is not null
     and exists (select 1 from public.recordings r where r.id = recording ->> 'id') then
    raise exception 'bad_recording' using errcode = '22023';
  end if;

  if contribution.kind = 'new_song' then
    base := song ->> 'id';
    target := base;
    while exists (select 1 from public.songs s where s.id = target) loop
      target := left(base, 120 - char_length('-' || suffix)) || '-' || suffix;
      suffix := suffix + 1;
    end loop;
    song := jsonb_set(song, '{id}', to_jsonb(target));
    song := jsonb_set(song, '{title}', to_jsonb(btrim(song ->> 'title')));
    payload := jsonb_set(payload, '{song}', song);
    if recording is not null then
      payload := jsonb_set(payload, '{recordings,0,songId}', to_jsonb(target));
    end if;
    perform public.seed_song(payload, 'approved');
    perform public.record_revision(target, 'lyrics', public.song_document(target) -> 'song',
      contribution.id, contribution.author_id, 'edit');
    if timing is not null then
      perform public.record_revision(target, 'sync:' || (timing ->> 'recordingId'),
        jsonb_build_object('recordingId', timing ->> 'recordingId', 'startsMs', timing -> 'startsMs'),
        contribution.id, contribution.author_id, 'edit');
    end if;
    return target;
  end if;

  if contribution.kind = 'edit_lyrics' then
    perform public.put_part(target, 'lyrics', song, contribution.id, contribution.author_id, 'edit');
    return target;
  end if;

  if contribution.kind = 'translation' then
    perform public.put_part(target, 'translation:' || (translation ->> 'language'),
      jsonb_build_object('language', translation ->> 'language',
        'lines', public.translation_lines(translation, target)),
      contribution.id, contribution.author_id, 'edit');
    return target;
  end if;

  if contribution.kind = 'recording' then
    insert into public.recordings
      (id, song_id, source, artist, duration_ms, youtube_id, file_name)
    values (recording ->> 'id', target,
      public.recording_source_from_name(recording ->> 'source'),
      recording ->> 'artist', (recording ->> 'durationMs')::integer,
      recording ->> 'youtubeId', recording ->> 'fileName');
  end if;

  if timing is not null then
    perform public.put_part(target, 'sync:' || (timing ->> 'recordingId'),
      jsonb_build_object('recordingId', timing ->> 'recordingId', 'startsMs', timing -> 'startsMs'),
      contribution.id, contribution.author_id, 'edit');
  end if;
  return target;
end
$$;

-- The revision of its part that contribution [c] is based on: for a
-- correction, the lyrics revision current at its base_version; otherwise the
-- part's current revision. Null for a new song or recording.
create function public.base_revision(c public.contributions)
returns integer
language sql
stable
set search_path = ''
as $$
  select case
    when public.contribution_part_key(c.kind, c.payload) is null then null
    when c.kind <> 'edit_lyrics' then public.part_current(c.song_id, public.contribution_part_key(c.kind, c.payload))
    when public.part_current(c.song_id, 'lyrics') = 0 then 0
    else coalesce((
      select max(r.number) from public.part_revisions r
      where r.song_id = c.song_id and r.key = 'lyrics' and r.song_version <= c.base_version
    ), 1)
  end
$$;

-- Why contribution [c] needs a person, or null.
create function public.review_reason(c public.contributions)
returns text
language sql
stable
set search_path = ''
as $$
  select case
    when c.kind = 'new_song' and exists (
      select 1 from public.songs s
      where s.status = 'approved'
        and public.zema_fold_text(btrim(s.title)) = public.zema_fold_text(btrim(c.payload -> 'song' ->> 'title'))
        and public.zema_fold_text(btrim(coalesce(s.artist, '')))
          = public.zema_fold_text(btrim(coalesce(c.payload -> 'song' ->> 'artist', '')))
    ) then 'duplicate'
    when exists (
      select 1 from public.parts p
      where p.song_id = c.song_id
        and p.key = public.contribution_part_key(c.kind, c.payload)
        and p.state = 'locked'
    ) then 'locked'
    when c.base_revision is not null
      and c.base_revision <> public.part_current(c.song_id, public.contribution_part_key(c.kind, c.payload))
      then 'stale'
  end
$$;

-- Puts pending contribution [c] live now.
create function public.go_live(c public.contributions)
returns text
language plpgsql
set search_path = ''
as $$
declare
  published text;
begin
  published := public.publish_contribution(c);
  update public.contributions x
  set status = 'approved', song_id = published, reviewed_at = now(),
      go_live_at = null, review_reason = null
  where x.id = c.id;
  return published;
end
$$;

-- Decides what happens to pending contribution [id]: a Reviewer when a rule
-- says so, live now for Trusted users and up (or when [due]: its wait is
-- over), or a wait. Returns 'review', 'live' or 'waiting'.
create function public.route_contribution(id uuid, due boolean default false)
returns text
language plpgsql
set search_path = ''
as $$
declare
  c public.contributions;
  reason text;
begin
  select * into c from public.contributions x where x.id = route_contribution.id for update;
  reason := public.review_reason(c);
  if reason is not null then
    update public.contributions x set go_live_at = null, review_reason = reason
    where x.id = c.id;
    return 'review';
  end if;
  if due or public.user_level(c.author_id) <> 'new' then
    perform public.go_live(c);
    return 'live';
  end if;
  update public.contributions x
  set go_live_at = now() + make_interval(days => public.setting('wait_days')::integer),
      review_reason = null
  where x.id = c.id;
  return 'waiting';
end
$$;

revoke all on function public.base_revision from public, anon, authenticated;
revoke all on function public.review_reason from public, anon, authenticated;
revoke all on function public.go_live from public, anon, authenticated;
revoke all on function public.route_contribution from public, anon, authenticated;

-- Sending -----------------------------------------------------------------------------

-- Sends a contribution for the signed-in user and routes it (see
-- route_contribution); returns its id.
create or replace function public.submit_contribution(
  kind public.contribution_kind,
  payload jsonb,
  song_id text default null,
  base_version integer default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  author uuid := auth.uid();
  stored public.contributions;
begin
  if author is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  perform public.check_contribution(kind, song_id, base_version, payload);

  if (
    select count(*) from public.contributions c
    where c.author_id = author and c.status in ('pending', 'changes_requested')
  ) >= 20 then
    raise exception 'too_many_open' using errcode = 'PT429';
  end if;
  if (
    select count(*) from public.contributions c
    where c.author_id = author and c.created_at > now() - interval '24 hours'
  ) >= 30 then
    raise exception 'too_many_today' using errcode = 'PT429';
  end if;

  insert into public.contributions (song_id, author_id, kind, payload, base_version)
  values (submit_contribution.song_id, author, submit_contribution.kind,
    submit_contribution.payload, submit_contribution.base_version)
  returning * into stored;
  update public.contributions c set base_revision = public.base_revision(stored)
  where c.id = stored.id;
  perform public.route_contribution(stored.id);
  return stored.id;
end
$$;

-- Replaces the payload of the signed-in user's contribution [id] that was
-- sent back, and routes it again; returns its revision.
create or replace function public.resubmit_contribution(id uuid, payload jsonb)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  author uuid := auth.uid();
  target public.contributions;
  new_revision integer;
begin
  if author is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  select * into target
  from public.contributions c
  where c.id = resubmit_contribution.id
  for update;
  if target.id is null or target.author_id is distinct from author
     or target.status <> 'changes_requested' then
    raise exception 'not_editable' using errcode = '22023';
  end if;
  perform public.check_contribution(target.kind, target.song_id, target.base_version, payload);

  update public.contributions c
  set payload = resubmit_contribution.payload,
      status = 'pending',
      submitted_at = now(),
      revision = c.revision + 1,
      objection_note = null,
      objector_id = null
  where c.id = target.id
  returning * into target;
  update public.contributions c set base_revision = public.base_revision(target)
  where c.id = target.id;
  perform public.route_contribution(target.id);
  return target.revision;
end
$$;

-- Reviewing ---------------------------------------------------------------------------

-- Pending contributions of other users, oldest first: those that need a
-- Reviewer (moderators only), or with [waiting] those waiting to go live
-- (Trusted users and up, who may object).
drop function public.moderator_queue(public.contribution_kind);

create function public.moderator_queue(
  only_kind public.contribution_kind default null,
  waiting boolean default false
)
returns table (
  id uuid,
  kind public.contribution_kind,
  song_id text,
  base_version integer,
  current_version integer,
  payload jsonb,
  revision integer,
  author_name text,
  review_note text,
  submitted_at timestamptz,
  current_document jsonb,
  review_reason text,
  objection_note text,
  go_live_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  caller uuid := auth.uid();
begin
  if caller is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if waiting then
    if public.user_level(caller) = 'new' then
      raise exception 'not_trusted' using errcode = '42501';
    end if;
  else
    perform public.require_moderator();
  end if;
  return query
  select c.id, c.kind, c.song_id::text, c.base_version, s.version, c.payload,
    c.revision, p.display_name, c.review_note, c.submitted_at,
    case when s.id is null then null else public.get_song_document(s.id) end,
    c.review_reason, c.objection_note, c.go_live_at
  from public.contributions c
  left join public.songs s on s.id = c.song_id
  left join public.profiles p on p.id = c.author_id
  where c.status = 'pending'
    and (c.go_live_at is not null) = waiting
    and c.author_id is distinct from caller
    and (only_kind is null or c.kind = only_kind)
  order by c.submitted_at, c.created_at, c.id;
end
$$;

revoke all on function public.moderator_queue from public, anon;
grant execute on function public.moderator_queue to authenticated;

-- A Reviewer's decision on pending contribution [id]: approving puts it live
-- whatever locks or newer revisions say.
create or replace function public.review_contribution(
  id uuid,
  decision public.contribution_status,
  note text default null
)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := public.require_moderator();
  clean_note text := nullif(btrim(note), '');
  target public.contributions;
  published text;
begin
  if decision is null or decision not in ('approved', 'changes_requested', 'rejected') then
    raise exception 'bad_decision' using errcode = '22023';
  end if;
  if char_length(clean_note) > 1000 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  if decision <> 'approved' and clean_note is null then
    raise exception 'note_required' using errcode = '22023';
  end if;

  select * into target
  from public.contributions c
  where c.id = review_contribution.id
  for update;
  if target.id is null then
    raise exception 'unknown_contribution' using errcode = '22023';
  end if;
  if target.author_id = caller then
    raise exception 'own_contribution' using errcode = '42501';
  end if;
  if target.status <> 'pending' then
    raise exception 'already_reviewed' using errcode = 'PT409';
  end if;

  published := target.song_id;
  if decision = 'approved' then
    published := public.publish_contribution(target);
  end if;

  update public.contributions c
  set status = decision,
      review_note = clean_note,
      reviewer_id = caller,
      reviewed_at = now(),
      song_id = published,
      go_live_at = null
  where c.id = target.id;
  return published;
end
$$;

-- A Trusted user or Reviewer objects to waiting contribution [id]: it goes to
-- a Reviewer with [note].
create function public.object_contribution(id uuid, note text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := auth.uid();
  clean_note text := nullif(btrim(note), '');
  target public.contributions;
begin
  if caller is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if public.user_level(caller) = 'new' then
    raise exception 'not_trusted' using errcode = '42501';
  end if;
  if clean_note is null then
    raise exception 'note_required' using errcode = '22023';
  end if;
  if char_length(clean_note) > 1000 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  select * into target from public.contributions c
  where c.id = object_contribution.id for update;
  if target.id is null then
    raise exception 'unknown_contribution' using errcode = '22023';
  end if;
  if target.author_id = caller then
    raise exception 'own_contribution' using errcode = '42501';
  end if;
  if target.status <> 'pending' or target.go_live_at is null then
    raise exception 'not_waiting' using errcode = '22023';
  end if;
  update public.contributions c
  set go_live_at = null, review_reason = 'objection',
      objection_note = clean_note, objector_id = caller
  where c.id = target.id;
end
$$;

revoke all on function public.object_contribution from public, anon;
grant execute on function public.object_contribution to authenticated;

-- Undo --------------------------------------------------------------------------------

-- Takes live contribution [id] back: each part it changed gets the revision
-- before it again (a new song is hidden, a new recording removed). A Reviewer
-- may undo anything; a Trusted author their own within self_undo_hours. Fails
-- with changed_since when a part has changed since.
create function public.undo_contribution(id uuid, note text default null)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  caller uuid := auth.uid();
  clean_note text := nullif(btrim(note), '');
  target public.contributions;
  revision record;
begin
  if caller is null then
    raise exception 'not_signed_in' using errcode = '28000';
  end if;
  if char_length(clean_note) > 1000 then
    raise exception 'note_too_long' using errcode = '22023';
  end if;
  select * into target from public.contributions c
  where c.id = undo_contribution.id for update;
  if target.id is null then
    raise exception 'unknown_contribution' using errcode = '22023';
  end if;
  if not public.is_moderator(caller) and (
    target.author_id is distinct from caller
    or public.user_level(caller) = 'new'
    or target.reviewed_at < now() - make_interval(hours => public.setting('self_undo_hours')::integer)
  ) then
    raise exception 'not_allowed' using errcode = '42501';
  end if;
  if target.status <> 'approved' then
    raise exception 'not_live' using errcode = '22023';
  end if;
  if exists (
    select 1 from public.part_revisions r
    join public.parts p on p.song_id = r.song_id and p.key = r.key
    where r.contribution_id = target.id and p.current <> r.number
  ) then
    raise exception 'changed_since' using errcode = 'PT409';
  end if;

  for revision in
    select r.id, r.song_id, r.key, r.number from public.part_revisions r
    where r.contribution_id = target.id
    order by r.id desc
  loop
    if revision.key = 'lyrics' and revision.number = 1 then
      update public.songs s set status = 'hidden' where s.id = revision.song_id;
    else
      perform public.put_part(revision.song_id, revision.key,
        public.part_content(revision.song_id, revision.key, revision.number - 1),
        null, caller, 'undo');
    end if;
    update public.part_revisions r set undone_at = now() where r.id = revision.id;
  end loop;
  if target.kind = 'recording' then
    delete from public.recordings r where r.id = target.payload -> 'recordings' -> 0 ->> 'id';
  end if;

  update public.contributions c
  set status = 'undone', reviewer_id = caller, reviewed_at = now(),
      review_note = coalesce(clean_note, c.review_note)
  where c.id = target.id;
end
$$;

revoke all on function public.undo_contribution from public, anon;
grant execute on function public.undo_contribution to authenticated;

-- History -----------------------------------------------------------------------------

-- Moderators: part [key] of song [song_id], newest revision first.
create function public.part_history(song_id text, key text)
returns table (
  number integer,
  source text,
  author_name text,
  contribution_id uuid,
  created_at timestamptz,
  undone_at timestamptz,
  content jsonb
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  return query
  select r.number, r.source, p.display_name, r.contribution_id, r.created_at,
    r.undone_at, r.content
  from public.part_revisions r
  left join public.profiles p on p.id = r.author_id
  where r.song_id = part_history.song_id and r.key = part_history.key
  order by r.number desc;
end
$$;

revoke all on function public.part_history from public, anon;
grant execute on function public.part_history to authenticated;

-- Moderators: the latest edits across songs, newest first, with the content
-- before each, at most [max_rows] from [skip].
create function public.recent_changes(max_rows integer default 50, skip integer default 0)
returns table (
  song_id text,
  song_title text,
  key text,
  number integer,
  author_name text,
  contribution_id uuid,
  contribution_status public.contribution_status,
  created_at timestamptz,
  undone_at timestamptz,
  content jsonb,
  previous jsonb
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  return query
  select r.song_id::text, s.title, r.key, r.number, p.display_name, r.contribution_id,
    c.status, r.created_at, r.undone_at, r.content,
    public.part_content(r.song_id, r.key, r.number - 1)
  from public.part_revisions r
  join public.songs s on s.id = r.song_id
  left join public.profiles p on p.id = r.author_id
  left join public.contributions c on c.id = r.contribution_id
  where r.source = 'edit'
  order by r.created_at desc, r.id desc
  limit greatest(least(max_rows, 200), 0) offset greatest(skip, 0);
end
$$;

revoke all on function public.recent_changes from public, anon;
grant execute on function public.recent_changes to authenticated;

-- Locks -------------------------------------------------------------------------------

-- Moderators: song [song_id]'s parts with their state.
create function public.song_parts(song_id text)
returns table (
  key text,
  state public.part_state,
  current integer,
  changed_at timestamptz,
  locked_at timestamptz,
  open_reports integer
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  perform public.record_missing_parts(song_parts.song_id);
  return query
  select p.key, p.state, p.current, p.changed_at, p.locked_at,
    (select count(*)::integer from public.reports r
      where r.song_id = p.song_id and r.part_key = p.key and r.status = 'open')
  from public.parts p
  where p.song_id = song_parts.song_id
  order by p.key = 'lyrics' desc, p.key;
end
$$;

-- The state of each part of approved song [song_id], for the app:
-- {"lyrics": "locked", "sync:<recording>": "open", ...}.
create function public.part_states(song_id text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_object_agg(p.key, p.state), '{}'::jsonb)
  from public.parts p
  join public.songs s on s.id = p.song_id and s.status = 'approved'
  where p.song_id = part_states.song_id
$$;

revoke all on function public.part_states from public;
grant execute on function public.part_states to anon, authenticated;

-- Moderators: locks or unlocks song [song_id]'s part [key].
create function public.set_part_locked(song_id text, key text, locked boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  perform public.record_missing_parts(set_part_locked.song_id);
  update public.parts p
  set state = case when locked then 'locked' else 'open' end::public.part_state,
      locked_at = case when locked then now() end
  where p.song_id = set_part_locked.song_id and p.key = set_part_locked.key
    and p.state <> 'needs_resync';
  if not found then
    raise exception 'unknown_part' using errcode = '22023';
  end if;
end
$$;

revoke all on function public.song_parts from public, anon;
grant execute on function public.song_parts to authenticated;
revoke all on function public.set_part_locked from public, anon;
grant execute on function public.set_part_locked to authenticated;

-- Reports -----------------------------------------------------------------------------

alter table public.reports
  add column language text,
  add column part_key text,
  add column revision_id bigint references public.part_revisions (id) on delete set null,
  add column confirmed_at timestamptz;

create index reports_part_idx on public.reports (song_id, part_key) where status = 'open';

drop function public.submit_report(public.slug, public.report_reason, text, public.slug, text, uuid);

-- A listener's report on a song's part (no account needed): its words, a
-- recording's timing, a translation, or the wrong song. The reported part's
-- current revision is kept, so a fix can cost its author points; unlock_reports
-- reports from different installs unlock a locked part.
create function public.submit_report(
  song_id public.slug,
  reason public.report_reason,
  install_id text,
  recording_id public.slug default null,
  note text default null,
  report_id uuid default null,
  language text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  hash text;
  clean_note text := nullif(trim(note), '');
  stored_id uuid;
  reported text;
begin
  if install_id is null or length(install_id) not between 8 and 64 then
    raise exception 'Invalid install ID' using errcode = '22023';
  end if;
  if not exists (
    select 1 from public.songs s where s.id = song_id and s.status = 'approved'
  ) then
    raise exception 'Unknown song' using errcode = '22023';
  end if;
  if recording_id is not null and not exists (
    select 1 from public.recordings r
    where r.id = recording_id and r.song_id = submit_report.song_id
  ) then
    raise exception 'Unknown recording' using errcode = '22023';
  end if;
  if reason = 'wrong_translation' and not exists (
    select 1 from public.song_translations t
    where t.song_id = submit_report.song_id and t.language = submit_report.language
  ) then
    raise exception 'Unknown translation' using errcode = '22023';
  end if;
  if length(clean_note) > 500 then
    raise exception 'Note too long' using errcode = '22023';
  end if;

  hash := encode(extensions.digest(install_id, 'sha256'), 'hex');

  if report_id is not null then
    select r.id into stored_id from public.reports r
    where r.install_hash = hash and r.client_id = report_id;
    if found then
      return stored_id;
    end if;
  end if;

  if (
    select count(*) from public.reports r
    where r.install_hash = hash and r.created_at > now() - interval '24 hours'
  ) >= 5 then
    raise exception 'Too many reports today' using errcode = 'PT429';
  end if;

  reported := case reason
    when 'wrong_timing' then 'sync:' || recording_id
    when 'wrong_translation' then 'translation:' || language
    else 'lyrics' end;
  perform public.record_missing_parts(song_id);

  insert into public.reports
    (song_id, recording_id, reason, note, install_hash, client_id, language, part_key, revision_id)
  values (submit_report.song_id, submit_report.recording_id, reason, clean_note, hash,
    report_id, case when reason = 'wrong_translation' then submit_report.language end, reported,
    (select r.id from public.part_revisions r
      join public.parts p on p.song_id = r.song_id and p.key = r.key and p.current = r.number
      where r.song_id = submit_report.song_id and r.key = reported))
  on conflict (install_hash, client_id) where client_id is not null do nothing
  returning id into stored_id;
  if stored_id is null then
    select r.id into stored_id from public.reports r
    where r.install_hash = hash and r.client_id = report_id;
    return stored_id;
  end if;

  if reported is not null and (
    select count(distinct r.install_hash) from public.reports r
    where r.song_id = submit_report.song_id and r.part_key = reported and r.status = 'open'
  ) >= public.setting('unlock_reports') then
    update public.parts p set state = 'open', locked_at = null
    where p.song_id = submit_report.song_id and p.key = reported and p.state = 'locked';
  end if;
  return stored_id;
end
$$;

revoke all on function public.submit_report from public;
grant execute on function public.submit_report to anon, authenticated;

-- Marks report [id] resolved (agreeing with it, which confirms it) or
-- dismissed.
create or replace function public.resolve_report(id uuid, status public.report_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  target public.reports;
begin
  perform public.require_moderator();
  if status is null or status = 'open' then
    raise exception 'bad_status' using errcode = '22023';
  end if;
  select * into target from public.reports r where r.id = resolve_report.id for update;
  if target.id is null then
    raise exception 'unknown_report' using errcode = '22023';
  end if;
  if status = 'resolved' and target.status = 'open' and target.part_key is not null then
    perform public.confirm_reports(target.song_id, target.part_key, target.id);
  end if;
  update public.reports r set status = resolve_report.status
  where r.id = resolve_report.id;
end
$$;

-- Wanted list -------------------------------------------------------------------------

create table public.song_fetches (
  song_id public.slug not null references public.songs (id) on delete cascade,
  day date not null default current_date,
  count integer not null default 1,
  primary key (song_id, day)
);

alter table public.song_fetches enable row level security;

-- The song document of [target] with its translations.
create function public.get_song_document(target public.slug)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select public.song_document(target) || coalesce((
    select jsonb_build_object('translations', jsonb_agg(
      jsonb_build_object('language', t.language, 'lines', t.lines)
      order by t.language))
    from public.song_translations t
    where t.song_id = target
    having count(*) > 0
  ), '{}'::jsonb)
$$;

revoke all on function public.get_song_document from public, anon, authenticated;

-- The approved song's document, with its translations when it has any; each
-- fetch is counted per song and day (nothing about who).
create or replace function public.get_song(song_id text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from public.songs s where s.id = get_song.song_id and s.status = 'approved'
  ) then
    return null;
  end if;
  insert into public.song_fetches (song_id) values (get_song.song_id)
  on conflict on constraint song_fetches_pkey do update set count = public.song_fetches.count + 1;
  return public.get_song_document(get_song.song_id);
end
$$;

-- Songs to work on, at most [max_rows]: reported parts open to edit, syncs
-- that need a re-sync, songs without any sync, and with [language] songs
-- without a translation into it; by fetches in the last 30 days. [part_key]
-- says what to open (null: a new sync).
create function public.wanted_songs(language text default null, max_rows integer default 50)
returns table (
  song_id text,
  title text,
  artist text,
  need text,
  part_key text,
  fetches integer
)
language sql
stable
security definer
set search_path = ''
as $$
  with fetched as (
    select f.song_id, sum(f.count)::integer as n
    from public.song_fetches f
    where f.day > current_date - 30
    group by f.song_id
  ),
  needs as (
    select distinct r.song_id, 'reported' as need, r.part_key, 1 as rank
    from public.reports r
    join public.parts p on p.song_id = r.song_id and p.key = r.part_key
    where r.status = 'open' and p.state <> 'locked'
    union all
    select p.song_id, 'resync', p.key, 2
    from public.parts p where p.state = 'needs_resync'
    union all
    select s.id, 'sync', null, 3
    from public.songs s
    where s.status = 'approved' and not exists (
      select 1 from public.sync_timings t
      join public.recordings r on r.id = t.recording_id
      where r.song_id = s.id)
    union all
    select s.id, 'translation', 'translation:' || wanted_songs.language, 4
    from public.songs s
    where wanted_songs.language is not null and s.status = 'approved'
      and not exists (
        select 1 from public.song_translations t
        where t.song_id = s.id and t.language = wanted_songs.language)
  )
  select n.song_id::text, s.title, s.artist, n.need, n.part_key, coalesce(f.n, 0)
  from needs n
  join public.songs s on s.id = n.song_id and s.status = 'approved'
  left join fetched f on f.song_id = n.song_id
  order by coalesce(f.n, 0) desc, n.rank, s.title, n.song_id
  limit greatest(least(max_rows, 200), 0)
$$;

revoke all on function public.wanted_songs from public;
grant execute on function public.wanted_songs to anon, authenticated;

-- Timed work --------------------------------------------------------------------------

-- Run every 15 minutes: publishes contributions whose wait is over (or sends
-- them to a Reviewer, or back with the rule they now break), locks parts that
-- are complete and stable, and records parts of songs that have none.
-- Returns what it did.
create function public.tick()
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  due uuid;
  published integer := 0;
  sent_back integer := 0;
  locked integer := 0;
  song text;
begin
  for song in
    select s.id from public.songs s
    where s.status = 'approved'
      and not exists (select 1 from public.parts p where p.song_id = s.id and p.key = 'lyrics')
  loop
    perform public.record_missing_parts(song);
  end loop;

  for due in
    select c.id from public.contributions c
    where c.status = 'pending' and c.go_live_at <= now()
    order by c.go_live_at, c.id
  loop
    begin
      if public.route_contribution(due, true) = 'live' then
        published := published + 1;
      end if;
    exception when sqlstate '22023' then
      update public.contributions c
      set status = 'changes_requested', review_note = sqlerrm,
          reviewed_at = now(), go_live_at = null
      where c.id = due;
      sent_back := sent_back + 1;
    end;
  end loop;

  update public.parts p
  set state = 'locked', locked_at = now()
  from public.songs s
  where s.id = p.song_id and s.status = 'approved'
    and p.state = 'open'
    and p.changed_at < now() - make_interval(days => public.setting('lock_days')::integer)
    and public.part_content(p.song_id, p.key, p.current) is not null
    and (p.key <> 'lyrics' or exists (
      select 1 from public.sync_timings t
      join public.recordings r on r.id = t.recording_id
      where r.song_id = p.song_id))
    and not exists (
      select 1 from public.reports r
      where r.song_id = p.song_id and r.part_key = p.key and r.status = 'open');
  get diagnostics locked = row_count;

  return jsonb_build_object('published', published, 'sentBack', sent_back, 'locked', locked);
end
$$;

revoke all on function public.tick from public, anon, authenticated;

-- Moving over -------------------------------------------------------------------------

-- Today's catalog becomes revision 1 of each part, credited to the author of
-- the latest approved contribution that made it.
select public.record_missing_parts(s.id) from public.songs s where s.status in ('approved', 'hidden');

update public.part_revisions r
set author_id = (
  select c.author_id from public.contributions c
  where c.status = 'approved' and c.song_id = r.song_id and (
    (r.key = 'lyrics' and c.kind in ('new_song', 'edit_lyrics'))
    or (r.key like 'sync:%' and c.payload -> 'timings' -> 0 ->> 'recordingId' = substr(r.key, 6))
    or (r.key like 'translation:%' and c.kind = 'translation'
      and c.payload -> 'translations' -> 0 ->> 'language' = substr(r.key, 13)))
  order by c.reviewed_at desc nulls last
  limit 1)
where r.source = 'move';

-- Points from what was decided before.
insert into public.points_ledger (user_id, points, reason, song_id, contribution_id, created_at)
select c.author_id, p.points, p.reason, c.song_id, c.id, coalesce(c.reviewed_at, c.created_at)
from public.contributions c, public.contribution_points(c) p
where c.status = 'approved' and c.author_id is not null;
insert into public.points_ledger (user_id, points, reason, song_id, contribution_id, created_at)
select c.author_id, public.setting('points_rejected')::integer, 'rejected', c.song_id, c.id,
  coalesce(c.reviewed_at, c.created_at)
from public.contributions c
where c.status = 'rejected' and c.author_id is not null;

-- Pending contributions wait from today.
update public.contributions c
set base_revision = public.base_revision(c),
    go_live_at = now() + make_interval(days => public.setting('wait_days')::integer)
where c.status = 'pending';

-- tick() every 15 minutes, where pg_cron is available.
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('zema-tick', '*/15 * * * *', 'select public.tick()');
  end if;
end
$$;
