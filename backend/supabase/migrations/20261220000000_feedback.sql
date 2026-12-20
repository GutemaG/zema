-- Feedback about the app from listeners, read by moderators.
--
-- Like reports: the table stays closed, anyone may send through
-- submit_feedback (no account needed), which stores a hash of the install ID
-- (never the ID), allows at most 5 per install in any 24 hours, and stores a
-- copy sent again with the same feedback_id once. Moderators list and close
-- feedback through moderator_feedback and resolve_feedback.
--
-- Errors, raised with the code as the message:
--   22023  bad_feedback, unknown_feedback, bad_status
--   PT429  too many today

create type public.feedback_kind as enum ('problem', 'idea', 'other');

create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  kind public.feedback_kind not null,
  message text not null check (length(message) between 1 and 2000),
  -- An email or phone number for a reply, only if the listener gives one.
  contact text check (length(contact) <= 200),
  -- App version, phone system and app language, for finding problems.
  app_info text check (length(app_info) <= 200),
  install_hash text not null,
  client_id uuid,
  status public.report_status not null default 'open',
  created_at timestamptz not null default now()
);

create index feedback_install_hash_created_at_idx
  on public.feedback (install_hash, created_at);

create unique index feedback_install_hash_client_id_key
  on public.feedback (install_hash, client_id)
  where client_id is not null;

create index feedback_status_created_at_idx
  on public.feedback (status, created_at desc);

alter table public.feedback enable row level security;

create function public.submit_feedback(
  kind public.feedback_kind,
  message text,
  install_id text,
  contact text default null,
  app_info text default null,
  feedback_id uuid default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  hash text;
  clean_message text := nullif(trim(message), '');
  clean_contact text := nullif(trim(contact), '');
  clean_info text := nullif(trim(app_info), '');
  stored_id uuid;
begin
  if install_id is null or length(install_id) not between 8 and 64 then
    raise exception 'Invalid install ID' using errcode = '22023';
  end if;
  if kind is null or clean_message is null or length(clean_message) > 2000
     or length(clean_contact) > 200 or length(clean_info) > 200 then
    raise exception 'bad_feedback' using errcode = '22023';
  end if;

  hash := encode(extensions.digest(install_id, 'sha256'), 'hex');

  -- A repeat: before the limit, so it is neither refused nor counted.
  if feedback_id is not null then
    select f.id into stored_id from public.feedback f
    where f.install_hash = hash and f.client_id = feedback_id;
    if found then
      return stored_id;
    end if;
  end if;

  if (
    select count(*) from public.feedback f
    where f.install_hash = hash and f.created_at > now() - interval '24 hours'
  ) >= 5 then
    raise exception 'Too much feedback today' using errcode = 'PT429';
  end if;

  insert into public.feedback (kind, message, contact, app_info, install_hash, client_id)
  values (kind, clean_message, clean_contact, clean_info, hash, feedback_id)
  on conflict (install_hash, client_id) where client_id is not null do nothing
  returning id into stored_id;
  if stored_id is null then
    -- Two copies at once: the other one was stored first.
    select f.id into stored_id from public.feedback f
    where f.install_hash = hash and f.client_id = feedback_id;
  end if;
  return stored_id;
end
$$;

revoke all on function public.submit_feedback from public;
grant execute on function public.submit_feedback to anon, authenticated;

-- Feedback with [only_status] (all when null), newest first, at most
-- [max_rows] from [skip]. The install hash stays on the server.
create function public.moderator_feedback(
  only_status public.report_status default 'open',
  max_rows integer default 100,
  skip integer default 0
)
returns table (
  id uuid,
  kind public.feedback_kind,
  message text,
  contact text,
  app_info text,
  status public.report_status,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  return query
  select f.id, f.kind, f.message, f.contact, f.app_info, f.status, f.created_at
  from public.feedback f
  where only_status is null or f.status = only_status
  order by f.created_at desc, f.id
  limit greatest(least(max_rows, 500), 0) offset greatest(skip, 0);
end
$$;

revoke all on function public.moderator_feedback from public, anon;
grant execute on function public.moderator_feedback to authenticated;

-- Marks feedback [id] resolved or dismissed (or changes which).
create function public.resolve_feedback(id uuid, status public.report_status)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform public.require_moderator();
  if status is null or status = 'open' then
    raise exception 'bad_status' using errcode = '22023';
  end if;
  update public.feedback f set status = resolve_feedback.status
  where f.id = resolve_feedback.id;
  if not found then
    raise exception 'unknown_feedback' using errcode = '22023';
  end if;
end
$$;

revoke all on function public.resolve_feedback from public, anon;
grant execute on function public.resolve_feedback to authenticated;
