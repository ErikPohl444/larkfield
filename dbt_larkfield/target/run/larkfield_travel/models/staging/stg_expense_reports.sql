
  
  create view "larkfield_dev_larkfield"."main"."stg_expense_reports__dbt_tmp" as (
    select
    entry_id,
    report_id,
    employee_name,
    nullif(lower(trim(employee_email)), '') as raw_employee_email,
    coalesce(alias.canonical_email, nullif(lower(trim(employee_email)), '')) as employee_email,
    nullif(trim(employee_number), '') as employee_number,
    try_cast(strptime(txn_date, '%d-%b-%Y') as date) as txn_date,
    vendor,
    location_city,
    location_country,
    try_cast(amount_reporting as decimal(10,2)) as amount_reporting,
    reporting_currency,
    expense_type,
    approval_status,
    receipt_description,
    nullif(trim(trip_reference), '') as trip_reference,
    comment,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_expense_reports"
left join "larkfield_dev_larkfield"."main"."email_alias_conversion" alias on nullif(lower(trim(raw_expense_reports.employee_email)), '') = alias.alias_email
  );
