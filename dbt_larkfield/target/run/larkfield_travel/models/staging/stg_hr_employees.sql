
  
  create view "larkfield_dev_larkfield"."main"."stg_hr_employees__dbt_tmp" as (
    select
    employee_id,
    legal_name,
    preferred_name,
    lower(trim(work_email)) as work_email,
    department,
    cost_center,
    manager_id,
    office_city,
    country,
    employment_status,
    try_cast(start_date as date) as start_date,
    try_cast(end_date as date) as end_date,
    title,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_hr_employees"
  );
