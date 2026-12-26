-- Air Monitor: Telegram channel (PLAN 2.6, 5.4).
-- The bot runs on Telegram Serverless, which cannot be called from the app,
-- so both sides meet here: the app queues messages, the bot collects them.
-- Chat ids, codes and the outbox live in a schema that no client can read.

create extension if not exists pgcrypto with schema extensions;
create schema bot;
revoke all on schema bot from public, anon, authenticated;

create table bot.config (key text primary key, value text not null);

create table bot.links (
  owner_id uuid primary key references auth.users (id) on delete cascade,
  chat_id bigint not null,
  linked_at timestamptz not null default now()
);
create index links_chat on bot.links (chat_id);

create table bot.challenges (
  owner_id uuid primary key references auth.users (id) on delete cascade,
  nonce_hash bytea not null unique,
  chat_id bigint,
  code_hash bytea,
  attempts int not null default 0,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default now() + interval '10 minutes'
);

-- One row per link request, for rate limits only.
create table bot.requests (owner_id uuid not null references auth.users (id) on delete cascade, at timestamptz not null default now());
create index requests_owner on bot.requests (owner_id, at);

create table bot.outbox (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users (id) on delete cascade,
  alert_key text not null,
  body text not null,
  created_at timestamptz not null default now(),
  leased_until timestamptz,
  attempts int not null default 0,
  sent_at timestamptz,
  unique (owner_id, alert_key)
);
create index outbox_waiting on bot.outbox (created_at) where sent_at is null;

alter table bot.config enable row level security;
alter table bot.links enable row level security;
alter table bot.challenges enable row level security;
alter table bot.requests enable row level security;
alter table bot.outbox enable row level security;

create function bot.hash(p_text text) returns bytea
language sql immutable set search_path = '' as $$
  select extensions.digest(convert_to(p_text, 'UTF8'), 'sha256');
$$;

create function bot.owner() returns uuid
language plpgsql stable set search_path = '' as $$
declare v uuid := (select auth.uid());
begin
  if v is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  return v;
end;
$$;

-- The bot proves itself with a long random secret; only its hash is stored.
create function bot.check_secret(p_secret text) returns void
language plpgsql stable set search_path = '' as $$
begin
  if p_secret is null or length(p_secret) < 32 or not exists (
    select 1 from bot.config where key = 'secret_sha256' and value = encode(bot.hash(p_secret), 'hex')) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

-- App: start linking. Returns the bot name and a one-time value for the
-- t.me/<bot>?start=<nonce> link. Only a hash of the value is kept.
create function public.telegram_begin() returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  v_owner uuid := bot.owner();
  v_bot text := (select value from bot.config where key = 'username');
  v_nonce text;
begin
  if v_bot is null then return jsonb_build_object('status', 'not_configured'); end if;
  perform pg_advisory_xact_lock(hashtextextended(v_owner::text, 2));
  delete from bot.requests where at < now() - interval '1 day';
  if exists (select 1 from bot.requests where owner_id = v_owner and at > now() - interval '30 seconds')
     or (select count(*) from bot.requests where owner_id = v_owner) >= 10 then
    return jsonb_build_object('status', 'wait');
  end if;
  insert into bot.requests (owner_id) values (v_owner);
  v_nonce := translate(encode(extensions.gen_random_bytes(30), 'base64'), '+/=', '-_');
  insert into bot.challenges (owner_id, nonce_hash) values (v_owner, bot.hash(v_nonce))
  on conflict (owner_id) do update
    set nonce_hash = excluded.nonce_hash, chat_id = null, code_hash = null, attempts = 0,
        created_at = now(), expires_at = now() + interval '10 minutes';
  return jsonb_build_object('status', 'ok', 'bot', v_bot, 'nonce', v_nonce);
end;
$$;

-- App: confirm with the code the bot sent to the chat. 5 attempts.
create function public.telegram_confirm(p_code text) returns jsonb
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
  if c.code_hash is distinct from bot.hash(coalesce(p_code, '') || ':' || v_owner::text) then
    update bot.challenges set attempts = attempts + 1 where owner_id = v_owner;
    return jsonb_build_object('status', 'wrong', 'left', 4 - c.attempts);
  end if;
  insert into bot.links (owner_id, chat_id) values (v_owner, c.chat_id)
  on conflict (owner_id) do update set chat_id = excluded.chat_id, linked_at = now();
  delete from bot.challenges where owner_id = v_owner;
  return jsonb_build_object('status', 'ok');
