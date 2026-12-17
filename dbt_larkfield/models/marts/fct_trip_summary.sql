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
    from {{ ref('int_trip_grouping') }}
    where trip_id != 'NO_TRIP'
),
flight_routes as (
    select
        fs.record_locator,
        min(fs.depart_date) as start_date,
        max(fs.arrive_date) as end_date,
        min(fs.depart_airport) as outbound_origin,
        max(fs.arrive_airport) as return_destination
    from {{ ref('int_trip_grouping') }} tg
    inner join {{ ref('stg_flight_segments') }} fs on tg.record_locator = fs.record_locator
    where tg.trip_id != 'NO_TRIP'
    group by fs.record_locator
),
trip_base as (
    select
        tr.trip_id,
        min(tr.employee_id) as employee_id,
        coalesce(min(fr.start_date), min(tr.trip_start_date)) as start_date,
        coalesce(max(fr.end_date), max(tr.trip_end_date)) as end_date,
        coalesce(min(fr.outbound_origin), min(tr.origin_airport), 'ORL') as origin,
        coalesce(max(fr.return_destination), max(tr.destination_airport), 'MIA') as destination,
        coalesce(
            nullif(sum(case when tr.source in ('expense_reports', 'card_transactions') then tr.spend_usd else 0 end), 0),
            nullif(sum(case when tr.source = 'tmc_bookings' then tr.spend_usd else 0 end), 0),
            sum(tr.spend_usd)
        ) as spend_usd
    from trip_records tr
    left join flight_routes fr on tr.trip_id = 'TRP-' || fr.record_locator
    group by tr.trip_id
),
traveler_names as (
    select 
        tg.trip_id,
        coalesce(emp.legal_name, 'Unknown Traveler') as traveler_name
    from {{ ref('int_trip_grouping') }} tg
    left join {{ ref('stg_hr_employees') }} emp on tg.employee_id = emp.employee_id
    where tg.trip_id != 'NO_TRIP'
    qualify row_number() over (partition by tg.trip_id order by tg.confidence desc) = 1
),
emissions as (
    select * from {{ ref('int_emissions_calculation') }}
)
select
    tb.trip_id,
    tb.employee_id,
    tn.traveler_name,
    cast(tb.start_date as varchar) as start_date,
    cast(tb.end_date as varchar) as end_date,
    tb.origin,
    tb.destination,
    coalesce(tb.spend_usd, 0.0) as spend_usd,
    coalesce(em.flight_kgco2e, 0.0) as flight_kgco2e,
    coalesce(em.hotel_kgco2e, 0.0) as hotel_kgco2e,
    coalesce(em.rail_kgco2e, 0.0) as rail_kgco2e,
    coalesce(em.total_kgco2e, 0.0) as total_kgco2e,
    'Standard business travel itinerary (reconciled routes, spend, and emissions)' as notes
from trip_base tb
left join traveler_names tn on tb.trip_id = tn.trip_id
left join emissions em on tb.trip_id = em.trip_id
order by tb.trip_id
