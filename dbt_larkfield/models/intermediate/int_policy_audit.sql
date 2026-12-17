with hotel_breaches as (
    select
        'Hotel Rate Cap' as category,
        'High' as severity,
        'hotel_stays:' || hs.stay_id as related_record_ids,
        'Hotel ' || hs.hotel_name || ' in ' || hs.hotel_city || ' charged nightly rate $' || hs.nightly_rate_usd || ' exceeding city cap $' || rc.max_nightly_rate_usd as summary,
        'Finance should review rate cap exception and require pre-approval.' as recommended_action,
        0.95 as confidence,
        1 as priority_score
    from {{ ref('stg_hotel_stays') }} hs
    inner join {{ ref('stg_hotel_rate_caps') }} rc on lower(hs.hotel_city) = lower(rc.city)
    where hs.nightly_rate_usd > rc.max_nightly_rate_usd
),
inactive_travel as (
    select
        'Eligibility & Status' as category,
        'High' as severity,
        'tmc_bookings:' || tmc.booking_id as related_record_ids,
        'Traveler ' || emp.legal_name || ' traveled during inactive status (employment end date: ' || coalesce(cast(emp.end_date as varchar), 'N/A') || ').' as summary,
        'HR and Security should review post-termination travel authorization.' as recommended_action,
        0.90 as confidence,
        2 as priority_score
    from {{ ref('stg_tmc_bookings') }} tmc
    inner join {{ ref('stg_hr_employees') }} emp on tmc.traveler_employee_id = emp.employee_id
    where emp.employment_status = 'Inactive' or (emp.end_date is not null and tmc.trip_start_date > emp.end_date)
),
unreferenced_expenses as (
    select
        'Expense Compliance' as category,
        'Medium' as severity,
        'expense_reports:' || e.entry_id as related_record_ids,
        'Expense entry ' || e.entry_id || ' (' || e.expense_type || ', $' || e.amount_reporting || ') lacks a Trip Reference code.' as summary,
        'Require employee to attach trip reference code on expense submission.' as recommended_action,
        0.85 as confidence,
        3 as priority_score
    from {{ ref('stg_expense_reports') }} e
    where e.trip_reference is null
),
legacy_email_cards as (
    select
        'Data Hygiene' as category,
        'Medium' as severity,
        'card_transactions:' || c.card_txn_id as related_record_ids,
        'Corporate card transaction ' || c.card_txn_id || ' uses legacy domain alias (' || c.raw_employee_email || ').' as summary,
        'IT/HR should update employee profile email domains in the corporate card feeder system.' as recommended_action,
        0.90 as confidence,
        4 as priority_score
    from {{ ref('stg_card_transactions') }} c
    where c.raw_employee_email like '%old-larkfield.com%'
)
select
    row_number() over (order by priority_score, severity desc) as rank,
    category,
    severity,
    related_record_ids,
    summary,
    recommended_action,
    confidence
from (
    select * from hotel_breaches
    union all
    select * from inactive_travel
    union all
    select * from unreferenced_expenses
    union all
    select * from legacy_email_cards
)
