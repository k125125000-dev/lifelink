-- SR-002/003/015: hardening guarantees (audit, abuse limits, integrity, speed).
begin;
select plan(14);

insert into auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
values
  ('77777777-7777-4777-8777-777777777777', 'authenticated', 'authenticated',
   'hardening.user@example.test', '{}'::jsonb, '{}'::jsonb);

insert into public.blood_banks (id, name, is_active, is_synthetic)
values ('12121212-1212-4212-8212-121212121212', 'Hardening bank', true, true);
insert into public.hospitals (id, blood_bank_id, name, is_active, is_synthetic)
values ('13131313-1313-4313-8313-131313131313',
        '12121212-1212-4212-8212-121212121212',
        'Hardening hospital', true, true);

select set_config('request.jwt.claim.role', 'authenticated', true);
select set_config('request.jwt.claim.sub',
                  '77777777-7777-4777-8777-777777777777', true);

insert into public.donor_profiles(user_id, blood_group, is_available, updated_at)
values ('77777777-7777-4777-8777-777777777777', 'O-', true,
        now() - interval '2 days');

-- 1-2: the database owns updated_at.
select ok(
  (select updated_at < now() - interval '1 day'
     from public.donor_profiles
    where user_id = '77777777-7777-4777-8777-777777777777'),
  'fixture starts with a stale updated_at'
);
update public.donor_profiles set is_available = false
 where user_id = '77777777-7777-4777-8777-777777777777';
select ok(
  (select updated_at > now() - interval '1 minute'
     from public.donor_profiles
    where user_id = '77777777-7777-4777-8777-777777777777'),
  'updated_at is stamped by the trigger, not the client'
);

-- 3: the change left an audit row.
select is(
  (select count(*) from public.audit_log
    where resource_type = 'donor_profiles'
      and actor_id = '77777777-7777-4777-8777-777777777777'),
  2::bigint,
  'insert and update are both recorded in the audit trail'
);

-- 4: clients cannot rewrite history.
set local role authenticated;
select throws_ok(
  $$delete from public.audit_log$$,
  '42501',
  null,
  'the audit trail is append-only for clients'
);
reset role;

-- 5-7: fixed-window rate limiter.
select is(
  private.take_rate_token('test_burst', 2, interval '1 hour'),
  1,
  'first call opens the window'
);
select is(
  private.take_rate_token('test_burst', 2, interval '1 hour'),
  2,
  'second call is still inside the cap'
);
select throws_ok(
  $$select private.take_rate_token('test_burst', 2, interval '1 hour')$$,
  'P0001',
  'rate_limit_exceeded',
  'the third call is rejected'
);

-- 8-10: stated-in-prose integrity rules are enforced.
select throws_ok(
  $$insert into public.blood_requests(
      requester_id, hospital_id, blood_group, component, units, urgency,
      needed_by
    ) values (
      '77777777-7777-4777-8777-777777777777',
      '13131313-1313-4313-8313-131313131313',
      'O-', 'whole_blood', 40, 'urgent', now() + interval '1 day'
    )$$,
  '23514',
  null,
  'a request above the clinical unit range is rejected'
);
select throws_ok(
  $$insert into public.complaints(reporter_id, category, description)
    values ('77777777-7777-4777-8777-777777777777', 'abuse', 'too short')$$,
  '23514',
  null,
  'a complaint without a real description is rejected'
);

insert into public.blood_requests(
  id, requester_id, hospital_id, blood_group, component, units, urgency,
  needed_by
) values (
  '14141414-1414-4414-8414-141414141414',
  '77777777-7777-4777-8777-777777777777',
  '13131313-1313-4313-8313-131313131313',
  'O-', 'whole_blood', 2, 'urgent', now() + interval '1 day'
);
insert into public.inventory(
  id, blood_bank_id, blood_group, component, units, state
) values (
  '15151515-1515-4515-8515-151515151515',
  '12121212-1212-4212-8212-121212121212',
  'O-', 'whole_blood', 3, 'ok'
);
insert into public.reservations(request_id, inventory_id, units, expires_at)
values ('14141414-1414-4414-8414-141414141414',
        '15151515-1515-4515-8515-151515151515', 2,
        now() + interval '1 hour');
select throws_ok(
  $$insert into public.reservations(request_id, inventory_id, units, expires_at)
    values ('14141414-1414-4414-8414-141414141414',
            '15151515-1515-4515-8515-151515151515', 2,
            now() + interval '1 hour')$$,
  'P0001',
  'insufficient_inventory',
  'the database itself refuses to promise stock twice'
);

-- 11-12: the app's hot read paths have an index.
select ok(
  exists (
    select 1 from pg_indexes
     where schemaname = 'public' and indexname = 'request_events_timeline_idx'
  ),
  'request timelines are indexed by request and time'
);
select ok(
  exists (
    select 1 from pg_indexes
     where schemaname = 'public' and indexname = 'donors_available_group_idx'
  ),
  'available donor matching is indexed by blood group'
);

-- 13-14: executable surface stays narrow.
select ok(
  not has_function_privilege(
    'anon', 'public.create_blood_request(text, jsonb)', 'execute'
  ),
  'anonymous visitors cannot call write RPCs'
);
select ok(
  has_function_privilege(
    'authenticated', 'public.create_blood_request(text, jsonb)', 'execute'
  ),
  'signed-in users keep the RPCs they need'
);

select * from finish();
rollback;
-- run 2
