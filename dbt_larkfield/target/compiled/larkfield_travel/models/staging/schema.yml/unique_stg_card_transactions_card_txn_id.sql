
    
    

select
    card_txn_id as unique_field,
    count(*) as n_records

from "larkfield_dev_larkfield"."main"."stg_card_transactions"
where card_txn_id is not null
group by card_txn_id
having count(*) > 1


