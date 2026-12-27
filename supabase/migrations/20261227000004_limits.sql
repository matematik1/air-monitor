-- Limits that hold against a hostile client, and alerts that survive an
-- outage of Telegram without arriving late.

-- True when the shared free database (500 MB) still has room for new rows.
create function public.has_room() returns boolean
language sql stable security definer set search_path = '' as $$
  select pg_catalog.pg_database_size(pg_catalog.current_database()) < 400 * 1024 * 1024;
$$;
revoke execute on function public.has_room() from public, anon, authenticated;

create or replace function public.push_watch(p_id uuid, p_data jsonb, p_updated_at timestamptz, p_deleted boolean default false)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_owner uuid := (select auth.uid());
  v_old public.watches;
begin
  if v_owner is null then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  if p_updated_at is null or p_updated_at > now() + interval '10 minutes' then
    raise exception 'invalid_time' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended(v_owner::text, 1));
  select * into v_old from public.watches where id = p_id;
  -- Somebody else's id, or a deletion of something the cloud never had.
  if v_old.id is null then
    if p_deleted then return; end if;
  elsif v_old.owner_id <> v_owner then
    return;
  end if;
  -- Bringing a deleted watch back counts like adding one.
  if not p_deleted and (v_old.id is null or v_old.deleted_at is not null) then
    if (select count(*) from public.watches where owner_id = v_owner and deleted_at is null) >= 60
       or (v_old.id is null and not public.has_room()) then
      raise exception 'limit_reached' using errcode = '54000';
    end if;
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
    -- Adding and deleting in a loop must not grow the table for ever.
    delete from public.watches where owner_id = v_owner and deleted_at is not null and id in (
      select id from public.watches where owner_id = v_owner and deleted_at is not null
      order by deleted_at desc, id offset 1000);
  end if;
end;
$$;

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
  -- A time from the future would keep the row past its 15 days.
  if p_observed_at is null or p_observed_at > now() + interval '10 minutes'
     or p_pinned_at > now() + interval '10 minutes' then
    raise exception 'invalid_time' using errcode = '22023';
  end if;
  if octet_length(p_data::text) > 4000 then
    raise exception 'too_large' using errcode = '22023';
  end if;
  -- Expired history is accepted silently and not stored.
  if p_pinned_at is null and p_observed_at < now() - interval '15 days' then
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
  if v_old.id is null
     and ((select count(*) from public.observations where owner_id = v_owner) >= 5000 or not public.has_room()) then
    raise exception 'limit_reached' using errcode = '54000';
  end if;
  -- Pins outlive the 15 days, so they are few. The apps allow 3; two devices
  -- pinning at once settle on the newest 3 themselves.
  if p_pinned_at is not null and v_old.pinned_at is null
     and (select count(*) from public.observations where owner_id = v_owner and pinned_at is not null) >= 6 then
    raise exception 'limit_reached' using errcode = '54000';
  end if;
  insert into public.observations as o (id, owner_id, watch_id, data, observed_at, pinned_at)
  values (p_id, v_owner, p_watch_id, p_data, p_observed_at, p_pinned_at)
  on conflict (id) do update
    set pinned_at = excluded.pinned_at, synced_at = clock_timestamp()
    where o.owner_id = v_owner and o.pinned_at is distinct from excluded.pinned_at;
end;
$$;

create or replace function public.push_preferences(p_data jsonb, p_updated_at timestamptz)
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
  if p_updated_at is null or p_updated_at > now() + interval '10 minutes' then
    raise exception 'invalid_time' using errcode = '22023';
  end if;
  insert into public.preferences as p (owner_id, data, updated_at)
  values (v_owner, p_data, p_updated_at)
  on conflict (owner_id) do update
    set data = excluded.data, updated_at = excluded.updated_at, synced_at = clock_timestamp()
    where p.updated_at < excluded.updated_at;
end;
$$;

-- Rows a wrong clock has already written.
update public.preferences set updated_at = now(), synced_at = clock_timestamp()
where updated_at > now() + interval '10 minutes';

-- A device that was off for months still has to learn what was deleted.
select cron.schedule('air-monitor-retention', '17 3 * * *', $cron$
  delete from public.observations where pinned_at is null and observed_at < now() - interval '15 days';
  delete from public.watches where deleted_at < now() - interval '400 days';
$cron$);

-- Codes have only a million values: a plain hash of one is no secret to
-- whoever reads the table. The key stays in the same private schema, so this
-- protects copies of the table (logs, exports), not a stolen database.
insert into bot.config (key, value)
values ('code_pepper', encode(extensions.gen_random_bytes(32), 'hex'))
on conflict (key) do nothing;

