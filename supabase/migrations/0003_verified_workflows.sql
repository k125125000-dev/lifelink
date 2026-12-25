-- FR-REQ-005/006, FR-DON-007/008, FR-INV-003, SR-001/002/007/015:
-- verified transitions, capped acceptance, contact reveal, and atomic holds.
begin;

create table private.workflow_settings (
  setting_key text primary key check (
    setting_key in ('acceptance_cap', 'reservation_ttl_seconds')
  ),
  setting_value jsonb not null,
  updated_by uuid references auth.users(id) on delete set null,
  updated_at timestamptz not null default now()
);
alter table private.workflow_settings enable row level security;
revoke all on private.workflow_settings from public, anon, authenticated, supabase_auth_admin;

create index reservations_live_by_inventory_idx
  on public.reservations(inventory_id, expires_at)
  where released_at is null;
create index reservations_live_by_request_idx
  on public.reservations(request_id, expires_at)
  where released_at is null;

create or replace function public.set_workflow_setting(
  p_setting_key text,
  p_setting_value jsonb
)
returns void
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_value_text text;
begin
  if v_user_id is null or not private.is_platform_admin(v_user_id) then
    raise exception 'not_authorized';
  end if;
  if p_setting_key is null
     or p_setting_key not in ('acceptance_cap', 'reservation_ttl_seconds')
     or p_setting_value is null
     or jsonb_typeof(p_setting_value) is distinct from 'number' then
    raise exception 'invalid_workflow_setting';
  end if;
  v_value_text := p_setting_value #>> '{}';
  if v_value_text is null or v_value_text !~ '^[1-9][0-9]*$' then
    raise exception 'invalid_workflow_setting';
  end if;

  insert into private.workflow_settings(setting_key, setting_value, updated_by)
    values (p_setting_key, p_setting_value, v_user_id)
  on conflict (setting_key) do update
    set setting_value = excluded.setting_value,
        updated_by = excluded.updated_by,
        updated_at = now();
end;
$$;

create or replace function public.verify_blood_request(p_request_id uuid, p_approve boolean)
returns public.request_status
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_bank_id uuid;
  v_status public.request_status;
  v_next_status public.request_status;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;

  select h.blood_bank_id, r.status
    into v_bank_id, v_status
    from public.blood_requests r
    join public.hospitals h on h.id = r.hospital_id
    where r.id = p_request_id
    for update of r;
  if not found then raise exception 'request_not_found'; end if;
  if not private.is_bank_staff(v_bank_id, v_user_id) then
    raise exception 'not_authorized';
  end if;
  if v_status <> 'pending_verification' then
    raise exception 'invalid_request_state';
  end if;

  if p_approve then
    v_next_status := 'active';
    update public.blood_requests
      set status = v_next_status, verified_by = v_user_id,
          verified_at = now(), updated_at = now()
      where id = p_request_id;
  else
    v_next_status := 'rejected';
    update public.blood_requests
      set status = v_next_status, verified_by = v_user_id,
          verified_at = now(), updated_at = now()
      where id = p_request_id;
  end if;

  insert into public.request_events(request_id, actor_id, event_type, metadata)
    values (p_request_id, v_user_id, 'request_verification',
            jsonb_build_object('status', v_next_status));
  insert into public.outbox_events(event_type, aggregate_id, payload)
    values (
      case when p_approve then 'RequestVerified' else 'RequestRejected' end,
      p_request_id,
      jsonb_build_object('request_id', p_request_id, 'status', v_next_status)
    );
  return v_next_status;
end;
$$;

