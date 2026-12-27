-- Telegram linking and outbox checks. Everything is rolled back.
begin;
insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a1', 'a@example.invalid'),
  ('00000000-0000-4000-8000-0000000000b2', 'b@example.invalid');
insert into bot.config values
  ('username', 'test_bot'), ('secret_sha256', encode(bot.hash(repeat('s', 40)), 'hex'))
on conflict (key) do update set value = excluded.value;
create temp table r (check_name text, ok boolean);
create temp table v (k text primary key, val text);
grant all on r, v to authenticated, anon;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
insert into v select 'nonce', public.telegram_begin()->>'nonce';
insert into r values
  ('nonce fits a deep link', (select val ~ '^[A-Za-z0-9_-]{40}$' from v where k = 'nonce')),
  ('second request must wait', public.telegram_begin()->>'status' = 'wait'),
  ('code before /start is refused', public.telegram_confirm('123456')->>'status' = 'not_started'),
  ('unlinked user cannot send', public.telegram_send('k', 'hi') = 'not_linked');

set local role anon;
insert into r values ('unknown nonce gives no code', public.bot_start(repeat('s', 40), 'nope', 5) is null);
insert into v select 'code', public.bot_start(repeat('s', 40), (select val from v where k = 'nonce'), 777);
insert into r values
  ('code has 6 digits', (select val ~ '^[0-9]{6}$' from v where k = 'code')),
  ('nonce works once', public.bot_start(repeat('s', 40), (select val from v where k = 'nonce'), 888) is null);
do $$ begin
  begin
    perform public.bot_claim('wrong-secret-wrong-secret-wrong-secret');
    insert into r values ('wrong secret is refused', false);
  exception when insufficient_privilege then insert into r values ('wrong secret is refused', true);
  end;
  begin
    perform 1 from bot.links;
    insert into r values ('chat ids are not readable', false);
  exception when insufficient_privilege then insert into r values ('chat ids are not readable', true);
  end;
end $$;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000b2","role":"authenticated"}', true);
insert into r values ('another user cannot use the code',
  public.telegram_confirm((select val from v where k = 'code'))->>'status' = 'expired');
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
insert into r values
  ('wrong code counts down', public.telegram_confirm('x')->>'left' = '4');
insert into r values
  ('right code links', public.telegram_confirm((select val from v where k = 'code'))->>'status' = 'ok');
insert into r values
  ('status is linked', public.telegram_status()),
  ('message is queued', public.telegram_send('k1', 'hello') = 'queued'),
  ('same alert is queued once', public.telegram_send('k1', 'hello') = 'queued');

set local role anon;
insert into v select 'claimed', count(*)::text || ':' || min(chat_id)::text from public.bot_claim(repeat('s', 40));
insert into r values
  ('bot receives one message for the chat', (select val = '1:777' from v where k = 'claimed')),
  ('leased message is not given twice', (select count(*) = 0 from public.bot_claim(repeat('s', 40))));
reset role;
insert into v select 'k1', id::text from bot.outbox where alert_key = 'k1';
insert into r values
  ('the code hash has a key', (select count(*) = 1 from bot.config where key = 'code_pepper' and length(value) = 64));
set local role anon;
select public.bot_ack(repeat('s', 40), '{}', '{}', array[(select val::uuid from v where k = 'k1')]);
reset role;
insert into r values ('an untried message costs no attempt', (select attempts = 0 and leased_until is null from bot.outbox where alert_key = 'k1'));
set local role anon;
insert into v select 'again', count(*)::text from public.bot_claim(repeat('s', 40));
insert into r values ('an untried message is offered again', (select val = '1' from v where k = 'again'));
insert into r values ('stop unlinks', public.bot_stop(repeat('s', 40), 777));
reset role;
insert into r values ('stop deletes waiting texts', (select count(*) = 0 from bot.outbox where owner_id = '00000000-0000-4000-8000-0000000000a1'));
set local role authenticated;
insert into r values ('after stop not linked', not public.telegram_status());
select string_agg(check_name || ': ' || case when ok then 'OK' else 'FAILED' end, E'\n') as report from r;
rollback;
