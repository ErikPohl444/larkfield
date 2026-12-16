select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    work_email as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_hr_employees"
where work_email is not null
group by work_email
having count(*) > 1



      
    ) dbt_internal_test