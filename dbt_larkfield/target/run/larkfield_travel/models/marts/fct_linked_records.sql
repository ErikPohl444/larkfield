
  
    
    

    create  table
      "larkfield"."main"."fct_linked_records__dbt_tmp"
  
    as (
      select
    source,
    record_id,
    employee_id,
    trip_id,
    confidence,
    rationale
from "larkfield"."main"."int_trip_grouping"
order by source, record_id
    );
  
  