
  
  create view "larkfield"."main"."stg_travel_policy_rules__dbt_tmp" as (
    select
    rule_id,
    rule_name,
    description,
    load_run_id,
    loaded_at,
    source_file,
    source_row_number
from "larkfield"."main"."raw_travel_policy_rules"
  );
