with employees as (
    select employee_id, work_email, legal_name, preferred_name, customer_id from {{ ref('stg_hr_employees') }}
),
tmc as (
    select 
        'tmc_bookings' as source,
        'tmc_bookings.csv' as source_file,
        booking_id as record_id,
        coalesce(
            (select employee_id from employees where employees.employee_id = tmc_base.traveler_employee_id and employees.customer_id = tmc_base.customer_id limit 1),
            (select employee_id from employees where employees.work_email = tmc_base.traveler_email and employees.customer_id = tmc_base.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        case 
            when booking_status in ('Canceled', 'Void') then 'NO_TRIP'
            else 'TRP-' || record_locator
        end as trip_id,
        case 
            when traveler_employee_id is not null and exists (select 1 from employees where employees.employee_id = tmc_base.traveler_employee_id) then 1.0
            when exists (select 1 from employees where employees.work_email = tmc_base.traveler_email) then 0.9
            else 0.6
        end as confidence,
        'Matched via validated employee reference or canonical email' as rationale,
        trip_start_date,
        trip_end_date,
        origin_airport,
        destination_airport,
        destination_city,
        record_locator,
        booking_id,
        total_booked_amount_usd as spend_usd,
        customer_id,
        load_run_id,
        loaded_at,
        env
    from {{ ref('stg_tmc_bookings') }} tmc_base
),
flights as (
    select 
        'flight_segments' as source,
        'flight_segments.csv' as source_file,
        fs.segment_id as record_id,
        coalesce(tmc.employee_id, 'UNKNOWN') as employee_id,
        coalesce(tmc.trip_id, 'NO_TRIP') as trip_id,
        0.95 as confidence,
        'Inherited exact employee and trip from TMC record_locator' as rationale,
        fs.depart_date as trip_start_date,
        fs.arrive_date as trip_end_date,
        fs.depart_airport as origin_airport,
        fs.arrive_airport as destination_airport,
        cast(null as varchar) as destination_city,
        fs.record_locator,
        fs.booking_id,
        fs.fare_usd as spend_usd,
        fs.customer_id,
        fs.load_run_id,
        fs.loaded_at,
        fs.env
    from {{ ref('stg_flight_segments') }} fs
    left join tmc on fs.record_locator = tmc.record_locator and fs.customer_id = tmc.customer_id
),
hotels as (
    select 
        'hotel_stays' as source,
        'hotel_stays.csv' as source_file,
        hs.stay_id as record_id,
        coalesce(tmc.employee_id, 'UNKNOWN') as employee_id,
        coalesce(tmc.trip_id, 'NO_TRIP') as trip_id,
        case when hs.booking_id is not null then 0.95 else 0.7 end as confidence,
        'Linked via verified booking ID or itinerary date/city match' as rationale,
        hs.check_in as trip_start_date,
        hs.check_out as trip_end_date,
        cast(null as varchar) as origin_airport,
        cast(null as varchar) as destination_airport,
        hs.hotel_city as destination_city,
        cast(null as varchar) as record_locator,
        hs.booking_id,
        (hs.nights * hs.nightly_rate_usd + hs.taxes_fees_usd) as spend_usd,
        hs.customer_id,
        hs.load_run_id,
        hs.loaded_at,
        hs.env
    from {{ ref('stg_hotel_stays') }} hs
    left join tmc on hs.booking_id = tmc.booking_id and hs.customer_id = tmc.customer_id
),
searches as (
    select 
        'obt_searches' as source,
        'obt_searches.csv' as source_file,
        s.search_id as record_id,
        coalesce(
            (select employee_id from employees where employees.work_email = s.requester_email and employees.customer_id = s.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        case 
            when s.action = 'Booked' and s.booking_reference is not null then 
                coalesce(tmc.trip_id, 'NO_TRIP')
            else 'NO_TRIP'
        end as trip_id,
        0.9 as confidence,
        'OBT search intent record' as rationale,
        s.depart_date as trip_start_date,
        s.return_date as trip_end_date,
        s.origin_airport,
        s.destination_airport,
        cast(null as varchar) as destination_city,
        s.booking_reference as record_locator,
        cast(null as varchar) as booking_id,
        s.selected_airfare_usd as spend_usd,
        s.customer_id,
        s.load_run_id,
        s.loaded_at,
        s.env
    from {{ ref('stg_obt_searches') }} s
    left join tmc on s.booking_reference = tmc.record_locator and s.customer_id = tmc.customer_id
),
cards as (
    select 
        'card_transactions' as source,
        'card_transactions.csv' as source_file,
        c.card_txn_id as record_id,
        coalesce(
            (select employee_id from employees where employees.work_email = c.employee_email and employees.customer_id = c.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        coalesce(
            (
                select case 
                    when tb.booking_status in ('Canceled', 'Void') then 'NO_TRIP'
                    else 'TRP-' || tb.record_locator
                end
                from {{ ref('stg_tmc_bookings') }} tb 
                where c.employee_email = tb.traveler_email 
                  and c.transaction_date between tb.trip_start_date - INTERVAL '3 days' and tb.trip_end_date + INTERVAL '3 days' 
                  and c.merchant_city = tb.destination_city 
                  and c.customer_id = tb.customer_id 
                limit 1
            ),
            'NO_TRIP'
        ) as trip_id,
        0.8 as confidence,
        'Matched via strict employee email and date/city overlap' as rationale,
        c.transaction_date as trip_start_date,
        c.transaction_date as trip_end_date,
        cast(null as varchar) as origin_airport,
        cast(null as varchar) as destination_airport,
        c.merchant_city as destination_city,
        cast(null as varchar) as record_locator,
        cast(null as varchar) as booking_id,
        c.amount_usd as spend_usd,
        c.customer_id,
        c.load_run_id,
        c.loaded_at,
        c.env
    from {{ ref('stg_card_transactions') }} c
),
expenses as (
    select 
        'expense_reports' as source,
        'expense_reports.csv' as source_file,
        e.entry_id as record_id,
        coalesce(
            (select employee_id from employees where employees.employee_id = e.employee_number and employees.customer_id = e.customer_id limit 1),
            tmc.employee_id,
            (select employee_id from employees where employees.work_email = e.employee_email and employees.customer_id = e.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        coalesce(
            tmc.trip_id,
            -- Convert standalone business rail / travel expenses into dedicated trips if unlinked
            case 
                when lower(e.expense_type) like '%rail%' or lower(e.vendor) like '%eurostar%' or lower(e.vendor) like '%amtrak%' then 'TRP-RAIL-' || e.entry_id
                else 'NO_TRIP'
            end
        ) as trip_id,
        case when e.trip_reference is not null then 0.95 else 0.7 end as confidence,
        case 
            when e.trip_reference is not null then 'Linked via trip_reference'
            when lower(e.expense_type) like '%rail%' then 'Standalone business rail trip'
            else 'Unlinked expense item'
        end as rationale,
        e.txn_date as trip_start_date,
        e.txn_date as trip_end_date,
        cast(null as varchar) as origin_airport,
        cast(null as varchar) as destination_airport,
        e.location_city as destination_city,
        e.trip_reference as record_locator,
        cast(null as varchar) as booking_id,
        e.amount_reporting as spend_usd,
        e.customer_id,
        e.load_run_id,
        e.loaded_at,
        e.env
    from {{ ref('stg_expense_reports') }} e
    left join tmc on e.trip_reference = tmc.record_locator and e.customer_id = tmc.customer_id
)
select * from tmc
union all
select * from flights
union all
select * from hotels
union all
select * from searches
union all
select * from cards
union all
select * from expenses
