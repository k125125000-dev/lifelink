begin;
select plan(6);

insert into public.profiles (id, display_name) values
  ('11111111-1111-4111-8111-111111111111', 'Synthetic owner A'),
  ('22222222-2222-4222-8222-222222222222', 'Synthetic owner B');

set local role authenticated;
select set_config('request.jwt.claim.sub', '11111111-1111-4111-8111-111111111111', true);
select set_config('request.jwt.claim.role', 'authenticated', true);

select is((select count(*) from public.profiles), 1::bigint, 'authenticated user sees exactly one owned profile');
select is((select display_name from public.profiles where id = '11111111-1111-4111-8111-111111111111'), 'Synthetic owner A', 'owner can read own profile');
select is((select count(*) from public.profiles where id = '22222222-2222-4222-8222-222222222222'), 0::bigint, 'other profile is invisible');
select lives_ok($$update public.profiles set display_name = 'Updated owner A' where id = '11111111-1111-4111-8111-111111111111'$$, 'owner can update own profile');
select is((select display_name from public.profiles where id = '11111111-1111-4111-8111-111111111111'), 'Updated owner A', 'own update is persisted');
select throws_ok($$insert into public.profiles (id, display_name) values ('22222222-2222-4222-8222-222222222222', 'Attempted cross-owner insert')$$, '42501', null, 'cannot insert a profile for another user');

reset role;
select * from finish();
rollback;
