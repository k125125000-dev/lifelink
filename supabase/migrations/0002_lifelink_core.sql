-- SR-001/002/004/005/007/015, DR-001..007, FR-REQ-001/004/009,
-- FR-DON-001, FR-INV-001, FR-STA-001, UX-008: core schema and deny-by-default.
begin;

create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, supabase_auth_admin;

create type public.app_role as enum
  ('requester', 'donor', 'bank_staff', 'bank_admin', 'platform_admin');
create type public.blood_group as enum
  ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-');
create type public.blood_component as enum
  ('whole_blood', 'red_cells', 'platelets', 'plasma');
create type public.request_urgency as enum
  ('emergency', 'urgent', 'scheduled');
create type public.request_status as enum
  ('draft', 'pending_verification', 'active', 'reserved',
   'partially_fulfilled', 'fulfilled', 'rejected', 'cancelled', 'expired');
create type public.response_status as enum
  ('alerted', 'viewed', 'accepted', 'on_the_way', 'arrived', 'donated',
   'deferred', 'declined', 'no_response', 'cancelled', 'no_show', 'backup');
create type public.stock_state as enum ('ok', 'low', 'out', 'unverified');

alter table public.profiles
  add column if not exists locale text not null default 'en'
    check (locale in ('en', 'ur')),
  add column if not exists updated_at timestamptz not null default now();

create table public.account_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table public.blood_banks (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  city text,
  address text,
  location extensions.geography(point, 4326),
  is_active boolean not null default false,
  is_synthetic boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.hospitals (
  id uuid primary key default gen_random_uuid(),
  blood_bank_id uuid references public.blood_banks(id) on delete set null,
  name text not null,
  city text,
  address text,
  location extensions.geography(point, 4326),
  is_active boolean not null default false,
  is_synthetic boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.staff_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  blood_bank_id uuid references public.blood_banks(id) on delete cascade,
  role public.app_role not null
    check (role in ('bank_staff', 'bank_admin', 'platform_admin')),
  created_at timestamptz not null default now(),
  check ((role = 'platform_admin') or blood_bank_id is not null)
);
create unique index staff_memberships_bank_role_uidx
  on public.staff_memberships(user_id, blood_bank_id, role) where blood_bank_id is not null;
create unique index staff_memberships_platform_admin_uidx
  on public.staff_memberships(user_id, role) where blood_bank_id is null;

create table public.donor_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  blood_group public.blood_group,
  location extensions.geography(point, 4326),
  service_area text,
  location_consent_at timestamptz,
  contact_consent_at timestamptz,
  is_available boolean not null default false,
  self_declared_available boolean not null default false,
  updated_at timestamptz not null default now()
);

create table public.blood_requests (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references auth.users(id) on delete restrict,
  hospital_id uuid not null references public.hospitals(id) on delete restrict,
  blood_group public.blood_group not null,
  component public.blood_component not null,
  units integer not null check (units > 0),
  urgency public.request_urgency not null,
  needed_by timestamptz not null,
  status public.request_status not null default 'pending_verification',
  is_fast_lane boolean not null default false,
  verified_by uuid references auth.users(id) on delete set null,
  verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((status <> 'active') or verified_at is not null or is_fast_lane)
);

