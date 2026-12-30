-- Follow-up to 20261230140000: atomic chat quota, OAuth session binding,
-- pending Google tokens, and a caller-only connection status function.

alter table public.google_oauth_states
  add column if not exists user_id_hash text,
  add column if not exists nonce_hash text;

create table if not exists public.google_oauth_pending (
  ticket_hash text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  nonce_hash text not null,
  google_email text,
  google_sub text,
  scopes text[] not null default '{}'::text[],
  refresh_token_encrypted text not null,
  access_token_encrypted text not null,
  access_token_expires_at timestamptz not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null
);

create index if not exists google_oauth_pending_user_idx
  on public.google_oauth_pending (user_id);

create index if not exists google_oauth_pending_expires_idx
  on public.google_oauth_pending (expires_at);

alter table public.google_oauth_pending enable row level security;
revoke all on public.google_oauth_pending from anon, authenticated;

drop view if exists public.google_connection_status;

create or replace function public.google_connection_status()
returns table (
  user_id uuid,
  google_email text,
  scopes text[],
  access_token_expires_at timestamptz,
  updated_at timestamptz
)
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    return;
  end if;
  return query
  select
    c.user_id,
    c.google_email,
    c.scopes,
    c.access_token_expires_at,
    c.updated_at
  from public.google_connections as c
  where c.user_id = auth.uid();
end;
$$;

revoke all on function public.google_connection_status() from public, anon, authenticated;
grant execute on function public.google_connection_status() to authenticated;

create or replace function public.reserve_chat_rate(p_limit integer default 40)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid;
  used integer;
begin
  uid := auth.uid();
  if uid is null then
    return false;
  end if;
  perform pg_advisory_xact_lock(hashtextextended(uid::text, 0));
  select count(*)::integer
    into used
  from public.chat_rate_events
  where user_id = uid
    and created_at >= now() - interval '1 hour';
  if used >= p_limit then
    return false;
  end if;
  insert into public.chat_rate_events (user_id) values (uid);
  return true;
end;
$$;

revoke all on function public.reserve_chat_rate(integer) from public, anon, authenticated;
grant execute on function public.reserve_chat_rate(integer) to authenticated;

comment on function public.google_connection_status() is
  'Returns the caller''s Google connection metadata only. Token columns are never returned.';
comment on function public.reserve_chat_rate(integer) is
  'Atomically reserves one chat request against the caller''s hourly quota.';
