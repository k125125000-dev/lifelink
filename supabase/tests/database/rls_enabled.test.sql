-- SR-004: every table in the public schema has Row Level Security enabled.
begin;
select plan(1);

select is_empty(
  $$select c.relname
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'public'
       and c.relkind in ('r', 'p')
       and not c.relrowsecurity
       and not exists (
         select 1 from pg_depend d where d.objid = c.oid and d.deptype = 'e'
       )$$,
  'no public table has RLS disabled'
);

select * from finish();
rollback;
