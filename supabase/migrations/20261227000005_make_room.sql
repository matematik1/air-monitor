-- Limits that make room instead of refusing: a refused row would stay in the
-- queue of an honest device and make every later sync look like a failure.

-- Deleted rows leave reusable space inside the files, so the size on disk
-- alone would block everybody for ever after one bad week. Above 300 MB the
-- hourly job measures what the rows really take.
create or replace function public.has_room() returns boolean
language sql stable security definer set search_path = '' as $$
  select pg_catalog.pg_database_size(pg_catalog.current_database()) < 400 * 1024 * 1024
    or coalesce((select value::bigint from bot.config where key = 'live_bytes'), 1e12) < 250 * 1024 * 1024;
$$;

create function bot.measure() returns void
language plpgsql set search_path = '' as $$
begin
  delete from bot.config where key = 'live_bytes';
  if pg_catalog.pg_database_size(pg_catalog.current_database()) < 300 * 1024 * 1024 then return; end if;
  insert into bot.config (key, value)
  select 'live_bytes', (
    coalesce((select sum(pg_catalog.pg_column_size(o)) from public.observations o), 0)
    + coalesce((select sum(pg_catalog.pg_column_size(w)) from public.watches w), 0))::bigint::text;
end;
$$;
revoke execute on all functions in schema bot from public, anon, authenticated;
select cron.schedule('air-monitor-size', '41 * * * *', 'select bot.measure()');

create or replace function public.push_observation(
  p_id uuid, p_watch_id uuid, p_data jsonb, p_observed_at timestamptz, p_pinned_at timestamptz)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner uuid := (select auth.uid());
  v_old public.observations;
begin
  if v_owner is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_observed_at is null then
    raise exception 'invalid_time' using errcode = '22023';
  end if;
  -- Prices seen by a wrong clock stay on their device: an error would only
  -- make it send them again and again.
  if p_observed_at > now() + interval '10 minutes' then return; end if;
  if p_pinned_at > now() then p_pinned_at := now(); end if;
  if octet_length(p_data::text) > 4000 then
    raise exception 'too_large' using errcode = '22023';
  end if;
  -- Expired history is accepted silently and not stored; an old price that
  -- was pinned until now only loses its pin.
  if p_pinned_at is null and p_observed_at < now() - interval '15 days' then
    update public.observations set pinned_at = null, synced_at = clock_timestamp()
    where id = p_id and owner_id = v_owner and pinned_at is not null;
    return;
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_owner::text, 4));
  -- The watch may have been deleted on another device meanwhile.
  if not exists (
    select 1 from public.watches where id = p_watch_id and owner_id = v_owner and deleted_at is null) then
    return;
  end if;
  select * into v_old from public.observations where id = p_id;
  if v_old.id is not null and v_old.owner_id <> v_owner then return; end if;
  if v_old.id is null and not public.has_room() then
    raise exception 'limit_reached' using errcode = '54000';
  end if;
  insert into public.observations as o (id, owner_id, watch_id, data, observed_at, pinned_at)
  values (p_id, v_owner, p_watch_id, p_data, p_observed_at, p_pinned_at)
  on conflict (id) do update
    set pinned_at = excluded.pinned_at, synced_at = clock_timestamp()
    where o.owner_id = v_owner and o.pinned_at is distinct from excluded.pinned_at;
  -- Over the limits the oldest make room, so that new prices always arrive.
  -- Pins outlive the 15 days; the apps allow 3 and settle on the newest too.
  if p_pinned_at is not null then
    update public.observations set pinned_at = null, synced_at = clock_timestamp()
    where id in (
      select id from public.observations where owner_id = v_owner and pinned_at is not null
      order by pinned_at desc, id offset 3);
  end if;
  if v_old.id is null then
    delete from public.observations where id in (
      select id from public.observations where owner_id = v_owner and pinned_at is null
      order by observed_at desc, id offset 5000);
  end if;
end;
$$;
