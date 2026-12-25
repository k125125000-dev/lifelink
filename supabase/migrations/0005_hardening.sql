-- SR-002/003/007/015 + NFR performance: hardening pass.
--
-- Everything here is additive and idempotent so it can be applied to an
-- existing project without a rewrite: audit trail, abuse limits, integrity
-- constraints that were implicit in the SRS, and the indexes the hot read
-- paths actually need.
begin;

-- ---------------------------------------------------------------------------
-- 1. updated_at is owned by the database, not by callers.
-- ---------------------------------------------------------------------------
create or replace function private.touch_updated_at()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
revoke all on function private.touch_updated_at() from public, anon, authenticated;

drop trigger if exists touch_updated_at on public.profiles;
create trigger touch_updated_at before update on public.profiles
  for each row execute function private.touch_updated_at();

drop trigger if exists touch_updated_at on public.donor_profiles;
create trigger touch_updated_at before update on public.donor_profiles
  for each row execute function private.touch_updated_at();

drop trigger if exists touch_updated_at on public.blood_requests;
create trigger touch_updated_at before update on public.blood_requests
  for each row execute function private.touch_updated_at();

drop trigger if exists touch_updated_at on public.donor_responses;
create trigger touch_updated_at before update on public.donor_responses
  for each row execute function private.touch_updated_at();

drop trigger if exists touch_updated_at on public.inventory;
create trigger touch_updated_at before update on public.inventory
  for each row execute function private.touch_updated_at();

drop trigger if exists touch_updated_at on public.notification_devices;
create trigger touch_updated_at before update on public.notification_devices
  for each row execute function private.touch_updated_at();

-- ---------------------------------------------------------------------------
-- 2. Append-only audit trail for the safety-critical tables.
--    Callers never write audit_log; the trigger records who changed what.
-- ---------------------------------------------------------------------------
create or replace function private.record_audit()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_row jsonb;
  v_id uuid;
  v_action text;
begin
  v_row := case when tg_op = 'DELETE' then to_jsonb(old) else to_jsonb(new) end;
  begin
    v_id := (v_row ->> 'id')::uuid;
  exception when others then
    v_id := null;
  end;
  v_action := lower(tg_table_name) || '_' || lower(tg_op);
  insert into public.audit_log(actor_id, action, resource_type, resource_id, metadata)
  values (
    auth.uid(),
    v_action,
    tg_table_name,
    v_id,
    jsonb_build_object(
      'op', tg_op,
      'status', v_row ->> 'status',
      'role', v_row ->> 'role'
    )
  );
  return null;
end;
$$;
revoke all on function private.record_audit() from public, anon, authenticated;

drop trigger if exists audit_blood_request on public.blood_requests;
create trigger audit_blood_request
  after insert or update or delete on public.blood_requests
  for each row execute function private.record_audit();

drop trigger if exists audit_donor_response on public.donor_responses;
create trigger audit_donor_response
  after insert or update or delete on public.donor_responses
  for each row execute function private.record_audit();

drop trigger if exists audit_membership on public.staff_memberships;
create trigger audit_membership
  after insert or update or delete on public.staff_memberships
  for each row execute function private.record_audit();

drop trigger if exists audit_inventory on public.inventory;
create trigger audit_inventory
  after update on public.inventory
  for each row execute function private.record_audit();

drop trigger if exists audit_donor_profile on public.donor_profiles;
create trigger audit_donor_profile
  after insert or update or delete on public.donor_profiles
  for each row execute function private.record_audit();

revoke insert, update, delete, truncate on public.audit_log
  from public, anon, authenticated;
grant select on public.audit_log to authenticated;
drop policy if exists audit_log_admin_read on public.audit_log;
create policy audit_log_admin_read on public.audit_log for select to authenticated
  using (private.is_platform_admin((select auth.uid())));

