
  
  create view "larkfield"."main"."stg_hotel_rate_caps__dbt_tmp" as (
    select
    city,
    try_cast(max_nightly_rate_usd as decimal(10,2)) as max_nightly_rate_usd,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number
from "larkfield"."main"."raw_hotel_rate_caps"
  );
