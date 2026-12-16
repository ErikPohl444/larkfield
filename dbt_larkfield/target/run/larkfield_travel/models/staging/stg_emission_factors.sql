
  
  create view "larkfield_dev_larkfield"."main"."stg_emission_factors__dbt_tmp" as (
    select
    activity,
    category,
    cabin,
    unit,
    try_cast(kgco2e_per_unit as decimal(10,4)) as kgco2e_per_unit,
    notes,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number
from "larkfield_dev_larkfield"."main"."raw_emission_factors"
  );
