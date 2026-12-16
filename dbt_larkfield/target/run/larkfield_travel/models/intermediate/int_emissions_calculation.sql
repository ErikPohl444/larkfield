
  
    
    

    create  table
      "larkfield_dev_larkfield"."main"."int_emissions_calculation__dbt_tmp"
  
    as (
      with flight_legs as (
    select
        fs.segment_id as record_id,
        fs.cabin,
        fs.ticket_status,
        origin.latitude as o_lat,
        origin.longitude as o_lon,
        dest.latitude as d_lat,
        dest.longitude as d_lon
    from "larkfield_dev_larkfield"."main"."stg_flight_segments" fs
    left join "larkfield_dev_larkfield"."main"."stg_airports" origin on fs.depart_airport = origin.airport_code
    left join "larkfield_dev_larkfield"."main"."stg_airports" dest on fs.arrive_airport = dest.airport_code
),
flight_distances as (
    select
        record_id,
        cabin,
        ticket_status,
        case 
            when o_lat is not null and d_lat is not null then
                2 * 6371 * asin(sqrt(
                    power(sin(radians(d_lat - o_lat) / 2), 2) +
                    cos(radians(o_lat)) * cos(radians(d_lat)) *
                    power(sin(radians(d_lon - o_lon) / 2), 2)
                ))
            else 1000.0
        end as distance_km
    from flight_legs
),
flight_emissions as (
    select
        fd.record_id,
        case 
            when fd.ticket_status in ('Canceled', 'Void') then 0.0
            else fd.distance_km * coalesce(ef.kgco2e_per_unit, 0.15)
        end as flight_kgco2e
    from flight_distances fd
    left join "larkfield_dev_larkfield"."main"."stg_emission_factors" ef on ef.activity = 'flight'
        and (
            (fd.distance_km < 3700 and ef.category = 'short_haul') or
            (fd.distance_km >= 3700 and ef.category = 'long_haul')
        )
        and (ef.cabin = fd.cabin or ef.cabin is null)
),
hotel_emissions as (
    select
        hs.stay_id as record_id,
        case 
            when hs.booking_status in ('Canceled', 'Void') then 0.0
            else hs.nights * coalesce(ef.kgco2e_per_unit, 20.0)
        end as hotel_kgco2e
    from "larkfield_dev_larkfield"."main"."stg_hotel_stays" hs
    left join "larkfield_dev_larkfield"."main"."stg_airports" a on hs.hotel_city = a.city
    left join "larkfield_dev_larkfield"."main"."stg_emission_factors" ef on ef.activity = 'hotel' and (ef.category = a.country or ef.category = 'default')
),
rail_emissions as (
    select
        e.entry_id as record_id,
        300.0 * coalesce(ef.kgco2e_per_unit, 0.035) as rail_kgco2e
    from "larkfield_dev_larkfield"."main"."stg_expense_reports" e
    left join "larkfield_dev_larkfield"."main"."stg_emission_factors" ef on ef.activity = 'rail'
    where lower(e.expense_type) like '%rail%' or lower(e.vendor) like '%eurostar%' or lower(e.vendor) like '%amtrak%'
)
select 
    tg.trip_id,
    sum(coalesce(fe.flight_kgco2e, 0.0)) as flight_kgco2e,
    sum(coalesce(he.hotel_kgco2e, 0.0)) as hotel_kgco2e,
    sum(coalesce(re.rail_kgco2e, 0.0)) as rail_kgco2e,
    sum(coalesce(fe.flight_kgco2e, 0.0)) + sum(coalesce(he.hotel_kgco2e, 0.0)) + sum(coalesce(re.rail_kgco2e, 0.0)) as total_kgco2e
from "larkfield_dev_larkfield"."main"."int_trip_grouping" tg
left join "larkfield_dev_larkfield"."main"."stg_flight_segments" fs on tg.source = 'flight_segments' and tg.record_id = fs.segment_id
left join flight_emissions fe on fs.segment_id = fe.record_id
left join "larkfield_dev_larkfield"."main"."stg_hotel_stays" hs on tg.source = 'hotel_stays' and tg.record_id = hs.stay_id
left join hotel_emissions he on hs.stay_id = he.record_id
left join "larkfield_dev_larkfield"."main"."stg_expense_reports" er on tg.source = 'expense_reports' and tg.record_id = er.entry_id
left join rail_emissions re on er.entry_id = re.record_id
where tg.trip_id != 'NO_TRIP'
group by tg.trip_id
    );
  
  