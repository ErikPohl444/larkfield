
    
    

select
    work_email as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_hr_employees"
where work_email is not null
group by work_email
having count(*) > 1


