
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."fct_exceptions__dbt_tmp"
  
    as (
      select
    source_file,
    row_number() over (partition by source_file order by record_id) as row_number,
    record_id,
    'Unresolved Employee ID' as exception_type,
    'Employee ID was null or unresolvable in HR roster' as rejection_reason,
    customer_id,
    load_run_id as run_id,
    loaded_at,
    env
from "larkfield_dev_larkfield"."main"."int_trip_grouping"
where employee_id = 'UNKNOWN'
union all
select
    'tmc_bookings.csv' as source_file,
    row_number() over (order by booking_id) as row_number,
    booking_id as record_id,
    'Canceled Itinerary' as exception_type,
    'Booking status is Canceled/Void; excluded from active trips' as rejection_reason,
    customer_id,
    load_run_id as run_id,
    loaded_at,
    env
from "larkfield_dev_larkfield"."main"."stg_tmc_bookings"
where booking_status in ('Canceled', 'Void')
    );
  
  