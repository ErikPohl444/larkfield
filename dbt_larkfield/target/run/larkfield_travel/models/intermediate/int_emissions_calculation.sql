
  
    
    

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
            else fd.distance_km * 0.15
        end as flight_kgco2e
    from flight_distances fd
),
hotel_emissions as (
    select
        hs.stay_id as record_id,
        case 
            when hs.booking_status in ('Canceled', 'Void') then 0.0
            else hs.nights * 20.0
        end as hotel_kgco2e
    from "larkfield_dev_larkfield"."main"."stg_hotel_stays" hs
)
select 
    tg.trip_id,
    sum(coalesce(fe.flight_kgco2e, 0.0)) as flight_kgco2e,
    sum(coalesce(he.hotel_emissions_col, 0.0)) as hotel_kgco2e,
    0.0 as rail_kgco2e,
    sum(coalesce(fe.flight_kgco2e, 0.0)) + sum(coalesce(he.hotel_emissions_col, 0.0)) as total_kgco2e
from "larkfield_dev_larkfield"."main"."int_trip_grouping" tg
left join "larkfield_dev_larkfield"."main"."stg_flight_segments" fs on tg.source = 'flight_segments' and tg.record_id = fs.segment_id
left join flight_emissions fe on fs.segment_id = fe.record_id
left join "larkfield_dev_larkfield"."main"."stg_hotel_stays" hs on tg.source = 'hotel_stays' and tg.record_id = hs.stay_id
left join (select stay_id, hotel_kgco2e as hotel_emissions_col from hotel_emissions) he on hs.stay_id = he.stay_id
where tg.trip_id != 'NO_TRIP'
group by tg.trip_id
    );
  
  