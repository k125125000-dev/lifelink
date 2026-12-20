-- FR-DON-011/012, FR-STA-008, SR-001/002/015: signed, expiring, single-use QR.
begin;

alter table private.workflow_settings
  drop constraint if exists workflow_settings_setting_key_check;
alter table private.workflow_settings
  add constraint workflow_settings_setting_key_check
  check (setting_key in (
    'acceptance_cap', 'reservation_ttl_seconds', 'qr_ttl_seconds'
  ));

create table public.checkin_tokens (
  id uuid primary key,
  response_id uuid not null references public.donor_responses(id) on delete cascade,
  token_hash text not null unique check (token_hash ~ '^[0-9a-f]{64}$'),
  expires_at timestamptz not null,
  consumed_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz not null default now()
);
create index checkin_tokens_response_idx
  on public.checkin_tokens(response_id, expires_at desc);
alter table public.checkin_tokens enable row level security;
revoke all on public.checkin_tokens from public, anon, authenticated;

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
     or p_setting_key not in (
       'acceptance_cap', 'reservation_ttl_seconds', 'qr_ttl_seconds'
     )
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
revoke all on function public.set_workflow_setting(text, jsonb) from public, anon;
grant execute on function public.set_workflow_setting(text, jsonb) to authenticated;

create or replace function public.get_checkin_qr_expiry()
returns timestamptz
language plpgsql stable security definer
set search_path = ''
as $$
declare
  v_ttl integer;
begin
  if auth.uid() is null then raise exception 'authentication_required'; end if;
  select (ws.setting_value #>> '{}')::integer into v_ttl
    from private.workflow_settings ws
    where ws.setting_key = 'qr_ttl_seconds';
  if v_ttl is null or v_ttl < 1 then
    raise exception 'workflow_configuration_missing';
  end if;
  return now() + pg_catalog.make_interval(secs => v_ttl);
end;
$$;

create or replace function public.issue_checkin_token(
  p_response_id uuid,
  p_token_id uuid,
  p_token_hash text,
  p_expires_at timestamptz
)
returns timestamptz
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_response public.donor_responses%rowtype;
  v_request public.blood_requests%rowtype;
  v_request_id uuid;
  v_ttl integer;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  if p_token_id is null or p_token_hash is null
     or p_token_hash !~ '^[0-9a-f]{64}$' then
    raise exception 'invalid_qr_token';
  end if;

  -- Consistent lock order: request, response, then tokens.
  select dr.request_id into v_request_id from public.donor_responses dr
    where dr.id = p_response_id and dr.donor_id = v_user_id;
  if not found then raise exception 'response_not_found'; end if;
  select * into v_request from public.blood_requests r
    where r.id = v_request_id for update;
  if not found then raise exception 'response_not_found'; end if;
  select * into v_response from public.donor_responses dr
    where dr.id = p_response_id and dr.donor_id = v_user_id
    for update;
  if not found then raise exception 'response_not_found'; end if;
  if v_response.status not in ('accepted', 'on_the_way') then
    raise exception 'response_not_ready_for_checkin';
  end if;
  if v_request.status not in ('active', 'reserved', 'partially_fulfilled')
     or (v_request.verified_at is null and not v_request.is_fast_lane) then
    raise exception 'request_not_ready_for_checkin';
  end if;

  select (ws.setting_value #>> '{}')::integer into v_ttl
    from private.workflow_settings ws where ws.setting_key = 'qr_ttl_seconds';
  if v_ttl is null or v_ttl < 1
     or p_expires_at is null
     or p_expires_at <= now()
     or p_expires_at > now() + pg_catalog.make_interval(secs => v_ttl) then
    raise exception 'invalid_qr_expiry';
  end if;

  update public.checkin_tokens set revoked_at = now()
    where response_id = p_response_id and consumed_at is null and revoked_at is null;
  insert into public.checkin_tokens(id, response_id, token_hash, expires_at)
    values (p_token_id, p_response_id, p_token_hash, p_expires_at);
  return p_expires_at;
end;
$$;

create or replace function public.consume_checkin_token(
  p_token_hash text,
  p_blood_bank_id uuid
)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_token public.checkin_tokens%rowtype;
  v_response public.donor_responses%rowtype;
  v_request public.blood_requests%rowtype;
  v_bank_id uuid;
  v_response_id uuid;
  v_request_id uuid;
begin
  if v_user_id is null then raise exception 'authentication_required'; end if;
  if p_token_hash is null or p_token_hash !~ '^[0-9a-f]{64}$' then
    raise exception 'invalid_qr';
  end if;
  -- Lock request, response, then token, matching acceptance and QR issuance.
  -- This avoids row-lock cycles when a donor refreshes while staff scans.
  select t.response_id into v_response_id from public.checkin_tokens t
    where t.token_hash = p_token_hash;
  if not found then raise exception 'invalid_qr'; end if;
  select dr.request_id into v_request_id from public.donor_responses dr
    where dr.id = v_response_id;
  if not found then raise exception 'invalid_qr'; end if;
  select * into v_request from public.blood_requests r
    where r.id = v_request_id for update;
  if not found then raise exception 'invalid_qr'; end if;
  select * into v_response from public.donor_responses dr
    where dr.id = v_response_id for update;
  if not found then raise exception 'invalid_qr'; end if;
  select * into v_token from public.checkin_tokens t
    where t.token_hash = p_token_hash for update;
  if not found or v_token.response_id <> v_response.id
     or v_token.consumed_at is not null or v_token.revoked_at is not null
     or v_token.expires_at <= now() then
    raise exception 'invalid_qr';
  end if;

  select h.blood_bank_id into v_bank_id
    from public.hospitals h where h.id = v_request.hospital_id;
  if v_bank_id is null or p_blood_bank_id is distinct from v_bank_id
     or not private.is_bank_staff(v_bank_id, v_user_id) then
    raise exception 'not_authorized';
  end if;
  if v_request.status not in ('active', 'reserved', 'partially_fulfilled')
     or (v_request.verified_at is null and not v_request.is_fast_lane)
     or v_response.status not in ('accepted', 'on_the_way') then
    raise exception 'invalid_qr';
  end if;

  update public.checkin_tokens set consumed_at = now() where id = v_token.id;
  update public.donor_responses
    set status = 'arrived', arrived_at = now(), updated_at = now()
    where id = v_response.id;
  insert into public.request_events(request_id, actor_id, event_type, metadata)
    values (v_request.id, v_user_id, 'donor_arrived',
            jsonb_build_object('response_id', v_response.id));
  insert into public.outbox_events(event_type, aggregate_id, payload)
    values ('DonorArrived', v_request.id,
            jsonb_build_object('request_id', v_request.id, 'response_id', v_response.id));
  return jsonb_build_object(
    'response_id', v_response.id,
    'status', 'arrived'
  );
end;
$$;

revoke all on function public.get_checkin_qr_expiry() from public, anon;
grant execute on function public.get_checkin_qr_expiry() to authenticated;
revoke all on function public.issue_checkin_token(uuid, uuid, text, timestamptz) from public, anon;
grant execute on function public.issue_checkin_token(uuid, uuid, text, timestamptz) to authenticated;
revoke all on function public.consume_checkin_token(text, uuid) from public, anon;
grant execute on function public.consume_checkin_token(text, uuid) to authenticated;

commit;
