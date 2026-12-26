-- Ownership check for the cloud mirror. Changes nothing: everything is
-- rolled back. Run in the SQL editor; it returns one row per check.
begin;
insert into auth.users (id, email) values
  ('00000000-0000-4000-8000-0000000000a1', 'a@example.invalid'),
  ('00000000-0000-4000-8000-0000000000b2', 'b@example.invalid');
create temp table results (check_name text, ok boolean);
grant all on results to authenticated;

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
select public.push_watch('10000000-0000-4000-8000-000000000001', '{"n":1}', now() - interval '1 hour');
select public.push_watch('10000000-0000-4000-8000-000000000001', '{"n":0}', now() - interval '2 hours');
select public.push_observation('20000000-0000-4000-8000-000000000001', '10000000-0000-4000-8000-000000000001', '{"p":1}', now(), null);
select public.push_observation('20000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-000000000001', '{"p":2}', now() - interval '16 days', null);
insert into results values
  ('owner reads own watch', (select count(*) = 1 from public.watches)),
  ('older change is ignored', (select data->>'n' = '1' from public.watches)),
  ('expired history is not stored', (select count(*) = 1 from public.observations));

select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000b2","role":"authenticated"}', true);
select public.push_watch('10000000-0000-4000-8000-000000000001', '{"n":666}', now());
select public.push_watch('10000000-0000-4000-8000-000000000001', '{}', now(), true);
select public.push_observation('20000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-000000000001', '{"p":3}', now(), null);
insert into results values
  ('stranger sees no watches', (select count(*) = 0 from public.watches)),
  ('stranger sees no history', (select count(*) = 0 from public.observations));
do $$ begin
  begin
    insert into public.watches (id, data, updated_at) values (gen_random_uuid(), '{}', now());
    insert into results values ('direct write is refused', false);
  exception when insufficient_privilege then
    insert into results values ('direct write is refused', true);
  end;
end $$;

select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-0000000000a1","role":"authenticated"}', true);
insert into results values
  ('stranger could not change it', (select data->>'n' = '1' and deleted_at is null from public.watches)),
  ('stranger could not add history', (select count(*) = 1 from public.observations));
select public.push_watch('10000000-0000-4000-8000-000000000001', '{}', now() - interval '3 hours', true);
insert into results values
  ('older deletion changes nothing', (select deleted_at is null from public.watches)
    and (select count(*) = 1 from public.observations));
select public.push_watch('10000000-0000-4000-8000-000000000001', '{}', now(), true);
insert into results values
  ('deletion leaves an empty tombstone', (select data = '{}' and deleted_at is not null from public.watches)),
  ('deletion removes history', (select count(*) = 0 from public.observations));
select public.delete_my_account();
insert into results values ('account deletion removes rows', (select count(*) = 0 from public.watches));
select string_agg(check_name || ': ' || case when ok then 'OK' else 'FAILED' end, E'\n') as report from results;
rollback;
