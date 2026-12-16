select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select work_email
from "larkfield_dev_larkfield"."main"."stg_hr_employees"
where work_email is null



      
    ) dbt_internal_test