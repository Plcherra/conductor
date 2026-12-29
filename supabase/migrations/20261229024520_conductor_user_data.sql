create table public.profiles (
  user_id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  language text not null default 'pt',
  country_code text not null default 'BR',
  dialect text not null default 'pt-BR',
  state_code text not null default 'MA',
  completed boolean not null default false,
  updated_at timestamptz not null default now()
);

create table public.conversations (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  title text not null,
  language text not null,
  updated_at timestamptz not null default now()
);

create index conversations_user_updated_idx
  on public.conversations (user_id, updated_at desc);

create table public.messages (
  id text primary key,
  conversation_id text not null references public.conversations (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role text not null check (role in ('user', 'assistant')),
  body text not null,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index messages_conversation_created_idx
  on public.messages (conversation_id, created_at);

create table public.service_sessions (
  user_id uuid not null references auth.users (id) on delete cascade,
  service_id text not null,
  status text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, service_id)
);

create table public.linked_accounts (
  user_id uuid not null references auth.users (id) on delete cascade,
  account_id text not null,
  linked_at timestamptz not null default now(),
  primary key (user_id, account_id)
);

alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;
alter table public.service_sessions enable row level security;
alter table public.linked_accounts enable row level security;

revoke all on public.profiles from anon, authenticated;
revoke all on public.conversations from anon, authenticated;
revoke all on public.messages from anon, authenticated;
revoke all on public.service_sessions from anon, authenticated;
revoke all on public.linked_accounts from anon, authenticated;

grant select, insert, update, delete on public.profiles to authenticated;
grant select, insert, update, delete on public.conversations to authenticated;
grant select, insert, update, delete on public.messages to authenticated;
grant select, insert, update, delete on public.service_sessions to authenticated;
grant select, insert, update, delete on public.linked_accounts to authenticated;

create policy profiles_own on public.profiles
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy conversations_own on public.conversations
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy messages_own on public.messages
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy service_sessions_own on public.service_sessions
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy linked_accounts_own on public.linked_accounts
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
