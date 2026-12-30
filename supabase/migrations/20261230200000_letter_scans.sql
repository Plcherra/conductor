-- Private letter scans: per-user storage, hourly quota, and 7-day expiry tracking.
-- Files live in the private bucket letter-scans. Clients never receive a public URL.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'letter-scans',
  'letter-scans',
  false,
  10485760,
  array['image/jpeg', 'image/png', 'image/webp', 'application/pdf']::text[]
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists letter_scans_insert_own on storage.objects;
drop policy if exists letter_scans_select_own on storage.objects;
drop policy if exists letter_scans_update_own on storage.objects;
drop policy if exists letter_scans_delete_own on storage.objects;

create policy letter_scans_insert_own on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'letter-scans'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy letter_scans_select_own on storage.objects
  for select to authenticated
  using (
    bucket_id = 'letter-scans'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy letter_scans_update_own on storage.objects
  for update to authenticated
  using (
    bucket_id = 'letter-scans'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  with check (
    bucket_id = 'letter-scans'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create policy letter_scans_delete_own on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'letter-scans'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

create table public.letter_scans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  storage_path text not null unique,
  mime_type text not null,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '7 days'),
  constraint letter_scans_path_owner check (
    storage_path like (user_id::text || '/%')
  ),
  constraint letter_scans_mime check (
    mime_type in ('image/jpeg', 'image/png', 'image/webp', 'application/pdf')
  )
);

create index letter_scans_user_created_idx
  on public.letter_scans (user_id, created_at desc);

create index letter_scans_expires_idx
  on public.letter_scans (expires_at);

create table public.letter_scan_rate_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create index letter_scan_rate_events_user_created_idx
  on public.letter_scan_rate_events (user_id, created_at desc);

alter table public.letter_scans enable row level security;
alter table public.letter_scan_rate_events enable row level security;

revoke all on public.letter_scans from anon, authenticated;
revoke all on public.letter_scan_rate_events from anon, authenticated;

grant select, insert, delete on public.letter_scans to authenticated;

create policy letter_scans_select_own on public.letter_scans
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy letter_scans_insert_own on public.letter_scans
  for insert to authenticated
  with check (
    (select auth.uid()) = user_id
    and storage_path like ((select auth.uid()::text) || '/%')
  );

create policy letter_scans_delete_own on public.letter_scans
  for delete to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.reserve_letter_scan_rate(p_limit integer default 12)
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
  perform pg_advisory_xact_lock(hashtextextended(uid::text, 1));
  select count(*)::integer
    into used
  from public.letter_scan_rate_events
  where user_id = uid
    and created_at >= now() - interval '1 hour';
  if used >= p_limit then
    return false;
  end if;
  insert into public.letter_scan_rate_events (user_id) values (uid);
  return true;
end;
$$;

revoke all on function public.reserve_letter_scan_rate(integer) from public, anon, authenticated;
grant execute on function public.reserve_letter_scan_rate(integer) to authenticated;

create or replace function public.expired_letter_scan_paths(p_limit integer default 200)
returns table (storage_path text)
language sql
security definer
set search_path = ''
as $$
  select s.storage_path
  from public.letter_scans as s
  where s.expires_at <= now()
  order by s.expires_at
  limit greatest(p_limit, 1);
$$;

revoke all on function public.expired_letter_scan_paths(integer) from public, anon, authenticated;
grant execute on function public.expired_letter_scan_paths(integer) to service_role;

comment on table public.letter_scans is
  'Private letter uploads. Paths stay in the letter-scans bucket and expire after 7 days.';
comment on function public.reserve_letter_scan_rate(integer) is
  'Atomically reserves one letter-scan request against the caller''s hourly quota.';
comment on function public.expired_letter_scan_paths(integer) is
  'Returns expired letter-scan storage paths for the cleanup Edge Function.';

-- Track expiry even when the client uploads before the Edge Function records the row.
create or replace function public.track_letter_scan_object()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  owner uuid;
begin
  if new.bucket_id is distinct from 'letter-scans' then
    return new;
  end if;
  begin
    owner := ((storage.foldername(new.name))[1])::uuid;
  exception
    when invalid_text_representation then
      return new;
  end;
  if coalesce(new.metadata->>'mimetype', '') not in (
    'image/jpeg', 'image/png', 'image/webp', 'application/pdf'
  ) then
    return new;
  end if;
  insert into public.letter_scans (user_id, storage_path, mime_type)
  values (
    owner,
    new.name,
    new.metadata->>'mimetype'
  )
  on conflict (storage_path) do nothing;
  return new;
end;
$$;

drop trigger if exists track_letter_scan_object on storage.objects;
create trigger track_letter_scan_object
  after insert on storage.objects
  for each row
  execute procedure public.track_letter_scan_object();

-- pg_cron trims old quota rows. The cleanup-letter-scans Edge Function deletes
-- the actual files through the Storage API so objects leave the bucket.
do $$
begin
  create extension if not exists pg_cron with schema pg_catalog;
exception
  when others then
    raise notice 'pg_cron is not available: %', sqlerrm;
end
$$;

do $$
begin
  if to_regclass('cron.job') is null then
    return;
  end if;
  if exists (select 1 from cron.job where jobname = 'cleanup-letter-scans') then
    perform cron.unschedule('cleanup-letter-scans');
  end if;
  perform cron.schedule(
    'cleanup-letter-scans',
    '20 4 * * *',
    $cron$
      delete from public.letter_scan_rate_events
      where created_at < now() - interval '2 days';
    $cron$
  );
exception
  when others then
    raise notice 'could not schedule letter scan cleanup: %', sqlerrm;
end
$$;
