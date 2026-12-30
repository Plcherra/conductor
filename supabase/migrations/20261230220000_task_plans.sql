-- Per-user Grok-guided task checklists. Progress (checked steps) stays with
-- the signed-in account. Official government sites remain handoff links.

create table public.task_plans (
  id text primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  conversation_id text,
  goal text not null,
  language text not null,
  title text not null,
  summary text not null default '',
  topic text not null default 'general',
  checklist jsonb not null default '[]'::jsonb,
  documents jsonb not null default '[]'::jsonb,
  official_links jsonb not null default '[]'::jsonb,
  deadlines jsonb not null default '[]'::jsonb,
  locations jsonb not null default '[]'::jsonb,
  checked_step_ids text[] not null default '{}'::text[],
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index task_plans_user_updated_idx
  on public.task_plans (user_id, updated_at desc);

create index task_plans_conversation_idx
  on public.task_plans (user_id, conversation_id, updated_at desc);

alter table public.task_plans enable row level security;

revoke all on public.task_plans from anon, authenticated;

grant select, insert, update, delete on public.task_plans to authenticated;

create policy task_plans_own on public.task_plans
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
