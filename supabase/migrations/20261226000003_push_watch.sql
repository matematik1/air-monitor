-- A deletion that loses against a newer edit must not take the price history
-- with it, and deleting must work when the number of watches is at its limit.
create or replace function public.push_watch(p_id uuid, p_data jsonb, p_updated_at timestamptz, p_deleted boolean default false)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner uuid := (select auth.uid());
begin
  if v_owner is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_updated_at > now() + interval '10 minutes' then
    raise exception 'invalid_time' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_owner::text, 1));
  -- Removing a watch must stay possible at the limit.
  if not p_deleted and not exists (select 1 from public.watches where id = p_id)
     and (select count(*) from public.watches where owner_id = v_owner and deleted_at is null) >= 60 then
    raise exception 'limit_reached' using errcode = '54000';
  end if;
  insert into public.watches as w (id, owner_id, data, updated_at, deleted_at)
  values (p_id, v_owner, case when p_deleted then '{}'::jsonb else p_data end, p_updated_at,
          case when p_deleted then p_updated_at end)
  on conflict (id) do update
    set data = excluded.data,
        updated_at = excluded.updated_at,
        deleted_at = excluded.deleted_at,
        synced_at = clock_timestamp()
    where w.owner_id = v_owner and w.updated_at < excluded.updated_at;
  -- FOUND is false when a newer edit won and the watch lives on.
  if p_deleted and found then
    delete from public.observations where watch_id = p_id and owner_id = v_owner;
  end if;
end;
$$;
