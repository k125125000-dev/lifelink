begin;
select plan(5);

insert into auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
values
  ('77777777-7777-4777-8777-777777777777', 'authenticated', 'authenticated',
   'checkin.donor@example.test', '{}'::jsonb, '{}'::jsonb),
  ('88888888-8888-4888-8888-888888888888', 'authenticated', 'authenticated',
   'checkin.staff@example.test', '{}'::jsonb, '{}'::jsonb),
  ('99999999-9999-4999-8999-999999999999', 'authenticated', 'authenticated',
   'checkin.outsider@example.test', '{}'::jsonb, '{}'::jsonb);
insert into public.blood_banks (id, name, is_active, is_synthetic)
values ('12121212-1212-4212-8212-121212121212', 'QR test bank', true, true);
insert into public.hospitals (id, blood_bank_id, name, is_active, is_synthetic)
values ('13131313-1313-4313-8313-131313131313',
        '12121212-1212-4212-8212-121212121212', 'QR test hospital', true, true);
insert into public.staff_memberships (user_id, blood_bank_id, role)
values ('88888888-8888-4888-8888-888888888888',
        '12121212-1212-4212-8212-121212121212', 'bank_staff');
insert into public.blood_requests (
  id, requester_id, hospital_id, blood_group, component, units, urgency,
  needed_by, status, verified_at, verified_by
) values (
  '14141414-1414-4414-8414-141414141414',
  '77777777-7777-4777-8777-777777777777',
  '13131313-1313-4313-8313-131313131313',
  'O-', 'whole_blood', 1, 'urgent', now() + interval '1 day',
  'active', now(), '88888888-8888-4888-8888-888888888888'
);
insert into public.donor_responses (id, request_id, donor_id, status)
values ('15151515-1515-4515-8515-151515151515',
        '14141414-1414-4414-8414-141414141414',
        '77777777-7777-4777-8777-777777777777', 'accepted');
insert into private.workflow_settings(setting_key, setting_value)
values ('qr_ttl_seconds', '300'::jsonb);

select ok(
  not has_table_privilege('authenticated', 'public.checkin_tokens', 'select'),
  'authenticated clients cannot read stored QR token hashes'
);
set local role authenticated;
select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claim.sub', '77777777-7777-4777-8777-777777777777', true);
select lives_ok(
  $$select public.issue_checkin_token(
      '15151515-1515-4515-8515-151515151515',
      '16161616-1616-4616-8616-161616161616',
      repeat('a', 64), now() + interval '60 seconds'
    )$$,
  'donor can issue an expiring token for their accepted response'
);

select set_config('request.jwt.claim.sub', '99999999-9999-4999-8999-999999999999', true);
select throws_ok(
  $$select public.consume_checkin_token(
      repeat('a', 64), '12121212-1212-4212-8212-121212121212'
    )$$,
  'P0001', 'not_authorized', 'non-staff cannot check in a donor'
);

select set_config('request.jwt.claim.sub', '88888888-8888-4888-8888-888888888888', true);
select is(
  public.consume_checkin_token(repeat('a', 64), '12121212-1212-4212-8212-121212121212') ->> 'status',
  'arrived', 'bank staff consumes a valid token and marks donor arrived'
);
select throws_ok(
  $$select public.consume_checkin_token(
      repeat('a', 64), '12121212-1212-4212-8212-121212121212'
    )$$,
  'P0001', 'invalid_qr', 'a consumed QR cannot be replayed'
);

reset role;
select * from finish();
rollback;