-- ---------------------------------------------------------------------------
-- 3. Fixed-window abuse limits. One row per user, scope and window; the
--    bucket is claimed with a single upsert so concurrent requests cannot
--    race past the cap.
-- ---------------------------------------------------------------------------
create table if not exists private.rate_limit_tokens (
  user_id uuid not null,
  scope text not null check (scope ~ '^[a-z_]{3,40}$'),
  window_start timestamptz not null,
  used integer not null default 0 check (used >= 0),
  primary key (user_id, scope, window_start)
);
revoke all on private.rate_limit_tokens from public, anon, authenticated;

create or replace function private.take_rate_token(
  p_scope text,
  p_limit integer,
  p_window interval
)
returns integer
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user uuid := auth.uid();
  v_span double precision;
  v_window_start timestamptz;
  v_used integer;
begin
  if v_user is null then
    raise exception 'not_authenticated';
  end if;
  if p_limit is null or p_limit < 1 or p_window is null then
    raise exception 'invalid_rate_limit';
  end if;
  v_span := greatest(extract(epoch from p_window), 1);
  v_window_start :=
    to_timestamp(floor(extract(epoch from now()) / v_span) * v_span);
  insert into private.rate_limit_tokens(user_id, scope, window_start, used)
  values (v_user, p_scope, v_window_start, 1)
  on conflict (user_id, scope, window_start)
    do update set used = private.rate_limit_tokens.used + 1
  returning used into v_used;
  if random() < 0.01 then
    delete from private.rate_limit_tokens where window_start < now() - interval '1 day';
  end if;
  if v_used > p_limit then
    raise exception 'rate_limit_exceeded';
  end if;
  return v_used;
end;
$$;
revoke all on function private.take_rate_token(text, integer, interval)
  from public, anon, authenticated;

create or replace function private.rate_limit_requests()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  -- Trusted server-side writes (seeds, service role) carry no end-user token.
  if auth.uid() is null then
    return new;
  end if;
  perform private.take_rate_token('request_create', 6, interval '1 hour');
  return new;
end;
$$;

create or replace function private.rate_limit_complaints()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    return new;
  end if;
  perform private.take_rate_token('complaint_create', 5, interval '1 hour');
  return new;
end;
$$;

drop trigger if exists rate_limit_requests on public.blood_requests;
create trigger rate_limit_requests before insert on public.blood_requests
  for each row execute function private.rate_limit_requests();

drop trigger if exists rate_limit_complaints on public.complaints;
create trigger rate_limit_complaints before insert on public.complaints
  for each row execute function private.rate_limit_complaints();

-- ---------------------------------------------------------------------------
-- 4. Inventory can never be promised twice, even by a direct write.
-- ---------------------------------------------------------------------------
create or replace function private.check_reservation_capacity()
returns trigger
language plpgsql security definer
set search_path = ''
as $$
declare
  v_stock integer;
  v_held integer;
begin
  select units into v_stock from public.inventory
   where id = new.inventory_id
   for update;
  if v_stock is null then
    raise exception 'inventory_not_found';
  end if;
  select coalesce(sum(units), 0) into v_held
    from public.reservations
   where inventory_id = new.inventory_id
     and released_at is null
     and expires_at > now();
  if v_held + new.units > v_stock then
    raise exception 'insufficient_inventory';
  end if;
  return new;
end;
$$;
revoke all on function private.check_reservation_capacity()
  from public, anon, authenticated;

drop trigger if exists check_reservation_capacity on public.reservations;
create trigger check_reservation_capacity before insert on public.reservations
  for each row execute function private.check_reservation_capacity();

-- ---------------------------------------------------------------------------
-- 5. Integrity rules the SRS states in prose. NOT VALID keeps existing rows
--    untouched on a live project while every new write is checked.
-- ---------------------------------------------------------------------------
alter table public.blood_requests
  drop constraint if exists blood_requests_units_range,
  drop constraint if exists blood_requests_deadline_after_create,
  drop constraint if exists blood_requests_verified_pair;
alter table public.blood_requests
  add constraint blood_requests_units_range
    check (units between 1 and 20) not valid,
  add constraint blood_requests_deadline_after_create
    check (needed_by > created_at) not valid,
  add constraint blood_requests_verified_pair
    check ((verified_at is null) = (verified_by is null)) not valid;