create table public.request_events (
  id bigint generated always as identity primary key,
  request_id uuid not null references public.blood_requests(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  event_type text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.donor_responses (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.blood_requests(id) on delete cascade,
  donor_id uuid not null references auth.users(id) on delete restrict,
  status public.response_status not null default 'alerted',
  responded_at timestamptz,
  arrived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (request_id, donor_id)
);

create table public.inventory (
  id uuid primary key default gen_random_uuid(),
  blood_bank_id uuid not null references public.blood_banks(id) on delete cascade,
  blood_group public.blood_group not null,
  component public.blood_component not null,
  units integer not null check (units >= 0),
  state public.stock_state not null default 'unverified',
  expires_at timestamptz,
  verified_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);

create table public.reservations (
  id uuid primary key default gen_random_uuid(),
  request_id uuid not null references public.blood_requests(id) on delete restrict,
  inventory_id uuid not null references public.inventory(id) on delete restrict,
  units integer not null check (units > 0),
  expires_at timestamptz not null,
  released_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.donations (
  id uuid primary key default gen_random_uuid(),
  response_id uuid not null unique references public.donor_responses(id) on delete restrict,
  donor_id uuid not null references auth.users(id) on delete restrict,
  blood_bank_id uuid not null references public.blood_banks(id) on delete restrict,
  recorded_by uuid not null references auth.users(id) on delete restrict,
  recorded_at timestamptz not null default now(),
  staff_note text
);

create table public.idempotency_keys (
  user_id uuid not null references auth.users(id) on delete cascade,
  scope text not null,
  idempotency_key text not null,
  payload_hash text not null,
  result_id uuid not null,
  created_at timestamptz not null default now(),
  primary key (user_id, scope, idempotency_key)
);

create table public.outbox_events (
  id bigint generated always as identity primary key,
  event_type text not null,
  aggregate_id uuid not null,
  payload jsonb not null,
  created_at timestamptz not null default now(),
  published_at timestamptz,
  attempts integer not null default 0 check (attempts >= 0)
);

create table public.complaints (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete restrict,
  request_id uuid references public.blood_requests(id) on delete set null,
  category text not null,
  description text not null,
  status text not null default 'open' check (status in ('open', 'reviewing', 'closed')),
  created_at timestamptz not null default now()
);

create table public.notification_devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  device_token text not null,
  platform text not null check (platform in ('android', 'ios')),
  push_enabled boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, device_token)
);

create table public.audit_log (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  resource_type text not null,
  resource_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index blood_banks_location_gix on public.blood_banks using gist (location);
create index hospitals_location_gix on public.hospitals using gist (location);
create index donors_location_gix on public.donor_profiles using gist (location);
create index requests_status_deadline_idx
  on public.blood_requests(status, needed_by) where status not in ('fulfilled', 'rejected', 'cancelled', 'expired');
create index requests_requester_idx on public.blood_requests(requester_id, created_at desc);
create index responses_donor_idx on public.donor_responses(donor_id, created_at desc);
create index inventory_bank_group_idx on public.inventory(blood_bank_id, blood_group, component);
create index reservations_request_idx on public.reservations(request_id, expires_at);
create index outbox_unpublished_idx on public.outbox_events(created_at) where published_at is null;
create index complaints_reporter_idx on public.complaints(reporter_id, created_at desc);

create or replace function private.is_platform_admin(p_user_id uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.staff_memberships sm
    where sm.user_id = p_user_id and sm.role = 'platform_admin'
  );
$$;

create or replace function private.is_bank_staff(p_bank_id uuid, p_user_id uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select coalesce(private.is_platform_admin(p_user_id), false) or exists (
    select 1 from public.staff_memberships sm
    where sm.user_id = p_user_id
      and sm.blood_bank_id = p_bank_id
      and sm.role in ('bank_staff', 'bank_admin')
  );
$$;

create or replace function private.can_view_request(p_request_id uuid, p_user_id uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.blood_requests r
    join public.hospitals h on h.id = r.hospital_id
    where r.id = p_request_id
      and (
        r.requester_id = p_user_id
        or private.is_platform_admin(p_user_id)
        or private.is_bank_staff(h.blood_bank_id, p_user_id)
        or exists (
          select 1 from public.donor_responses dr
          where dr.request_id = r.id and dr.donor_id = p_user_id
            and dr.status in ('accepted', 'on_the_way', 'arrived', 'donated')
        )
      )
  );
$$;

create or replace function private.can_access_request_document(p_request_id uuid, p_user_id uuid)
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.blood_requests r
    join public.hospitals h on h.id = r.hospital_id
    where r.id = p_request_id
      and (r.requester_id = p_user_id or private.is_bank_staff(h.blood_bank_id, p_user_id))
  );
$$;

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id) on conflict (id) do nothing;
  insert into public.account_roles (user_id, role)
    values (new.id, 'requester') on conflict do nothing;
  return new;
end;
$$;

create trigger on_auth_user_created_lifelink
  after insert on auth.users
  for each row execute function public.handle_new_auth_user();

create or replace function public.enable_donor_account()
returns void
language plpgsql security definer
set search_path = ''
as $$
declare v_user_id uuid := auth.uid();
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  insert into public.account_roles(user_id, role) values (v_user_id, 'donor')
    on conflict do nothing;
  insert into public.donor_profiles(user_id) values (v_user_id)
    on conflict (user_id) do nothing;
end;
$$;

create or replace function public.create_blood_request(
  p_idempotency_key text,
  p_payload jsonb
)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_hash text;
  v_existing public.idempotency_keys%rowtype;
  v_request_id uuid := gen_random_uuid();
  v_hospital_id uuid;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  if p_idempotency_key is null or length(p_idempotency_key) not between 8 and 128 then
    raise exception 'invalid_idempotency_key';
  end if;
  if p_payload is null or jsonb_typeof(p_payload) <> 'object' then
    raise exception 'invalid_request_payload';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text || ':create_request:' || p_idempotency_key, 0)
  );
  v_hash := pg_catalog.md5(p_payload::text);
  select * into v_existing from public.idempotency_keys
    where user_id = v_user_id and scope = 'create_request'
      and idempotency_key = p_idempotency_key;
  if found then
    if v_existing.payload_hash <> v_hash then raise exception 'idempotency_key_reused'; end if;
    return v_existing.result_id;
  end if;

  v_hospital_id := (p_payload->>'hospital_id')::uuid;
  if not exists (
    select 1 from public.hospitals h where h.id = v_hospital_id and h.is_active
  ) then raise exception 'hospital_unavailable'; end if;

  insert into public.blood_requests (
    id, requester_id, hospital_id, blood_group, component, units, urgency, needed_by
  ) values (
    v_request_id, v_user_id, v_hospital_id,
    (p_payload->>'blood_group')::public.blood_group,
    (p_payload->>'component')::public.blood_component,
    (p_payload->>'units')::integer,
    (p_payload->>'urgency')::public.request_urgency,
    (p_payload->>'needed_by')::timestamptz
  );
  insert into public.idempotency_keys(user_id, scope, idempotency_key, payload_hash, result_id)
    values (v_user_id, 'create_request', p_idempotency_key, v_hash, v_request_id);
  insert into public.request_events(request_id, actor_id, event_type)
    values (v_request_id, v_user_id, 'request_created');
  insert into public.outbox_events(event_type, aggregate_id, payload)
    values ('RequestCreated', v_request_id, jsonb_build_object('request_id', v_request_id));
  return v_request_id;
