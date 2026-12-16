select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select stay_id
from "larkfield"."main"."stg_hotel_stays"
where stay_id is null



      
    ) dbt_internal_test