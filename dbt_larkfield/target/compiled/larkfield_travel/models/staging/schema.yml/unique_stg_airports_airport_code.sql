
    
    

select
    airport_code as unique_field,
    count(*) as n_records

from "larkfield_dev"."main"."stg_airports"
where airport_code is not null
group by airport_code
having count(*) > 1


