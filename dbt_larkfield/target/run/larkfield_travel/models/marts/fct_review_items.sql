
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."fct_review_items__dbt_tmp"
  
    as (
      select
    rank,
    category,
    severity,
    related_record_ids,
    summary,
    recommended_action,
    confidence
from "larkfield_dev_larkfield"."main"."int_policy_audit"
order by rank
    );
  
  