
    
    

select
    stay_id as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_hotel_stays"
where stay_id is not null
group by stay_id
having count(*) > 1


