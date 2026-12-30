-- Gmail uses the existing encrypted Google token tables; no new token columns.
-- Chat quota: hourly limit is server-side, and only the service role may reserve.

create table if not exists public.chat_rate_limits (
  id smallint primary key default 1,
  per_hour integer not null default 40,
  constraint chat_rate_limits_singleton check (id = 1),
  constraint chat_rate_limits_positive check (per_hour > 0 and per_hour <= 1000)
);

insert into public.chat_rate_limits (id, per_hour)
values (1, 40)
on conflict (id) do nothing;

alter table public.chat_rate_limits enable row level security;
revoke all on public.chat_rate_limits from public, anon, authenticated;

drop function if exists public.reserve_chat_rate(integer);

create or replace function public.reserve_chat_rate(p_user_id uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  used integer;
  lim integer;
begin
  if p_user_id is null then
    return false;
  end if;

  select per_hour
    into lim
  from public.chat_rate_limits
  where id = 1;

  if lim is null then
    lim := 40;
  end if;

  perform pg_advisory_xact_lock(hashtextextended(p_user_id::text, 0));

  select count(*)::integer
    into used
  from public.chat_rate_events
  where user_id = p_user_id
    and created_at >= now() - interval '1 hour';

  if used >= lim then
    return false;
  end if;

  insert into public.chat_rate_events (user_id) values (p_user_id);
  return true;
end;
$$;

revoke all on function public.reserve_chat_rate(uuid) from public, anon, authenticated;
grant execute on function public.reserve_chat_rate(uuid) to service_role;

comment on table public.chat_rate_limits is
  'Server-side chat quota. Clients cannot read or change this table.';
comment on function public.reserve_chat_rate(uuid) is
  'Atomically reserves one chat request against the server-side hourly quota. Callable only with the service role.';
