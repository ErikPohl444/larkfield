# Data dictionary

The data is synthetic. Names, companies, merchants and amounts are made up. OBT means the online booking tool.

## `hr_employees.csv`

`employee_id`, `legal_name`, `preferred_name`, `work_email`, `department`, `cost_center`, `manager_id`, `office_city`, `country`, `employment_status`, `start_date`, `end_date`, `title`

## `tmc_bookings.csv`

`booking_id`, `traveler_name`, `traveler_email`, `traveler_employee_id`, `booking_date`, `trip_start_date`, `trip_end_date`, `origin_airport`, `destination_airport`, `destination_city`, `record_locator`, `source_channel`, `booking_status`, `itinerary_type`, `total_booked_amount_usd`, `currency`, `trip_purpose`, `project_code`

## `obt_searches.csv`

`search_id`, `search_timestamp`, `requester_name`, `requester_email`, `origin_airport`, `destination_airport`, `depart_date`, `return_date`, `lowest_airfare_usd`, `selected_airfare_usd`, `selected_hotel_rate_usd`, `policy_status`, `result_count`, `action`, `booking_reference`

## `flight_segments.csv`

`segment_id`, `booking_id`, `record_locator`, `traveler_name`, `depart_date`, `depart_time`, `arrive_date`, `arrive_time`, `depart_airport`, `arrive_airport`, `carrier`, `flight_number`, `cabin`, `ticket_status`, `ticket_number`, `fare_usd`

## `hotel_stays.csv`

`stay_id`, `booking_id`, `traveler_name`, `hotel_name`, `hotel_city`, `check_in`, `check_out`, `nights`, `nightly_rate_usd`, `taxes_fees_usd`, `booking_status`, `source_channel`

## `card_transactions.csv`

`card_txn_id`, `employee_name_on_card`, `employee_email`, `transaction_date`, `post_date`, `merchant_name`, `merchant_city`, `merchant_country`, `amount_usd`, `currency`, `merchant_category`, `card_last4`, `approval_code`

## `expense_reports.csv`

The export as Larkfield's expense tool produced it. Its columns aren't documented. In `linked_records.csv`, use `expense_reports` as the source and each line's own ID as the `record_id`.

## `airports.csv`

`airport_code`, `airport_name`, `city`, `country`, `latitude`, `longitude` (decimal degrees)

## `emission_factors.csv`

- `activity`: `flight`, `rail` or `hotel`
- `category`: for flights, `short_haul` (segment distance under 3,700 km) or `long_haul` (3,700 km or more). For hotels, a two letter country code, or `default` for any country not listed. For rail, `any`.
- `cabin`: flights only
- `unit`: `passenger_km` or `room_night`
- `kgco2e_per_unit`: the factor

## `travel_policy_rules.csv`

Larkfield's travel policy, simplified for this exercise.

## `hotel_rate_caps.csv`

Maximum nightly hotel rate by city.
