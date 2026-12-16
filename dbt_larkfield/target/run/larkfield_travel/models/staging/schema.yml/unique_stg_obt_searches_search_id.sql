select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    

select
    search_id as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_obt_searches"
where search_id is not null
group by search_id
having count(*) > 1



      
    ) dbt_internal_test