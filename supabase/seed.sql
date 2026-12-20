-- DR-006: synthetic-only demo partner records; never seed by default.
-- Enable deliberately for a development environment with:
--   SET app.synthetic_data = 'true';
with inserted_bank as (
  insert into public.blood_banks (name, city, is_active, is_synthetic)
  select 'Sample Blood Bank', 'Pilot location not configured', false, true
  where current_setting('app.synthetic_data', true) = 'true'
    and not exists (
      select 1 from public.blood_banks where name = 'Sample Blood Bank' and is_synthetic
    )
  returning id
)
insert into public.hospitals (blood_bank_id, name, city, is_active, is_synthetic)
select id, 'Sample Hospital', 'Pilot location not configured', false, true
from inserted_bank;