create function bot.code_hash(p_code text, p_owner uuid) returns bytea
language sql stable set search_path = '' as $$
  select extensions.hmac(
    convert_to(coalesce(p_code, '') || ':' || p_owner::text, 'UTF8'),
    decode((select value from bot.config where key = 'code_pepper'), 'hex'),
    'sha256');
$$;

create or replace function public.telegram_confirm(p_code text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_owner uuid := bot.owner();
  c bot.challenges;
begin
  select * into c from bot.challenges where owner_id = v_owner for update;
  if not found or c.expires_at < now() or c.attempts >= 5 then
    delete from bot.challenges where owner_id = v_owner;
    return jsonb_build_object('status', 'expired');
  end if;
  if c.code_hash is null then return jsonb_build_object('status', 'not_started'); end if;
  if c.code_hash is distinct from bot.code_hash(p_code, v_owner) then
    update bot.challenges set attempts = attempts + 1 where owner_id = v_owner;
    return jsonb_build_object('status', 'wrong', 'left', 4 - c.attempts);
  end if;
  insert into bot.links (owner_id, chat_id) values (v_owner, c.chat_id)
  on conflict (owner_id) do update set chat_id = excluded.chat_id, linked_at = now();
  delete from bot.challenges where owner_id = v_owner;
  return jsonb_build_object('status', 'ok');
end;
$$;

create or replace function public.bot_start(p_secret text, p_nonce text, p_chat_id bigint) returns text
language plpgsql security definer set search_path = '' as $$
declare
  c bot.challenges;
  b bytea;
  v_code text;
begin
  perform bot.check_secret(p_secret);
  select * into c from bot.challenges
  where nonce_hash = bot.hash(coalesce(p_nonce, '')) and code_hash is null and expires_at > now()
  for update;
  if not found then return null; end if;
  b := extensions.gen_random_bytes(6);
  v_code := lpad(((get_byte(b, 0)::bigint * 1099511627776 + get_byte(b, 1)::bigint * 4294967296
    + get_byte(b, 2)::bigint * 16777216 + get_byte(b, 3)::bigint * 65536
    + get_byte(b, 4)::bigint * 256 + get_byte(b, 5)::bigint) % 1000000)::text, 6, '0');
  update bot.challenges
  set chat_id = p_chat_id, code_hash = bot.code_hash(v_code, c.owner_id)
  where owner_id = c.owner_id;
  return v_code;
end;
$$;

-- Waits longer after every failure (3, 6, 12, 24 minutes), so that a short
-- outage does not use up the attempts; after 6 hours a price is old news.
create or replace function public.bot_claim(p_secret text) returns table (id uuid, chat_id bigint, body text)
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  return query
  with picked as (
    select o.id from bot.outbox o
    join bot.links l on l.owner_id = o.owner_id
    where o.sent_at is null and o.attempts < 8 and o.created_at > now() - interval '6 hours'
      and (o.leased_until is null or o.leased_until < now())
    order by o.created_at limit 10 for update of o skip locked
  )
  update bot.outbox o
  set leased_until = now() + interval '3 minutes' * least(power(2, o.attempts), 32), attempts = o.attempts + 1
  from picked, bot.links l
  where o.id = picked.id and l.owner_id = o.owner_id
  returning o.id, l.chat_id, o.body;
end;
$$;

-- p_untried: claimed but never offered to Telegram; they cost no attempt.
drop function public.bot_ack(text, uuid[], bigint[]);
create function public.bot_ack(p_secret text, p_sent uuid[], p_blocked bigint[], p_untried uuid[] default '{}')
returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  update bot.outbox set sent_at = now(), body = '' where id = any (p_sent);
  update bot.outbox set leased_until = null, attempts = greatest(attempts - 1, 0)
  where id = any (p_untried) and sent_at is null;
  delete from bot.outbox where sent_at is null and owner_id in (
    select owner_id from bot.links where chat_id = any (p_blocked));
  delete from bot.links where chat_id = any (p_blocked);
end;
$$;

create or replace function public.bot_stop(p_secret text, p_chat_id bigint) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  delete from bot.outbox where sent_at is null and owner_id in (
    select owner_id from bot.links where chat_id = p_chat_id);
  delete from bot.links where chat_id = p_chat_id;
  return found;
end;
$$;

revoke execute on all functions in schema bot from public, anon, authenticated;
revoke execute on function public.bot_ack(text, uuid[], bigint[], uuid[]) from public, anon, authenticated;
grant execute on function public.bot_ack(text, uuid[], bigint[], uuid[]) to anon;

-- Texts of alerts nobody can receive any more go within the hour.
select cron.schedule('air-monitor-telegram', '27 * * * *', $cron$
  delete from bot.challenges where expires_at < now();
  update bot.outbox set body = '' where sent_at is null and body <> '' and created_at < now() - interval '6 hours';
  delete from bot.outbox where created_at < now() - interval '3 days';
$cron$);
