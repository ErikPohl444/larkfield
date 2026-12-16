# Entity-Relationship Diagram & Join Analysis (Larkfield Bio)

## Mermaid ER Diagram

```mermaid
erDiagram
    HR_EMPLOYEES {
        string employee_id PK
        string legal_name
        string preferred_name
        string work_email UK
        string department
        string cost_center
        string manager_id FK
        string office_city
        string country
        string employment_status
        string start_date
        string end_date
        string title
    }

    TMC_BOOKINGS {
        string booking_id PK
        string traveler_name
        string traveler_email
        string traveler_employee_id FK
        string booking_date
        string trip_start_date
        string trip_end_date
        string origin_airport FK
        string destination_airport FK
        string destination_city
        string record_locator UK
        string source_channel
        string booking_status
        string itinerary_type
        float total_booked_amount_usd
        string currency
        string trip_purpose
        string project_code
    }

    OBT_SEARCHES {
        string search_id PK
        string search_timestamp
        string requester_name
        string requester_email
        string origin_airport FK
        string destination_airport FK
        string depart_date
        string return_date
        float lowest_airfare_usd
        float selected_airfare_usd
        float selected_hotel_rate_usd
        string policy_status
        int result_count
        string action
        string booking_reference FK
    }

    FLIGHT_SEGMENTS {
        string segment_id PK
        string booking_id FK
        string record_locator FK
        string traveler_name
        string depart_date
        string depart_time
        string arrive_date
        string arrive_time
        string depart_airport FK
        string arrive_airport FK
        string carrier
        string flight_number
        string cabin
        string ticket_status
        string ticket_number
        float fare_usd
    }

    HOTEL_STAYS {
        string stay_id PK
        string booking_id FK
        string traveler_name
        string hotel_name
        string hotel_city
        string check_in
        string check_out
        int nights
        float nightly_rate_usd
        float taxes_fees_usd
        string booking_status
        string source_channel
    }

    CARD_TRANSACTIONS {
        string card_txn_id PK
        string employee_name_on_card
        string employee_email
        string transaction_date
        string post_date
        string merchant_name
        string merchant_city
        string merchant_country
        float amount_usd
        string currency
        string merchant_category
        string card_last4
        string approval_code
    }

    EXPENSE_REPORTS {
        string Entry_ID PK
        string Report_ID
        string Employee_Name
        string Employee_Email
        string Employee_Number FK
        string Txn_Date
        string Vendor
        string Location_City
        string Location_Country
        float Amount_Reporting
        string Reporting_Currency
        string Expense_Type
        string Approval_Status
        string Receipt_Description
        string Trip_Reference FK
        string Comment
    }

    AIRPORTS {
        string airport_code PK
        string airport_name
        string city
        string country
        float latitude
        float longitude
    }

    EMISSION_FACTORS {
        string activity
        string category
        string cabin
        string unit
        float kgco2e_per_unit
        string notes
    }

    HOTEL_RATE_CAPS {
        string city PK
        float max_nightly_rate_usd
    }

    TRAVEL_POLICY_RULES {
        string rule_id PK
        string rule_name
        string description
    }

    HR_EMPLOYEES ||--o{ TMC_BOOKINGS : "traveler_employee_id -> employee_id (4 nulls)"
    HR_EMPLOYEES ||--o{ OBT_SEARCHES : "requester_email -> work_email"
    HR_EMPLOYEES ||--o{ CARD_TRANSACTIONS : "employee_email -> work_email (old domain mismatch)"
    HR_EMPLOYEES ||--o{ EXPENSE_REPORTS : "Employee Number -> employee_id"
    TMC_BOOKINGS ||--o{ FLIGHT_SEGMENTS : "booking_id / record_locator"
    TMC_BOOKINGS ||--o{ HOTEL_STAYS : "booking_id (2 nulls in hotel stays)"
    TMC_BOOKINGS ||--o{ OBT_SEARCHES : "booking_reference -> record_locator"
    TMC_BOOKINGS ||--o{ EXPENSE_REPORTS : "Trip_Reference -> record_locator (6 nulls)"
    AIRPORTS ||--o{ TMC_BOOKINGS : "origin/destination_airport -> airport_code"
    AIRPORTS ||--o{ FLIGHT_SEGMENTS : "depart/arrive_airport -> airport_code"
    AIRPORTS ||--o{ OBT_SEARCHES : "origin/destination_airport -> airport_code"
    HOTEL_RATE_CAPS ||--o{ HOTEL_STAYS : "city -> hotel_city"
```

