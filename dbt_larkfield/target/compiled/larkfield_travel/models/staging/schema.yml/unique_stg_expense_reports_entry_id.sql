
    
    

select
    entry_id as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_expense_reports"
where entry_id is not null
group by entry_id
having count(*) > 1