end;
$$;

create or replace function public.custom_access_token_hook(event jsonb)
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_user_id uuid := (event->>'user_id')::uuid;
  v_claims jsonb := event->'claims';
  v_roles jsonb;
  v_bank_ids jsonb;
begin
  select coalesce(jsonb_agg(distinct ar.role::text), '[]'::jsonb)
    into v_roles from public.account_roles ar where ar.user_id = v_user_id;
  select coalesce(jsonb_agg(distinct sm.blood_bank_id::text)
                   filter (where sm.blood_bank_id is not null), '[]'::jsonb)
    into v_bank_ids from public.staff_memberships sm where sm.user_id = v_user_id;
  v_claims := jsonb_set(coalesce(v_claims, '{}'::jsonb), '{app_roles}', v_roles, true);
  v_claims := jsonb_set(v_claims, '{blood_bank_ids}', v_bank_ids, true);
  return jsonb_set(event, '{claims}', v_claims, true);
end;
$$;

create or replace function public.public_summary()
returns jsonb
language sql stable security definer
set search_path = ''
as $$
  select jsonb_build_object(
    'sampleData', (
      exists (select 1 from public.blood_banks b where b.is_synthetic)
      or exists (select 1 from public.hospitals h where h.is_synthetic)
    ),
    'counts', jsonb_build_object(
      'registeredDonors', (
        select count(*)::integer from public.account_roles ar where ar.role = 'donor'
      ),
      'coordinatedRequests', (
        select count(*)::integer from public.blood_requests
      ),
      'partnerBanks', (
        select count(*)::integer from public.blood_banks
        where is_active and not is_synthetic
      )
    )
  );