## Join Paths & Natural Keys

1. **Employee Resolution (`employee_id` / `Employee Number` / Emails / Names):**
   - **Primary Roster:** `hr_employees.csv` (`employee_id` primary key, `work_email` unique).
   - **TMC Bookings:** `traveler_employee_id` links directly to `employee_id` (note: 4 rows have null employee IDs; must fall back to `traveler_email` or fuzzy `traveler_name`).
   - **Card Transactions:** Links via `employee_email` to `work_email` (note: `ana.munoz@old-larkfield.com` uses an old domain alias that requires mapping).
   - **Expense Reports:** Links via `Employee Number` to `employee_id` (format `E1001` matches `employee_id`).
   - **OBT Searches:** Links via `requester_email` to `work_email`.

2. **Trip Grouping (`record_locator` / `booking_id` / `Trip_Reference` / `booking_reference`):**
   - **TMC Bookings:** `record_locator` (e.g., `AUS4QP`) is the golden anchor for official bookings.
   - **Flight Segments & Hotel Stays:** Join to `tmc_bookings` via `booking_id` and `record_locator`. (Note: `hotel_stays` has 2 records where `booking_id` is null, requiring date and traveler matching).
   - **Expense Reports:** Contains `Trip_Reference` which matches `record_locator` (6 nulls/unreferenced expense lines).
   - **OBT Searches:** Contains `booking_reference` which matches `record_locator` for searches that successfully converted to bookings.

3. **Spatial & Environmental Lookup (`airports.csv`, `emission_factors.csv`, `hotel_rate_caps.csv`):**
   - **Airports:** `origin_airport` and `destination_airport` in `tmc_bookings`, `flight_segments`, and `obt_searches` join to `airports.csv` on `airport_code` to retrieve `latitude` and `longitude` for Haversine distance calculation.
   - **Emission Factors:** `flight_segments` join based on `cabin` and segment distance (<3,700 km = `short_haul`, >=3,700 km = `long_haul`). `hotel_stays` join based on country code (derived from city/airport) or `default`.
   - **Hotel Rate Caps:** `hotel_stays.hotel_city` joins to `hotel_rate_caps.city` to compare `nightly_rate_usd` against `max_nightly_rate_usd`.

## Join Traps, Missing/Dirty Keys, & Cross-System Overlaps

1. **Email Domain Aliasing:** Card transactions feature `ana.munoz@old-larkfield.com`, whereas HR and TMC use `@larkfieldbio.com`. Direct email joins will fail unless domain normalization or alias mapping is applied.
2. **Name Variations / Abbreviations:** TMC and flight/hotel feeds use abbreviated names (e.g., `A. Munoz`, `Ananya I.`, `C Wong`), while HR uses full legal names (`Amélie Laurent`, `Ana Muñoz`). Exact name joins are unreliable.
3. **Orphaned Hotel Stays & Expenses:** 2 hotel stays have null `booking_id`, and 6 expense entries have null `Trip_Reference`. These require temporal (date overlap) and employee-based heuristic linking.
4. **Canceled / Held Itineraries:** Flight segments include `Canceled` or `Held` ticket statuses, and OBT searches include `Abandoned` actions. These must be correctly categorized in `linked_records.csv` (some with `NO_TRIP` or lower confidence) and surfaced in `review_items.csv`.
