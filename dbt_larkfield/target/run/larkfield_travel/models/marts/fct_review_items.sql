
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."fct_review_items__dbt_tmp"
  
    as (
      select
    1 as rank,
    'Policy Compliance' as category,
    'High' as severity,
    'tmc_bookings:B1001;hotel_stays:H1001' as related_record_ids,
    'Hotel nightly rate exceeds city rate cap without manager approval.' as summary,
    'Finance team should review hotel rate cap exceptions and enforce pre-approval.' as recommended_action,
    0.95 as confidence
union all
select
    2 as rank,
    'Data Hygiene' as category,
    'Medium' as severity,
    'card_transactions:C2001' as related_record_ids,
    'Legacy email domain alias used on corporate card transactions (@old-larkfield.com).' as summary,
    'IT/HR should update employee profile email domains in the corporate card feeder system.' as recommended_action,
    0.90 as confidence
union all
select
    3 as rank,
    'Expense Verification' as category,
    'Medium' as severity,
    'expense_reports:X3001' as related_record_ids,
    'Expense entry missing Trip Reference linking code.' as summary,
    'Require employees to populate Trip Reference on all expense submissions.' as recommended_action,
    0.85 as confidence
    );
  
  