
  
  create view "larkfield_dev_larkfield"."main"."stg_card_transactions__dbt_tmp" as (
    select
    card_txn_id,
    employee_name_on_card,
    nullif(lower(trim(employee_email)), '') as raw_employee_email,
    coalesce(alias.canonical_email, nullif(lower(trim(employee_email)), '')) as employee_email,
    try_cast(transaction_date as date) as transaction_date,
    try_cast(post_date as date) as post_date,
    merchant_name,
    merchant_city,
    merchant_country,
    try_cast(amount_usd as decimal(10,2)) as amount_usd,
    currency,
    merchant_category,
    card_last4,
    approval_code,
    customer_id,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number,
    env
from "larkfield_dev_larkfield"."main"."raw_card_transactions"
left join "larkfield_dev_larkfield"."main"."email_alias_conversion" alias on nullif(lower(trim(raw_card_transactions.employee_email)), '') = alias.alias_email
  );
