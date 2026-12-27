-- A pin that was released on one device has to stay long enough for the
-- others to hear of it; without this the nightly clean-up removed it first
-- and they kept the pin for ever.
alter table public.observations add column released_at timestamptz;

create function bot.note_release() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.released_at := now();
  return new;
end;
$$;
revoke execute on function bot.note_release() from public, anon, authenticated;

create trigger observations_released before update of pinned_at on public.observations
  for each row when (old.pinned_at is not null and new.pinned_at is null)
  execute function bot.note_release();

select cron.schedule('air-monitor-retention', '17 3 * * *', $cron$
  delete from public.observations where pinned_at is null and observed_at < now() - interval '15 days'
    and (released_at is null or released_at < now() - interval '60 days');
  delete from public.watches where deleted_at < now() - interval '400 days';
$cron$);
