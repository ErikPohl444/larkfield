
  
  create view "larkfield_dev_larkfield"."main"."stg_obt_searches__dbt_tmp" as (
    select
    search_id,
    try_cast(search_timestamp as timestamp) as search_timestamp,
    requester_name,
    nullif(lower(trim(requester_email)), '') as raw_requester_email,
    coalesce(alias.canonical_email, nullif(lower(trim(requester_email)), '')) as requester_email,
    origin_airport,
    destination_airport,
    try_cast(depart_date as date) as depart_date,
    try_cast(return_date as date) as return_date,
    try_cast(lowest_airfare_usd as decimal(10,2)) as lowest_airfare_usd,
    try_cast(selected_airfare_usd as decimal(10,2)) as selected_airfare_usd,
    try_cast(selected_hotel_rate_usd as decimal(10,2)) as selected_hotel_rate_usd,
    policy_status,
    try_cast(result_count as integer) as result_count,
    action,
    nullif(trim(booking_reference), '') as booking_reference,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_obt_searches"
left join "larkfield_dev_larkfield"."main"."email_alias_conversion" alias on nullif(lower(trim(raw_obt_searches.requester_email)), '') = alias.alias_email
  );