$$;

-- All exposed tables are closed first. Policies and narrow grants are then added.
revoke all on all tables in schema public from anon, authenticated;
revoke all on all sequences in schema public from anon, authenticated;

alter table public.profiles enable row level security;
alter table public.account_roles enable row level security;
alter table public.blood_banks enable row level security;
alter table public.hospitals enable row level security;
alter table public.staff_memberships enable row level security;
alter table public.donor_profiles enable row level security;
alter table public.blood_requests enable row level security;
alter table public.request_events enable row level security;
alter table public.donor_responses enable row level security;
alter table public.inventory enable row level security;
alter table public.reservations enable row level security;
alter table public.donations enable row level security;
alter table public.idempotency_keys enable row level security;
alter table public.outbox_events enable row level security;
alter table public.complaints enable row level security;
alter table public.notification_devices enable row level security;
alter table public.audit_log enable row level security;

drop policy if exists profiles_select_own on public.profiles;
drop policy if exists profiles_insert_own on public.profiles;
drop policy if exists profiles_update_own on public.profiles;
drop policy if exists profiles_delete_own on public.profiles;

create policy profiles_select_own on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy profiles_insert_own on public.profiles for insert to authenticated
  with check (id = (select auth.uid()));
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy profiles_delete_own on public.profiles for delete to authenticated
  using (id = (select auth.uid()));
create policy banks_read_active on public.blood_banks for select to authenticated
  using (is_active);
create policy hospitals_read_active on public.hospitals for select to authenticated
  using (is_active);
create policy memberships_read_own on public.staff_memberships for select to authenticated
  using (user_id = (select auth.uid()));
create policy donor_profiles_read_own on public.donor_profiles for select to authenticated
  using (user_id = (select auth.uid()));
create policy donor_profiles_insert_own on public.donor_profiles for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy donor_profiles_update_own on public.donor_profiles for update to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy requests_read_participants on public.blood_requests for select to authenticated
  using (private.can_view_request(id, (select auth.uid())));
create policy request_events_read_requester_or_staff on public.request_events
  for select to authenticated using (
    exists (
      select 1 from public.blood_requests r
      join public.hospitals h on h.id = r.hospital_id
      where r.id = request_id and (
        r.requester_id = (select auth.uid())
        or private.is_bank_staff(h.blood_bank_id, (select auth.uid()))
      )
    )
  );
create policy responses_read_owner_or_staff on public.donor_responses
  for select to authenticated using (
    donor_id = (select auth.uid()) or exists (
      select 1 from public.blood_requests r
      join public.hospitals h on h.id = r.hospital_id
      where r.id = request_id and private.is_bank_staff(h.blood_bank_id, (select auth.uid()))
    )
  );
create policy inventory_read_own_bank on public.inventory for select to authenticated
  using (private.is_bank_staff(blood_bank_id, (select auth.uid())));
create policy reservations_read_requester_or_staff on public.reservations
  for select to authenticated using (
    exists (
      select 1 from public.blood_requests r
      join public.hospitals h on h.id = r.hospital_id
      where r.id = request_id and (
        r.requester_id = (select auth.uid())
        or private.is_bank_staff(h.blood_bank_id, (select auth.uid()))
      )
    )
  );