create or replace function public.accept_donor_request(p_response_id uuid)
returns public.response_status
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_request_id uuid;
  v_request_status public.request_status;
  v_verified_at timestamptz;
  v_fast_lane boolean;
  v_response_status public.response_status;
  v_cap integer;
  v_accepted integer;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  select dr.request_id into v_request_id
    from public.donor_responses dr
    where dr.id = p_response_id and dr.donor_id = v_user_id;
  if not found then raise exception 'response_not_found'; end if;

  -- This request-row lock serializes all acceptance attempts for its cap.
  select r.status, r.verified_at, r.is_fast_lane
    into v_request_status, v_verified_at, v_fast_lane
    from public.blood_requests r
    where r.id = v_request_id
    for update;
  if not found then raise exception 'request_not_found'; end if;
  if v_request_status <> 'active'
     or (v_verified_at is null and not v_fast_lane) then
    raise exception 'request_not_accepting_responses';
  end if;

  select dr.status into v_response_status
    from public.donor_responses dr
    where dr.id = p_response_id and dr.request_id = v_request_id
      and dr.donor_id = v_user_id
    for update;
  if not found then raise exception 'response_not_found'; end if;
  if v_response_status in ('accepted', 'on_the_way', 'arrived', 'donated') then
    return v_response_status;
  end if;
  if v_response_status not in ('alerted', 'viewed') then
    raise exception 'invalid_response_state';
  end if;

  select (ws.setting_value #>> '{}')::integer into v_cap
    from private.workflow_settings ws
    where ws.setting_key = 'acceptance_cap';
  if v_cap is null or v_cap < 1 then
    raise exception 'workflow_configuration_missing';
  end if;
  select count(*)::integer into v_accepted
    from public.donor_responses dr
    where dr.request_id = v_request_id
      and dr.status in ('accepted', 'on_the_way', 'arrived', 'donated');
  if v_accepted >= v_cap then raise exception 'acceptance_cap_reached'; end if;

  update public.donor_responses
    set status = 'accepted', responded_at = coalesce(responded_at, now()), updated_at = now()
    where id = p_response_id;
  insert into public.request_events(request_id, actor_id, event_type, metadata)
    values (v_request_id, v_user_id, 'donor_accepted',
            jsonb_build_object('response_id', p_response_id));
  insert into public.outbox_events(event_type, aggregate_id, payload)
    values ('DonorAccepted', v_request_id,
            jsonb_build_object('request_id', v_request_id, 'response_id', p_response_id));
  return 'accepted';
end;
$$;

create or replace function public.get_accepted_donor_contact(
  p_request_id uuid,
  p_response_id uuid
)
returns jsonb
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_donor_id uuid;
  v_phone text;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  if not exists (
    select 1 from public.blood_requests r
    where r.id = p_request_id and r.requester_id = v_user_id
      and r.status in ('active', 'reserved', 'partially_fulfilled')
  ) then raise exception 'request_not_found'; end if;

  select dr.donor_id into v_donor_id
    from public.donor_responses dr
    where dr.id = p_response_id and dr.request_id = p_request_id
      and dr.status in ('accepted', 'on_the_way', 'arrived', 'donated');
  if not found then raise exception 'accepted_response_not_found'; end if;
  select u.phone into v_phone from auth.users u where u.id = v_donor_id;
  return jsonb_build_object('donor_id', v_donor_id, 'phone', v_phone);
end;
$$;

create or replace function public.reserve_inventory(
  p_idempotency_key text,
  p_request_id uuid,
  p_inventory_id uuid,
  p_units integer
)
returns uuid
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_payload_hash text;
  v_existing public.idempotency_keys%rowtype;
  v_reservation_id uuid := gen_random_uuid();
  v_request public.blood_requests%rowtype;
  v_request_bank_id uuid;
  v_inventory public.inventory%rowtype;
  v_request_reserved integer;
  v_inventory_reserved integer;
  v_ttl_seconds integer;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  if p_idempotency_key is null or length(p_idempotency_key) not between 8 and 128
     or p_units is null or p_units <= 0 then
    raise exception 'invalid_reservation_input';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text || ':reserve_inventory:' || p_idempotency_key, 0)
  );
  v_payload_hash := pg_catalog.md5(
    p_request_id::text || ':' || p_inventory_id::text || ':' || p_units::text
  );
  select * into v_existing from public.idempotency_keys
    where user_id = v_user_id and scope = 'reserve_inventory'
      and idempotency_key = p_idempotency_key;
  if found then
    if v_existing.payload_hash <> v_payload_hash then
      raise exception 'idempotency_key_reused';
    end if;
    return v_existing.result_id;
  end if;

  -- Lock request first (per-request capacity) and then stock (per-inventory stock).
  select * into v_request from public.blood_requests r
    where r.id = p_request_id for update;
  if not found then raise exception 'request_not_found'; end if;
  select h.blood_bank_id into v_request_bank_id
    from public.hospitals h where h.id = v_request.hospital_id;
  if not private.is_bank_staff(v_request_bank_id, v_user_id) then
    raise exception 'not_authorized';
  end if;
  if v_request.status not in ('active', 'reserved') or v_request.verified_at is null then
    raise exception 'request_not_reservable';
  end if;

  select * into v_inventory from public.inventory i
    where i.id = p_inventory_id for update;
  if not found then raise exception 'inventory_not_found'; end if;
  if v_inventory.blood_bank_id is distinct from v_request_bank_id then
    raise exception 'inventory_bank_mismatch';
  end if;
  if not private.is_bank_staff(v_inventory.blood_bank_id, v_user_id) then
    raise exception 'not_authorized';
  end if;
  if v_inventory.blood_group <> v_request.blood_group
     or v_inventory.component <> v_request.component then
    raise exception 'inventory_type_mismatch';
  end if;
  if v_inventory.state = 'unverified'
     or (v_inventory.expires_at is not null and v_inventory.expires_at <= now()) then
    raise exception 'inventory_unavailable';
  end if;

  select (ws.setting_value #>> '{}')::integer into v_ttl_seconds
    from private.workflow_settings ws
    where ws.setting_key = 'reservation_ttl_seconds';
  if v_ttl_seconds is null or v_ttl_seconds < 1 then
    raise exception 'workflow_configuration_missing';
  end if;

  select coalesce(sum(rs.units), 0)::integer into v_request_reserved
    from public.reservations rs
    where rs.request_id = p_request_id and rs.released_at is null and rs.expires_at > now();
  select coalesce(sum(rs.units), 0)::integer into v_inventory_reserved
    from public.reservations rs
    where rs.inventory_id = p_inventory_id and rs.released_at is null and rs.expires_at > now();
  if v_request.units - v_request_reserved < p_units then
    raise exception 'request_capacity_exceeded';
  end if;
  if v_inventory.units - v_inventory_reserved < p_units then
    raise exception 'insufficient_inventory';
  end if;

  insert into public.reservations(
    id, request_id, inventory_id, units, expires_at
  ) values (
    v_reservation_id, p_request_id, p_inventory_id, p_units,
    now() + pg_catalog.make_interval(secs => v_ttl_seconds)
  );
  insert into public.idempotency_keys(
    user_id, scope, idempotency_key, payload_hash, result_id
  ) values (
    v_user_id, 'reserve_inventory', p_idempotency_key, v_payload_hash, v_reservation_id
  );
  if v_request_reserved + p_units >= v_request.units then
    update public.blood_requests set status = 'reserved', updated_at = now()
      where id = p_request_id;
  end if;
  insert into public.request_events(request_id, actor_id, event_type, metadata)
    values (p_request_id, v_user_id, 'inventory_reserved',
            jsonb_build_object('reservation_id', v_reservation_id, 'units', p_units));
  insert into public.outbox_events(event_type, aggregate_id, payload)
    values ('InventoryReserved', p_request_id,
            jsonb_build_object('request_id', p_request_id, 'reservation_id', v_reservation_id));
  return v_reservation_id;
end;
$$;

revoke all on function public.set_workflow_setting(text, jsonb) from public, anon;
grant execute on function public.set_workflow_setting(text, jsonb) to authenticated;
revoke all on function public.verify_blood_request(uuid, boolean) from public, anon;
grant execute on function public.verify_blood_request(uuid, boolean) to authenticated;
revoke all on function public.accept_donor_request(uuid) from public, anon;
grant execute on function public.accept_donor_request(uuid) to authenticated;
revoke all on function public.get_accepted_donor_contact(uuid, uuid) from public, anon;
grant execute on function public.get_accepted_donor_contact(uuid, uuid) to authenticated;
revoke all on function public.reserve_inventory(text, uuid, uuid, integer) from public, anon;
grant execute on function public.reserve_inventory(text, uuid, uuid, integer) to authenticated;

commit;
