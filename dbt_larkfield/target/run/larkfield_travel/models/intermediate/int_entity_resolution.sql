
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."int_entity_resolution__dbt_tmp"
  
    as (
      select
    emp.employee_id,
    emp.legal_name,
    emp.work_email,
    'HR_DIRECT' as match_method,
    1.0 as confidence
from "larkfield_dev_larkfield"."main"."stg_hr_employees" emp
union all
-- We can build a comprehensive view or mapping for all source records
select 
    null as employee_id,
    null as legal_name,
    null as work_email,
    'NONE' as match_method,
    0.0 as confidence
where false
    );
  
  