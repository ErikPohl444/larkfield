select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select search_id
from "larkfield_dev"."main"."stg_obt_searches"
where search_id is null



      
    ) dbt_internal_test