create policy donations_read_participants on public.donations for select to authenticated
  using (
    donor_id = (select auth.uid())
    or private.is_bank_staff(blood_bank_id, (select auth.uid()))
    or exists (
      select 1 from public.donor_responses dr
      join public.blood_requests r on r.id = dr.request_id
      where dr.id = response_id and r.requester_id = (select auth.uid())
    )
  );
create policy complaints_read_reporter on public.complaints for select to authenticated
  using (reporter_id = (select auth.uid()));
create policy complaints_insert_reporter on public.complaints for insert to authenticated
  with check (reporter_id = (select auth.uid()));
create policy devices_manage_own on public.notification_devices for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- No direct client writes to workflow tables; use authenticated RPCs only.
grant select, insert, update, delete on public.profiles to authenticated;
grant select on public.blood_banks, public.hospitals, public.staff_memberships to authenticated;
grant select, insert, update on public.donor_profiles to authenticated;
grant select on public.blood_requests, public.request_events, public.donor_responses,
  public.inventory, public.reservations, public.donations, public.complaints to authenticated;
grant insert, select on public.complaints to authenticated;
grant select, insert, update, delete on public.notification_devices to authenticated;

revoke all on public.account_roles, public.idempotency_keys, public.outbox_events, public.audit_log
  from anon, authenticated;
grant select on public.account_roles, public.staff_memberships to supabase_auth_admin;
create policy auth_admin_read_roles on public.account_roles for select to supabase_auth_admin
  using (true);
create policy auth_admin_read_memberships on public.staff_memberships for select to supabase_auth_admin
  using (true);

grant execute on function private.is_platform_admin(uuid) to authenticated, supabase_auth_admin;
grant execute on function private.is_bank_staff(uuid, uuid) to authenticated, supabase_auth_admin;
grant execute on function private.can_view_request(uuid, uuid) to authenticated;
grant execute on function private.can_access_request_document(uuid, uuid) to authenticated;
revoke all on function public.handle_new_auth_user() from public, anon, authenticated;
revoke all on function public.enable_donor_account() from public, anon;
grant execute on function public.enable_donor_account() to authenticated;
revoke all on function public.create_blood_request(text, jsonb) from public, anon;
grant execute on function public.create_blood_request(text, jsonb) to authenticated;
revoke all on function public.custom_access_token_hook(jsonb) from public, anon, authenticated;
grant execute on function public.custom_access_token_hook(jsonb) to supabase_auth_admin;
revoke all on function public.public_summary() from public;
grant execute on function public.public_summary() to anon, authenticated;

-- Private request documents. Object keys start requests/<request UUID>/...
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('request-documents', 'request-documents', false, 10485760,
        array['application/pdf', 'image/jpeg', 'image/png'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;
create policy request_documents_read_authorized on storage.objects for select to authenticated
  using (
    bucket_id = 'request-documents'
    and (storage.foldername(name))[1] = 'requests'
    and (storage.foldername(name))[2] ~* '^[0-9a-f-]{36}$'
    and private.can_access_request_document(((storage.foldername(name))[2])::uuid, (select auth.uid()))
  );
create policy request_documents_upload_requester on storage.objects for insert to authenticated
  with check (
    bucket_id = 'request-documents'
    and (storage.foldername(name))[1] = 'requests'
    and (storage.foldername(name))[2] ~* '^[0-9a-f-]{36}$'
    and exists (
      select 1 from public.blood_requests r
      where r.id = ((storage.foldername(name))[2])::uuid
        and r.requester_id = (select auth.uid())
    )
  );

-- Only authorized participants may join request-scoped private channels.
create policy lifelink_private_request_channels on realtime.messages
  for select to authenticated using (
    extension = 'broadcast'
    and realtime.topic() like 'request:%'
    and substring(realtime.topic() from 9) ~* '^[0-9a-f-]{36}$'
    and private.can_view_request(substring(realtime.topic() from 9)::uuid, (select auth.uid()))
  );

commit;
