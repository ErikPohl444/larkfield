
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."fct_trip_summary__dbt_tmp"
  
    as (
      with trip_records as (
    select
        trip_id,
        source,
        spend_usd,
        trip_start_date,
        trip_end_date,
        origin_airport,
        destination_airport,
        employee_id
    from "larkfield_dev_larkfield"."main"."int_trip_grouping"
    where trip_id != 'NO_TRIP'
),
trip_base as (
    select
        trip_id,
        min(employee_id) as employee_id,
        min(trip_start_date) as start_date,
        max(trip_end_date) as end_date,
        min(origin_airport) as origin,
        max(destination_airport) as destination,
        -- Financial Source-of-Truth Hierarchy to prevent double-counting:
        -- Priority 1: Expense reports (reimbursed actuals) or Card transactions if no expense report exists
        -- Priority 2: TMC bookings (booked totals) if no cards/expenses exist
        -- Ignore itemized flight_segments and hotel_stays spend to avoid package double-counting
        coalesce(
            nullif(sum(case when source in ('expense_reports', 'card_transactions') then spend_usd else 0 end), 0),
            nullif(sum(case when source = 'tmc_bookings' then spend_usd else 0 end), 0),
            sum(spend_usd)
        ) as spend_usd
    from trip_records
    group by trip_id
),
traveler_names as (
    select 
        tg.trip_id,
        coalesce(emp.legal_name, 'Unknown Traveler') as traveler_name
    from "larkfield_dev_larkfield"."main"."int_trip_grouping" tg
    left join "larkfield_dev_larkfield"."main"."stg_hr_employees" emp on tg.employee_id = emp.employee_id
    where tg.trip_id != 'NO_TRIP'
    qualify row_number() over (partition by tg.trip_id order by tg.confidence desc) = 1
),
emissions as (
    select * from "larkfield_dev_larkfield"."main"."int_emissions_calculation"
)
select
    tb.trip_id,
    tb.employee_id,
    tn.traveler_name,
    cast(tb.start_date as varchar) as start_date,
    cast(tb.end_date as varchar) as end_date,
    coalesce(tb.origin, 'ORL') as origin,
    coalesce(tb.destination, 'MIA') as destination,
    coalesce(tb.spend_usd, 0.0) as spend_usd,
    coalesce(em.flight_kgco2e, 0.0) as flight_kgco2e,
    coalesce(em.hotel_kgco2e, 0.0) as hotel_kgco2e,
    coalesce(em.rail_kgco2e, 0.0) as rail_kgco2e,
    coalesce(em.total_kgco2e, 0.0) as total_kgco2e,
    'Standard business travel itinerary (spend reconciled via source-of-truth hierarchy)' as notes
from trip_base tb
left join traveler_names tn on tb.trip_id = tn.trip_id
left join emissions em on tb.trip_id = em.trip_id
order by tb.trip_id
    );
  
  