alter table public.request_events
  drop constraint if exists request_events_type_format,
  drop constraint if exists request_events_metadata_size;
alter table public.request_events
  add constraint request_events_type_format
    check (event_type ~ '^[a-z0-9_.]{3,64}$') not valid,
  add constraint request_events_metadata_size
    check (pg_column_size(metadata) < 8192) not valid;

alter table public.complaints
  drop constraint if exists complaints_description_length;
alter table public.complaints
  add constraint complaints_description_length
    check (char_length(description) between 10 and 4000) not valid;

alter table public.notification_devices
  drop constraint if exists notification_devices_token_length;
alter table public.notification_devices
  add constraint notification_devices_token_length
    check (char_length(device_token) between 16 and 4096) not valid;

-- ---------------------------------------------------------------------------
-- 6. Indexes for the read paths the screens actually call.
-- ---------------------------------------------------------------------------
create index if not exists request_events_timeline_idx
  on public.request_events(request_id, created_at);
create index if not exists responses_request_status_idx
  on public.donor_responses(request_id, status);
create index if not exists requests_hospital_status_idx
  on public.blood_requests(hospital_id, status, needed_by);
create index if not exists requests_group_status_idx
  on public.blood_requests(blood_group, status)
  where status in ('active', 'reserved', 'partially_fulfilled');
create index if not exists donors_available_group_idx
  on public.donor_profiles(blood_group)
  where is_available;
create index if not exists inventory_low_stock_idx
  on public.inventory(blood_bank_id, blood_group)
  where state in ('low', 'out');
create index if not exists reservations_inventory_idx
  on public.reservations(inventory_id, expires_at)
  where released_at is null;
create index if not exists donations_donor_recent_idx
  on public.donations(donor_id, recorded_at desc);
create index if not exists device_tokens_enabled_idx
  on public.notification_devices(user_id)
  where push_enabled;
create index if not exists complaints_queue_idx
  on public.complaints(status, created_at);
create index if not exists audit_log_resource_idx
  on public.audit_log(resource_type, resource_id, created_at desc);
create index if not exists audit_log_actor_idx
  on public.audit_log(actor_id, created_at desc);
create index if not exists idempotency_keys_created_idx
  on public.idempotency_keys(created_at);

-- Unpublished outbox rows are drained in creation order.
create index if not exists outbox_unpublished_idx
  on public.outbox_events(created_at) where published_at is null;

-- ---------------------------------------------------------------------------
-- 7. Least privilege on executable surface.
-- ---------------------------------------------------------------------------
revoke all on all functions in schema public from public, anon;
revoke all on all functions in schema private from public, anon;
revoke all on all sequences in schema public from anon;
alter default privileges in schema public revoke execute on functions from public;
alter default privileges in schema private revoke execute on functions from public;

-- Re-assert the narrow grants so a future revoke cannot silently break them.
grant execute on function public.public_summary() to anon, authenticated;
grant execute on function public.enable_donor_account() to authenticated;
grant execute on function public.create_blood_request(text, jsonb) to authenticated;
grant execute on function public.verify_blood_request(uuid, boolean) to authenticated;
grant execute on function public.accept_donor_request(uuid) to authenticated;
grant execute on function public.get_accepted_donor_contact(uuid, uuid) to authenticated;
grant execute on function public.reserve_inventory(text, uuid, uuid, integer) to authenticated;
grant execute on function public.set_workflow_setting(text, jsonb) to authenticated;
grant execute on function public.get_checkin_qr_expiry() to authenticated;
grant execute on function public.issue_checkin_token(uuid, uuid, text, timestamptz) to authenticated;
grant execute on function public.consume_checkin_token(text, uuid) to authenticated;
grant execute on function private.is_platform_admin(uuid) to authenticated, supabase_auth_admin;
grant execute on function private.is_bank_staff(uuid, uuid) to authenticated, supabase_auth_admin;
grant execute on function private.can_view_request(uuid, uuid) to authenticated;
grant execute on function private.can_access_request_document(uuid, uuid) to authenticated;

commit;

-- Re-applied: hardening pass is validated by tests/database/hardening.test.sql.
