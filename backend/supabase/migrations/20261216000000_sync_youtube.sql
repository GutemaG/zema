-- YouTube recordings can be timed: the app plays them in YouTube's own player,
-- or the user taps along with the YouTube app. youtube_not_synced is no longer
-- returned; [source] stays so callers don't change.

-- The first rule [timing] breaks as the timing of [recording_id] (from
-- [source], [duration_ms] long when known) for [sung] lines, or null.
create or replace function public.timing_payload_error(
  timing jsonb,
  recording_id text,
  source text,
  duration_ms integer,
  sung integer
)
returns text
language plpgsql
immutable
set search_path = ''
as $$
declare
  start jsonb;
  previous integer;
  ms integer;
begin
  if jsonb_typeof(timing) is distinct from 'object'
     or jsonb_typeof(timing -> 'startsMs') is distinct from 'array' then
    return 'bad_payload';
  end if;
  if (timing ->> 'recordingId') is distinct from recording_id then
    return 'unknown_recording';
  end if;
  for start in select * from jsonb_array_elements(timing -> 'startsMs') loop
    if not public.is_json_int(start) then
      return 'bad_payload';
    end if;
  end loop;
  if jsonb_array_length(timing -> 'startsMs') <> sung then
    return 'timing_count';
  end if;
  for start in select * from jsonb_array_elements(timing -> 'startsMs') loop
    ms := (start #>> '{}')::integer;
    if ms < 0 or ms <= previous then
      return 'timing_order';
    end if;
    if ms >= duration_ms then
      return 'timing_past_duration';
    end if;
    previous := ms;
  end loop;
  return null;
end
$$;
