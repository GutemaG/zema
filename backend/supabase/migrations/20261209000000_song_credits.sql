-- Who made each part of a song, for the credits on the lyrics.
--
-- song_credits(song_id) lists, for an approved song, each part with live
-- work by someone: its key, its state and its contributors, first
-- contributor first. A contributor is their display name, their photo and
-- an opaque id (never the user id). Undos and undone revisions don't count.

create function public.song_credits(song_id text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  with authors as (
    select r.key, r.author_id, min(r.number) as first
    from public.part_revisions r
    join public.songs s on s.id = r.song_id and s.status = 'approved'
    where r.song_id = song_credits.song_id
      and r.source in ('edit', 'move')
      and r.undone_at is null
      and r.author_id is not null
    group by r.key, r.author_id
  )
  select coalesce(jsonb_agg(part order by part ->> 'key'), '[]'::jsonb)
  from (
    select jsonb_build_object(
      'key', a.key,
      'state', coalesce(pt.state::text, 'open'),
      'contributors', jsonb_agg(
        jsonb_build_object(
          'id', md5(a.author_id::text),
          'name', p.display_name,
          'avatarUrl', p.avatar_url
        )
        order by a.first
      )
    ) as part
    from authors a
    join public.profiles p on p.id = a.author_id
    left join public.parts pt
      on pt.song_id = song_credits.song_id and pt.key = a.key
    group by a.key, pt.state
  ) parts
$$;

revoke all on function public.song_credits from public;
grant execute on function public.song_credits to anon, authenticated;
