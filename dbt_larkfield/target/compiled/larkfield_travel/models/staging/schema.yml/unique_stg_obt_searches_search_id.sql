
    
    

select
    search_id as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_obt_searches"
where search_id is not null
group by search_id
having count(*) > 1


