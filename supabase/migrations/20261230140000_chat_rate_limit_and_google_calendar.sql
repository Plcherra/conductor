-- Chat rate limiting, Google OAuth state, and encrypted Google tokens.
-- Token columns are never granted to anon or authenticated.

create table public.chat_rate_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create index chat_rate_events_user_created_idx
  on public.chat_rate_events (user_id, created_at desc);

create table public.google_oauth_states (
  state_hash text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  scopes text[] not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  used_at timestamptz
);

create index google_oauth_states_user_idx
  on public.google_oauth_states (user_id);

create index google_oauth_states_expires_idx
  on public.google_oauth_states (expires_at);

create table public.google_connections (
  user_id uuid primary key references auth.users (id) on delete cascade,
  google_email text,
  google_sub text,
  scopes text[] not null default '{}'::text[],
  refresh_token_encrypted text not null,
  access_token_encrypted text,
  access_token_expires_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.chat_rate_events enable row level security;
alter table public.google_oauth_states enable row level security;
alter table public.google_connections enable row level security;

revoke all on public.chat_rate_events from anon, authenticated;
revoke all on public.google_oauth_states from anon, authenticated;
revoke all on public.google_connections from anon, authenticated;

grant select, insert on public.chat_rate_events to authenticated;

create policy chat_rate_events_select_own on public.chat_rate_events
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy chat_rate_events_insert_own on public.chat_rate_events
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

-- No client policies on google_oauth_states or google_connections.
-- Edge Functions use the service role for those tables.

create view public.google_connection_status
with (security_invoker = false) as
select
  user_id,
  google_email,
  scopes,
  access_token_expires_at,
  updated_at
from public.google_connections
where user_id = (select auth.uid());

revoke all on public.google_connection_status from anon, authenticated;
grant select on public.google_connection_status to authenticated;

comment on table public.google_connections is
  'Encrypted Google OAuth tokens. Clients cannot read this table; use google_connection_status.';
comment on view public.google_connection_status is
  'Safe Google connection metadata for the signed-in user. Token columns are omitted.';
