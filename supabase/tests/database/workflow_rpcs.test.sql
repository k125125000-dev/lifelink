begin;
select plan(4);

insert into auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
values
  ('55555555-5555-4555-8555-555555555555', 'authenticated', 'authenticated',
   'workflow.staff@example.test', '{}'::jsonb, '{}'::jsonb),
  ('66666666-6666-4666-8666-666666666666', 'authenticated', 'authenticated',
   'workflow.unauthorized@example.test', '{}'::jsonb, '{}'::jsonb);
insert into public.blood_banks (id, name, is_active, is_synthetic)
values ('dddddddd-dddd-4ddd-8ddd-dddddddddddd', 'Workflow test bank', true, true);
insert into public.hospitals (id, blood_bank_id, name, is_active, is_synthetic)
values ('eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',
        'dddddddd-dddd-4ddd-8ddd-dddddddddddd', 'Workflow test hospital', true, true);
insert into public.staff_memberships (user_id, blood_bank_id, role)
values ('55555555-5555-4555-8555-555555555555',
        'dddddddd-dddd-4ddd-8ddd-dddddddddddd', 'bank_staff');
insert into public.blood_requests (
  id, requester_id, hospital_id, blood_group, component, units, urgency, needed_by
) values (
  'ffffffff-ffff-4fff-8fff-ffffffffffff',
  '66666666-6666-4666-8666-666666666666',
  'eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee',
  'O-', 'whole_blood', 3, 'urgent', '2030-01-01T12:00:00Z'
);
insert into public.inventory (
  id, blood_bank_id, blood_group, component, units, state
) values (
  'abababab-abab-4bab-8bab-abababababab',
  'dddddddd-dddd-4ddd-8ddd-dddddddddddd', 'O-', 'whole_blood', 2, 'ok'
);
insert into private.workflow_settings(setting_key, setting_value)
values ('reservation_ttl_seconds', '3600'::jsonb);

set local role authenticated;
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claim.sub', '66666666-6666-4666-8666-666666666666', true);
select throws_ok(
  $$select public.verify_blood_request('ffffffff-ffff-4fff-8fff-ffffffffffff', true)$$,
  'P0001', 'not_authorized', 'a non-staff requester cannot verify a request'
);

select set_config('request.jwt.claim.sub', '55555555-5555-4555-8555-555555555555', true);
select is(
  public.verify_blood_request('ffffffff-ffff-4fff-8fff-ffffffffffff', true),
  'active'::public.request_status,
  'authorized bank staff verifies the request atomically'
);
select is(
  public.reserve_inventory(
    'reserve-test-0001',
    'ffffffff-ffff-4fff-8fff-ffffffffffff',
    'abababab-abab-4bab-8bab-abababababab', 2
  ),
  public.reserve_inventory(
    'reserve-test-0001',
    'ffffffff-ffff-4fff-8fff-ffffffffffff',
    'abababab-abab-4bab-8bab-abababababab', 2
  ),
  'retrying the same reservation returns the same reservation ID'
);
select throws_ok(
  $$select public.reserve_inventory(
      'reserve-test-0002',
      'ffffffff-ffff-4fff-8fff-ffffffffffff',
      'abababab-abab-4bab-8bab-abababababab', 1
    )$$,
  'P0001', 'insufficient_inventory', 'concurrent holds cannot oversell available stock'
);

reset role;
select * from finish();
rollback;
