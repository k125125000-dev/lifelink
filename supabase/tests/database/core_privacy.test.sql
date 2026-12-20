begin;
select plan(4);

insert into auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
values
  ('33333333-3333-4333-8333-333333333333', 'authenticated', 'authenticated',
   'requester.synthetic@example.test', '{}'::jsonb, '{}'::jsonb),
  ('44444444-4444-4444-8444-444444444444', 'authenticated', 'authenticated',
   'donor.synthetic@example.test', '{}'::jsonb, '{}'::jsonb);

insert into public.blood_banks (id, name, is_active, is_synthetic)
values ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Test bank', true, true);
insert into public.hospitals (id, blood_bank_id, name, is_active, is_synthetic)
values ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
        'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa', 'Test hospital', true, true);
insert into public.blood_requests (
  id, requester_id, hospital_id, blood_group, component, units, urgency, needed_by
) values (
  'cccccccc-cccc-4ccc-8ccc-cccccccccccc',
  '33333333-3333-4333-8333-333333333333',
  'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
  'O-', 'whole_blood', 1, 'urgent', now() + interval '1 day'
);

set local role authenticated;
select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', true);
select set_config('request.jwt.claim.role', 'authenticated', true);
select is(
  (select count(*) from public.blood_requests
   where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'),
  1::bigint,
  'requester can read their own request'
);

select set_config('request.jwt.claim.sub', '44444444-4444-4444-8444-444444444444', true);
select is(
  (select count(*) from public.blood_requests
   where id = 'cccccccc-cccc-4ccc-8ccc-cccccccccccc'),
  0::bigint,
  'unmatched donor cannot read another user request'
);

select set_config('request.jwt.claim.sub', '33333333-3333-4333-8333-333333333333', true);
select is(
  public.create_blood_request(
    'idem-key-0001',
    jsonb_build_object(
      'hospital_id', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
      'blood_group', 'O-', 'component', 'whole_blood', 'units', 2,
      'urgency', 'urgent', 'needed_by', '2030-01-01T12:00:00Z'
    )
  ),
  public.create_blood_request(
    'idem-key-0001',
    jsonb_build_object(
      'hospital_id', 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb',
      'blood_group', 'O-', 'component', 'whole_blood', 'units', 2,
      'urgency', 'urgent', 'needed_by', '2030-01-01T12:00:00Z'
    )
  ),
  'retry with the same idempotency key and payload returns the same request'
);

select throws_ok(
  $$insert into public.blood_requests
    (requester_id, hospital_id, blood_group, component, units, urgency, needed_by)
    values ('33333333-3333-4333-8333-333333333333',
      'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb', 'O-', 'whole_blood', 1,
      'urgent', now() + interval '1 day')$$,
  '42501', null,
  'clients cannot bypass the idempotent request RPC'
);

reset role;
select * from finish();
rollback;
