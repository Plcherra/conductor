-- Follow-up to 20261230200000: lock letter-scan quota to the service role,
-- hide the storage trigger function from API roles, and schedule Storage API
-- cleanup with a Vault secret. Do not delete storage.objects rows in SQL.

create table if not exists public.letter_scan_rate_limits (
  id smallint primary key default 1,
  per_hour integer not null default 12,
  constraint letter_scan_rate_limits_singleton check (id = 1),
  constraint letter_scan_rate_limits_positive check (per_hour > 0 and per_hour <= 1000)
);

insert into public.letter_scan_rate_limits (id, per_hour)
values (1, 12)
on conflict (id) do nothing;

alter table public.letter_scan_rate_limits enable row level security;
revoke all on public.letter_scan_rate_limits from public, anon, authenticated;

drop function if exists public.reserve_letter_scan_rate(integer);

create or replace function public.reserve_letter_scan_rate(p_user_id uuid)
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
  from public.letter_scan_rate_limits
  where id = 1;

  if lim is null then
    lim := 12;
  end if;

  perform pg_advisory_xact_lock(hashtextextended(p_user_id::text, 1));

  select count(*)::integer
    into used
  from public.letter_scan_rate_events
  where user_id = p_user_id
    and created_at >= now() - interval '1 hour';

  if used >= lim then
    return false;
  end if;

  insert into public.letter_scan_rate_events (user_id) values (p_user_id);
  return true;
end;
$$;

revoke all on function public.reserve_letter_scan_rate(uuid) from public, anon, authenticated;
grant execute on function public.reserve_letter_scan_rate(uuid) to service_role;

revoke all on function public.track_letter_scan_object() from public, anon, authenticated;

comment on table public.letter_scan_rate_limits is
  'Server-side letter-scan quota. Clients cannot read or change this table.';
comment on function public.reserve_letter_scan_rate(uuid) is
  'Atomically reserves one letter-scan request against the server-side hourly quota. Callable only with the service role.';

-- Vault holds the cron secret and project URL. The cleanup Edge Function
-- checks the secret through a service-role RPC; it never needs a dashboard secret.
do $$
begin
  if not exists (
    select 1
    from vault.decrypted_secrets
    where name = 'letter_scan_cron_secret'
  ) then
    perform vault.create_secret(
      encode(extensions.gen_random_bytes(32), 'hex'),
      'letter_scan_cron_secret',
      'Shared secret for scheduled letter-scan cleanup'
    );
  end if;

  if not exists (
    select 1
    from vault.decrypted_secrets
    where name = 'letter_scan_project_url'
  ) then
    perform vault.create_secret(
      'https://pkowdlmebkayaapdcrnn.supabase.co',
      'letter_scan_project_url',
      'Project URL used by pg_cron to invoke cleanup-letter-scans'
    );
  end if;
end
$$;

create or replace function public.letter_scan_cron_secret_matches(p_secret text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  stored text;
begin
  if p_secret is null or length(p_secret) = 0 then
    return false;
  end if;

  select decrypted_secret
    into stored
  from vault.decrypted_secrets
  where name = 'letter_scan_cron_secret';

  return stored is not null
    and length(stored) = length(p_secret)
    and stored = p_secret;
end;
$$;

revoke all on function public.letter_scan_cron_secret_matches(text) from public, anon, authenticated;
grant execute on function public.letter_scan_cron_secret_matches(text) to service_role;

comment on function public.letter_scan_cron_secret_matches(text) is
  'Returns true when the caller secret matches the Vault letter-scan cron secret. Callable only with the service role.';

do $$
begin
  create extension if not exists pg_net with schema extensions;
exception
  when others then
    raise notice 'pg_net is not available: %', sqlerrm;
end
$$;

create or replace function public.invoke_letter_scan_cleanup()
returns bigint
language plpgsql
security definer
set search_path = ''
as $$
declare
  project_url text;
  cron_secret text;
  request_id bigint;
begin
  select decrypted_secret
    into project_url
  from vault.decrypted_secrets
  where name = 'letter_scan_project_url';

  select decrypted_secret
    into cron_secret
  from vault.decrypted_secrets
  where name = 'letter_scan_cron_secret';

  if project_url is null or cron_secret is null then
    raise notice 'letter scan cleanup skipped: Vault secret or project URL is missing';
    return null;
  end if;

  if to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is null then
    raise notice 'letter scan cleanup skipped: pg_net is not available';
    return null;
  end if;

  select net.http_post(
    url := rtrim(project_url, '/') || '/functions/v1/cleanup-letter-scans',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'x-cron-secret', cron_secret
    ),
    body := '{}'::jsonb,
    timeout_milliseconds := 120000
  )
    into request_id;

  return request_id;
end;
$$;

revoke all on function public.invoke_letter_scan_cleanup() from public, anon, authenticated;

comment on function public.invoke_letter_scan_cleanup() is
  'Asks cleanup-letter-scans to delete uploads older than 7 days through the Storage API.';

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
  if to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is null then
    raise notice 'letter scan upload cleanup was not scheduled: pg_net is not available';
    return;
  end if;
  if exists (select 1 from cron.job where jobname = 'invoke-letter-scan-cleanup') then
    perform cron.unschedule('invoke-letter-scan-cleanup');
  end if;
  perform cron.schedule(
    'invoke-letter-scan-cleanup',
    '25 4 * * *',
    $cron$
      select public.invoke_letter_scan_cleanup();
    $cron$
  );
exception
  when others then
    raise notice 'could not schedule letter scan upload cleanup: %', sqlerrm;
end
$$;