end;
$$;

create function public.telegram_status() returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from bot.links where owner_id = bot.owner());
$$;

create function public.telegram_unlink() returns void
language plpgsql security definer set search_path = '' as $$
declare v_owner uuid := bot.owner();
begin
  delete from bot.links where owner_id = v_owner;
  delete from bot.challenges where owner_id = v_owner;
  delete from bot.outbox where owner_id = v_owner and sent_at is null;
end;
$$;

-- App: queue one message to the caller's own confirmed chat.
create function public.telegram_send(p_key text, p_body text) returns text
language plpgsql security definer set search_path = '' as $$
declare v_owner uuid := bot.owner();
begin
  if length(p_key) not between 1 and 200 or length(p_body) not between 1 and 1000 then
    raise exception 'invalid_message' using errcode = '22023';
  end if;
  if not exists (select 1 from bot.links where owner_id = v_owner) then return 'not_linked'; end if;
  perform pg_advisory_xact_lock(hashtextextended(v_owner::text, 3));
  if (select count(*) from bot.outbox where owner_id = v_owner and created_at > now() - interval '1 day') >= 30 then
    return 'limit';
  end if;
  insert into bot.outbox (owner_id, alert_key, body) values (v_owner, p_key, p_body)
  on conflict (owner_id, alert_key) do nothing;
  return 'queued';
end;
$$;

-- Bot: /start <nonce> arrived from a private chat. Returns the code to send,
-- or null when the link is unknown, used or expired.
create function public.bot_start(p_secret text, p_nonce text, p_chat_id bigint) returns text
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
  set chat_id = p_chat_id, code_hash = bot.hash(v_code || ':' || c.owner_id::text)
  where owner_id = c.owner_id;
  return v_code;
end;
$$;

-- Bot: take up to 10 waiting messages. The lease returns them to the queue
-- if the run dies before bot_ack.
create function public.bot_claim(p_secret text) returns table (id uuid, chat_id bigint, body text)
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  return query
  with picked as (
    select o.id from bot.outbox o
    join bot.links l on l.owner_id = o.owner_id
    where o.sent_at is null and o.attempts < 5 and o.created_at > now() - interval '1 day'
      and (o.leased_until is null or o.leased_until < now())
    order by o.created_at limit 10 for update of o skip locked
  )
  update bot.outbox o set leased_until = now() + interval '3 minutes', attempts = o.attempts + 1
  from picked, bot.links l
  where o.id = picked.id and l.owner_id = o.owner_id
  returning o.id, l.chat_id, o.body;
end;
$$;

-- Bot: report what was delivered and which chats blocked the bot.
create function public.bot_ack(p_secret text, p_sent uuid[], p_blocked bigint[]) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  update bot.outbox set sent_at = now(), body = '' where id = any (p_sent);
  delete from bot.links where chat_id = any (p_blocked);
end;
$$;

create function public.bot_stop(p_secret text, p_chat_id bigint) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  perform bot.check_secret(p_secret);
  delete from bot.links where chat_id = p_chat_id;
  return found;
end;
$$;

revoke execute on all functions in schema bot from public, anon, authenticated;
revoke execute on function
  public.telegram_begin(), public.telegram_confirm(text), public.telegram_status(), public.telegram_unlink(),
  public.telegram_send(text, text),
  public.bot_start(text, text, bigint), public.bot_claim(text), public.bot_ack(text, uuid[], bigint[]),
  public.bot_stop(text, bigint)
from public, anon, authenticated;
grant execute on function
  public.telegram_begin(), public.telegram_confirm(text), public.telegram_status(), public.telegram_unlink(),
  public.telegram_send(text, text)
to authenticated;
-- The bot has no user session; the secret is its only credential.
grant execute on function
  public.bot_start(text, text, bigint), public.bot_claim(text), public.bot_ack(text, uuid[], bigint[]),
  public.bot_stop(text, bigint)
to anon;

select cron.schedule('air-monitor-telegram', '27 * * * *', $cron$
  delete from bot.challenges where expires_at < now();
  delete from bot.outbox where created_at < now() - interval '3 days';
$cron$);
