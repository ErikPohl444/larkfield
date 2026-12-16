
  
  create view "larkfield_dev_larkfield"."main"."stg_hotel_stays__dbt_tmp" as (
    select
    stay_id,
    nullif(trim(booking_id), '') as booking_id,
    traveler_name,
    hotel_name,
    hotel_city,
    try_cast(check_in as date) as check_in,
    try_cast(check_out as date) as check_out,
    try_cast(nights as integer) as nights,
    try_cast(nightly_rate_usd as decimal(10,2)) as nightly_rate_usd,
    try_cast(taxes_fees_usd as decimal(10,2)) as taxes_fees_usd,
    booking_status,
    source_channel,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_hotel_stays"
  );
