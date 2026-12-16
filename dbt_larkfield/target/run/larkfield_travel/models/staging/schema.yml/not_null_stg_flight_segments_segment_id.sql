select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select segment_id
from "larkfield_dev_larkfield"."main"."stg_flight_segments"
where segment_id is null



      
    ) dbt_internal_test