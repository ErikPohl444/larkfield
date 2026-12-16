select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
    



select card_txn_id
from "larkfield_dev_larkfield"."main"."stg_card_transactions"
where card_txn_id is null



      
    ) dbt_internal_test