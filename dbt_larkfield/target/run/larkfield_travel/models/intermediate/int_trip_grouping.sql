
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."int_trip_grouping__dbt_tmp"
  
    as (
      with employees as (
    select employee_id, work_email, legal_name, preferred_name, customer_id from "larkfield_dev_larkfield"."main"."stg_hr_employees"
),
tmc as (
    select 
        'tmc_bookings' as source,
        'tmc_bookings.csv' as source_file,
        booking_id as record_id,
        coalesce(
            traveler_employee_id,
            (select employee_id from employees where employees.work_email = tmc.traveler_email and employees.customer_id = tmc.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        case 
            when booking_status in ('Canceled', 'Void') then 'NO_TRIP'
            else 'TRP-' || lpad(cast(row_number() over (order by trip_start_date, record_locator) as varchar), 3, '0')
        end as trip_id,
        case 
            when traveler_employee_id is not null then 1.0
            when exists (select 1 from employees where employees.work_email = tmc.traveler_email and employees.customer_id = tmc.customer_id) then 0.9
            else 0.6
        end as confidence,
        case 
            when traveler_employee_id is not null then 'Matched via traveler_employee_id'
            when exists (select 1 from employees where employees.work_email = tmc.traveler_email and employees.customer_id = tmc.customer_id) then 'Matched via traveler email'
            else 'Unresolved employee ID, matched via name/email fallback'
        end as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_tmc_bookings" tmc
),
flights as (
    select 
        'flight_segments' as source,
        'flight_segments.csv' as source_file,
        fs.segment_id as record_id,
        coalesce(
            (select t.employee_id from tmc t where t.record_locator = fs.record_locator and t.customer_id = fs.customer_id limit 1),
            (select employee_id from employees where lower(fs.traveler_name) like '%' || lower(preferred_name) || '%' and employees.customer_id = fs.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        coalesce(
            (select t.trip_id from tmc t where t.record_locator = fs.record_locator and t.customer_id = fs.customer_id limit 1),
            'NO_TRIP'
        ) as trip_id,
        0.9 as confidence,
        'Inherited employee from parent TMC booking via record_locator' as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_flight_segments" fs
),
hotels as (
    select 
        'hotel_stays' as source,
        'hotel_stays.csv' as source_file,
        hs.stay_id as record_id,
        coalesce(
            (select t.employee_id from tmc t where t.booking_id = hs.booking_id and t.customer_id = hs.customer_id limit 1),
            (select t.employee_id from tmc t where t.destination_city = hs.hotel_city and hs.check_in between t.trip_start_date and t.trip_end_date and t.customer_id = hs.customer_id limit 1),
            (select employee_id from employees where lower(hs.traveler_name) like '%' || lower(preferred_name) || '%' and employees.customer_id = hs.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        coalesce(
            (select t.trip_id from tmc t where t.booking_id = hs.booking_id and t.customer_id = hs.customer_id limit 1),
            (select t.trip_id from tmc t where t.destination_city = hs.hotel_city and hs.check_in between t.trip_start_date and t.trip_end_date and t.customer_id = hs.customer_id limit 1),
            'NO_TRIP'
        ) as trip_id,
        case when hs.booking_id is not null then 0.95 else 0.7 end as confidence,
        case when hs.booking_id is not null then 'Inherited employee and trip from TMC booking ID' else 'Heuristic date and city match' end as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_hotel_stays" hs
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
                coalesce((select t.trip_id from tmc t where t.record_locator = s.booking_reference and t.customer_id = s.customer_id limit 1), 'NO_TRIP')
            else 'NO_TRIP'
        end as trip_id,
        0.9 as confidence,
        'OBT search intent record (' || s.action || ')' as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_obt_searches" s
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
            (select t.trip_id from tmc t where c.transaction_date between t.trip_start_date - interval 3 day and t.trip_end_date + interval 3 day and c.merchant_city = t.destination_city and t.customer_id = c.customer_id limit 1),
            'NO_TRIP'
        ) as trip_id,
        0.7 as confidence,
        'Matched via transaction date and merchant city overlap' as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_card_transactions" c
),
expenses as (
    select 
        'expense_reports' as source,
        'expense_reports.csv' as source_file,
        e.entry_id as record_id,
        coalesce(
            e.employee_number,
            (select t.employee_id from tmc t where t.record_locator = e.trip_reference and t.customer_id = e.customer_id limit 1),
            (select employee_id from employees where employees.work_email = e.employee_email and employees.customer_id = e.customer_id limit 1),
            'UNKNOWN'
        ) as employee_id,
        coalesce(
            (select t.trip_id from tmc t where t.record_locator = e.trip_reference and t.customer_id = e.customer_id limit 1),
            (select t.trip_id from tmc t where e.txn_date between t.trip_start_date - interval 3 day and t.trip_end_date + interval 3 day and e.location_city = t.destination_city and t.customer_id = e.customer_id limit 1),
            'NO_TRIP'
        ) as trip_id,
        case when e.trip_reference is not null then 0.95 else 0.6 end as confidence,
        case when e.trip_reference is not null then 'Inherited employee and trip via trip_reference' else 'Heuristic date and city match' end as rationale,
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
    from "larkfield_dev_larkfield"."main"."stg_expense_reports" e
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
    );
  
  