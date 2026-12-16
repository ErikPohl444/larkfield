
  
  create view "larkfield_dev_larkfield"."main"."stg_tmc_bookings__dbt_tmp" as (
    select
    booking_id,
    traveler_name,
    nullif(lower(trim(traveler_email)), '') as raw_traveler_email,
    coalesce(alias.canonical_email, nullif(lower(trim(traveler_email)), '')) as traveler_email,
    nullif(trim(traveler_employee_id), '') as traveler_employee_id,
    try_cast(booking_date as date) as booking_date,
    try_cast(trip_start_date as date) as trip_start_date,
    try_cast(trip_end_date as date) as trip_end_date,
    origin_airport,
    destination_airport,
    destination_city,
    nullif(trim(record_locator), '') as record_locator,
    source_channel,
    booking_status,
    itinerary_type,
    try_cast(total_booked_amount_usd as decimal(10,2)) as total_booked_amount_usd,
    currency,
    trip_purpose,
    project_code,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_tmc_bookings"
left join "larkfield_dev_larkfield"."main"."email_alias_conversion" alias on nullif(lower(trim(raw_tmc_bookings.traveler_email)), '') = alias.alias_email
  );
