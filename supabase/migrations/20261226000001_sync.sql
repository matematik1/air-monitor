-- Air Monitor: cloud mirror of account data (PLAN 2.4).
-- Every row belongs to one user; RLS allows access to the owner only.
-- Clients use the publishable key and the user's own session.

create table public.watches (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  synced_at timestamptz not null default clock_timestamp(),
  constraint watches_data_size check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 6000)
);

create table public.observations (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  watch_id uuid not null references public.watches (id) on delete cascade,
  data jsonb not null,
  observed_at timestamptz not null,
  pinned_at timestamptz,
  synced_at timestamptz not null default clock_timestamp(),
  constraint observations_data_size check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 8000)
);

create table public.preferences (
  owner_id uuid primary key default auth.uid() references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null,
  synced_at timestamptz not null default clock_timestamp(),
  constraint preferences_data_size check (jsonb_typeof(data) = 'object' and octet_length(data::text) <= 2000)
);

create index watches_owner_synced on public.watches (owner_id, synced_at, id);
create index observations_owner_synced on public.observations (owner_id, synced_at, id);
create index observations_watch on public.observations (watch_id);
create index observations_expiry on public.observations (observed_at) where pinned_at is null;

alter table public.watches enable row level security;
alter table public.observations enable row level security;
alter table public.preferences enable row level security;

create policy watches_owner on public.watches for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

-- An observation may only hang on a watch of the same owner.
create policy observations_owner on public.observations for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (
    owner_id = (select auth.uid())
    and exists (select 1 from public.watches w where w.id = watch_id and w.owner_id = (select auth.uid()))
  );

create policy preferences_owner on public.preferences for all to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

-- Reads go straight to the tables; writes only through the functions below.
revoke all on public.watches, public.observations, public.preferences from anon, authenticated;
grant select on public.watches, public.observations, public.preferences to authenticated;

-- Last writer wins; an older change is ignored without an error. A deletion
-- keeps a tombstone without content so that other devices learn about it.
create function public.push_watch(p_id uuid, p_data jsonb, p_updated_at timestamptz, p_deleted boolean default false)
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
  if not exists (select 1 from public.watches where id = p_id)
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
  if p_deleted then
    delete from public.observations where watch_id = p_id and owner_id = v_owner;
  end if;
end;
$$;

create function public.push_observation(
  p_id uuid, p_watch_id uuid, p_data jsonb, p_observed_at timestamptz, p_pinned_at timestamptz)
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
  -- Expired history is accepted silently and not stored.
  if p_pinned_at is null and p_observed_at < now() - interval '15 days' then
    return;
  end if;
  -- The watch may have been deleted on another device meanwhile.
  if not exists (
    select 1 from public.watches where id = p_watch_id and owner_id = v_owner and deleted_at is null) then
    return;
  end if;
  if (select count(*) from public.observations where owner_id = v_owner) >= 20000 then
    raise exception 'limit_reached' using errcode = '54000';
  end if;
  insert into public.observations as o (id, owner_id, watch_id, data, observed_at, pinned_at)
  values (p_id, v_owner, p_watch_id, p_data, p_observed_at, p_pinned_at)
  on conflict (id) do update
    set pinned_at = excluded.pinned_at, synced_at = clock_timestamp()
    where o.owner_id = v_owner and o.pinned_at is distinct from excluded.pinned_at;
end;
$$;

create function public.push_preferences(p_data jsonb, p_updated_at timestamptz)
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
  insert into public.preferences as p (owner_id, data, updated_at)
  values (v_owner, p_data, p_updated_at)
  on conflict (owner_id) do update
    set data = excluded.data, updated_at = excluded.updated_at, synced_at = clock_timestamp()
    where p.updated_at < excluded.updated_at;
end;
$$;

-- Removes the caller's account; all rows follow through ON DELETE CASCADE.
create function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if (select auth.uid()) is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  delete from auth.users where id = (select auth.uid());
end;
$$;

revoke execute on function
  public.push_watch(uuid, jsonb, timestamptz, boolean),
  public.push_observation(uuid, uuid, jsonb, timestamptz, timestamptz),
  public.push_preferences(jsonb, timestamptz),
  public.delete_my_account()
from public, anon;
grant execute on function
  public.push_watch(uuid, jsonb, timestamptz, boolean),
  public.push_observation(uuid, uuid, jsonb, timestamptz, timestamptz),
  public.push_preferences(jsonb, timestamptz),
  public.delete_my_account()
to authenticated;

-- Daily clean-up: 15 days of history (pins stay), 30 days of tombstones.
create extension if not exists pg_cron;
select cron.schedule('air-monitor-retention', '17 3 * * *', $cron$
  delete from public.observations where pinned_at is null and observed_at < now() - interval '15 days';
  delete from public.watches where deleted_at < now() - interval '30 days';
$cron$);
