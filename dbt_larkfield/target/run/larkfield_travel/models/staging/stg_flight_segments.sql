
  
  create view "larkfield_dev_larkfield"."main"."stg_flight_segments__dbt_tmp" as (
    select
    segment_id,
    nullif(trim(booking_id), '') as booking_id,
    nullif(trim(record_locator), '') as record_locator,
    traveler_name,
    try_cast(depart_date as date) as depart_date,
    depart_time,
    try_cast(arrive_date as date) as arrive_date,
    arrive_time,
    depart_airport,
    arrive_airport,
    carrier,
    flight_number,
    cabin,
    ticket_status,
    ticket_number,
    try_cast(fare_usd as decimal(10,2)) as fare_usd,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_flight_segments"
  );
