
  
  create view "larkfield_dev_larkfield"."main"."stg_airports__dbt_tmp" as (
    select
    airport_code,
    airport_name,
    city,
    country,
    try_cast(latitude as decimal(9,6)) as latitude,
    try_cast(longitude as decimal(9,6)) as longitude,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number
from "larkfield_dev_larkfield"."main"."raw_airports"
  );
