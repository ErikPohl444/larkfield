# First-Draft Real Data Dictionary & Profiling Report

This document details every table, column, observed data type, null count, distinct value count, conformance metrics, and domain quirks discovered during profiling of the Larkfield Bio source data.

---

## Column Weighting Methodology

To compute robust table-level quality and non-conformance scores, each column was assigned a weight based on its structural importance:
1. **`3.0x` Weight (Critical Keys & Identifiers):** Primary keys, foreign/join keys, entity/trip matching fields (IDs, emails, employee numbers, record locators, booking references, dates, and times). These drive join integrity and trip reconstruction.
2. **`1.5x` Weight (Operational & Financial Metrics):** Numeric amounts, rates, taxes, fees, status codes, cabins, carriers, airport coordinates, and approval flags.
3. **`1.0x` Weight (Descriptive & Free-Text Fields):** Names, descriptions, vendor names, hotel names, department titles, and optional notes.

---

## Table Non-Conformance Rankings (Summary)

The following table ranks all 11 source files from highest to lowest non-conformance rate based on our profiling script, comparing key-weighted non-conformance vs. unweighted non-conformance:

| Rank | Source File | Row Count | Column Count | Weighted Non-Conform % | Unweighted Non-Conform % | Primary Driver of Non-Conformance Score |
| :---: | :--- | :---: | :---: | :---: | :---: | :--- |
| **1** | `emission_factors.csv` | 23 | 6 | **25.16%** | **23.91%** | Missing cabin values (15 nulls) and optional notes (18 nulls). |
| **2** | `expense_reports.csv` | 43 | 16 | **22.08%** | **19.48%** | Non-ISO date formats (`Txn Date`), country codes (`AE`, `DE`), missing `Trip_Reference` (6 nulls), and comments (42 nulls). |
| **3** | `hr_employees.csv` | 24 | 13 | **20.63%** | **16.67%** | Inactive employee end dates (23 nulls), missing manager IDs (5 nulls), and country codes. |
| **4** | `airports.csv` | 26 | 6 | **20.00%** | **16.67%** | Country code formatting. |
| **5** | `flight_segments.csv` | 33 | 16 | **15.82%** | **13.07%** | Time strings (`depart_time`, `arrive_time` formatted as `HH:MM`) and missing ticket numbers (3 nulls). |
| **6** | `card_transactions.csv` | 45 | 13 | **9.23%** | **7.69%** | Country code formatting (`AE`, `DE`, `ES`, etc.). |
| **7** | `obt_searches.csv` | 21 | 15 | **2.38%** | **1.90%** | Unbooked searches lacking `booking_reference` (6 nulls). |
| **8** | `tmc_bookings.csv` | 16 | 18 | **1.69%** | **1.39%** | Missing traveler employee IDs (4 nulls). |
| **9** | `hotel_stays.csv` | 18 | 12 | **1.36%** | **0.93%** | Unlinked hotel stays missing `booking_id` (2 nulls). |
| **10** | `hotel_rate_caps.csv` | 16 | 2 | **0.00%** | **0.00%** | Perfect conformance (all required fields present). |
| **11** | `travel_policy_rules.csv` | 7 | 3 | **0.00%** | **0.00%** | Perfect conformance (all required fields present). |

---

## Detailed Table Profiles

### 1. `hr_employees.csv` (24 rows, 13 columns)
- `employee_id` (PK, String): 0 nulls, 24 distinct. (Weight: 3.0)
- `legal_name` (String): 0 nulls, 24 distinct. (Weight: 3.0)
- `preferred_name` (String): 0 nulls, 24 distinct. (Weight: 3.0)
- `work_email` (UK, String): 0 nulls, 24 distinct, format `@larkfieldbio.com`. (Weight: 3.0)
- `department` (String): 0 nulls, 12 distinct. (Weight: 1.0)
- `cost_center` (String): 0 nulls, 12 distinct. (Weight: 1.0)
- `manager_id` (FK, String): 5 nulls (top executives like CEO have no manager). (Weight: 3.0)
- `office_city` (String): 0 nulls, 19 distinct. (Weight: 3.0)
- `country` (String): 0 nulls, 10 distinct (ISO 2-letter codes). (Weight: 3.0)
- `employment_status` (String): 0 nulls, Active / Inactive. (Weight: 1.5)
- `start_date` (Date): 0 nulls, YYYY-MM-DD. (Weight: 3.0)
- `end_date` (Date): 23 nulls (Active employees have null end date). (Weight: 3.0)
- `title` (String): 0 nulls, 23 distinct. (Weight: 1.0)

### 2. `tmc_bookings.csv` (16 rows, 18 columns)
- `booking_id` (PK, String): 0 nulls, 16 distinct. (Weight: 3.0)
- `traveler_name` (String): 0 nulls, 16 distinct (some abbreviated like `A. Munoz`). (Weight: 3.0)
- `traveler_email` (String): 0 nulls, 16 distinct (includes legacy alias `ana.munoz@old-larkfield.com`). (Weight: 3.0)
- `traveler_employee_id` (FK, String): 4 nulls (requires email/name fallback matching). (Weight: 3.0)
- `booking_date` (Date): 0 nulls, YYYY-MM-DD. (Weight: 3.0)
- `trip_start_date` / `trip_end_date` (Date): 0 nulls, YYYY-MM-DD. (Weight: 3.0)
- `origin_airport` / `destination_airport` (FK, String): 0 nulls, 3-letter IATA codes. (Weight: 3.0)
- `destination_city` (String): 0 nulls, 14 distinct. (Weight: 3.0)
- `record_locator` (UK, String): 0 nulls, 16 distinct (e.g., `AUS4QP`). (Weight: 3.0)
- `source_channel` (String): Agent / OBT. (Weight: 1.5)
- `booking_status` (String): Exchanged / On hold / Ticketed. (Weight: 1.5)
- `itinerary_type` (String): Flight+hotel. (Weight: 1.0)
- `total_booked_amount_usd` (Numeric): USD float amounts. (Weight: 1.5)
- `currency` (String): USD. (Weight: 1.5)
- `trip_purpose` / `project_code` (String): Descriptive metadata. (Weight: 1.5 / 3.0)

### 3. `obt_searches.csv` (21 rows, 15 columns)
- `search_id` (PK, String): 0 nulls, 21 distinct. (Weight: 3.0)
- `search_timestamp` (Timestamp): YYYY-MM-DD HH:MM. (Weight: 3.0)
- `requester_name` / `requester_email` (String): 0 nulls. (Weight: 3.0)
- `origin_airport` / `destination_airport` (FK, String): IATA codes. (Weight: 3.0)
- `depart_date` / `return_date` (Date): YYYY-MM-DD. (Weight: 3.0)
- `lowest_airfare_usd` / `selected_airfare_usd` / `selected_hotel_rate_usd` (Numeric). (Weight: 1.5)
- `policy_status` (String): In policy / Exception. (Weight: 1.5)
- `result_count` (Integer). (Weight: 1.5)
- `action` (String): Booked / Abandoned / Agent booked / Held / Rebooked. (Weight: 1.5)
- `booking_reference` (FK, String): 6 nulls (unbooked searches where user abandoned intent). (Weight: 3.0)

### 4. `flight_segments.csv` (33 rows, 16 columns)
- `segment_id` (PK, String): 0 nulls. (Weight: 3.0)
- `booking_id` (FK, String): 0 nulls. (Weight: 3.0)
- `record_locator` (FK, String): 0 nulls. (Weight: 3.0)
- `traveler_name` (String): Abbreviated names. (Weight: 3.0)
- `depart_date` / `arrive_date` (Date): YYYY-MM-DD. (Weight: 3.0)
- `depart_time` / `arrive_time` (Time): HH:MM format (flagged as non-conforming to ISO date regex, which is expected for time-only fields). (Weight: 3.0)
- `depart_airport` / `arrive_airport` (FK, String): IATA codes. (Weight: 3.0)
- `carrier` / `flight_number` / `cabin` / `ticket_status` (String). (Weight: 1.5)
- `ticket_number` (String): 3 nulls. (Weight: 1.0)
- `fare_usd` (Numeric): Includes 0 for bundled/exchanged tickets. (Weight: 1.5)

### 5. `hotel_stays.csv` (18 rows, 12 columns)
- `stay_id` (PK, String): 0 nulls. (Weight: 3.0)
- `booking_id` (FK, String): 2 nulls (orphan hotel stays requiring heuristic matching). (Weight: 3.0)
- `traveler_name` (String): 0 nulls. (Weight: 3.0)
- `hotel_name` / `hotel_city` (String): 0 nulls. (Weight: 3.0)
- `check_in` / `check_out` (Date): YYYY-MM-DD. (Weight: 1.0)
- `nights` (Integer), `nightly_rate_usd` (Numeric), `taxes_fees_usd` (Numeric). (Weight: 1.5)
- `booking_status` (String): Confirmed. (Weight: 1.5)
- `source_channel` (String): Agent / Direct / OBT / TMC / HotelDirect. (Weight: 1.5)

### 6. `card_transactions.csv` (45 rows, 13 columns)
- `card_txn_id` (PK, String): 0 nulls. (Weight: 3.0)
- `employee_name_on_card` / `employee_email` (String): Uses alias domain `old-larkfield.com` for Ana Muñoz. (Weight: 3.0)
- `transaction_date` / `post_date` (Date): YYYY-MM-DD. (Weight: 3.0)
- `merchant_name` / `merchant_city` / `merchant_country` (String). (Weight: 3.0)
- `amount_usd` (Numeric): Includes negative amounts for refunds (e.g., `-1920`). (Weight: 1.5)
- `currency` (String): USD. (Weight: 1.5)
- `merchant_category` (String): Airfare, Lodging, Ground transport, Fees, etc. (Weight: 1.5)
- `card_last4` (String), `approval_code` (String). (Weight: 1.0 / 3.0)

### 7. `expense_reports.csv` (43 rows, 16 columns)
*Undocumented source file export:*
- `Entry ID` (PK, String): 0 nulls. (Weight: 3.0)
- `Report ID` (String): 0 nulls. (Weight: 3.0)
- `Employee Name` / `Employee Email` / `Employee Number` (String): Maps to `hr_employees`. (Weight: 3.0 / 1.0)
- `Txn Date` (Date): Formatted as `DD-Mon-YYYY` (e.g., `02-May-2025`), requiring custom parsing. (Weight: 3.0)
- `Vendor` / `Location City` / `Location Country` (String). (Weight: 1.0 / 3.0)
- `Amount (Reporting)` (Numeric), `Reporting Currency` (String). (Weight: 1.5)
- `Expense Type` (String): Airfare, Lodging, Ground transport, Guest travel, Fees, etc. (Weight: 1.0)
- `Approval Status` (String): Approved / Pending. (Weight: 1.5)
- `Receipt Description` (String): Free text with embedded receipt details. (Weight: 1.0)
- `Trip_Reference` (FK, String): 6 nulls (unreferenced expenses). (Weight: 3.0)
- `Comment` (String): 42 nulls (manager exception notes). (Weight: 1.0)

### 8. `airports.csv` (26 rows, 6 columns)
- `airport_code` (PK, String): 3-letter IATA code. (Weight: 3.0)
- `airport_name` / `city` / `country` (String). (Weight: 3.0)
- `latitude` / `longitude` (Numeric): Decimal degrees for Haversine distance calculations. (Weight: 1.5)

### 9. `emission_factors.csv` (23 rows, 6 columns)
- `activity` (String): `flight`, `rail`, `hotel`. (Weight: 1.0)
- `category` (String): `short_haul`, `long_haul`, country code, or `default`. (Weight: 1.5)
- `cabin` (String): 15 nulls (applicable only to flights). (Weight: 1.5)
- `unit` (String): `passenger_km` or `room_night`. (Weight: 1.0)
- `kgco2e_per_unit` (Numeric): Emission factor. (Weight: 1.0)
- `notes` (String): 18 nulls. (Weight: 1.0)

### 10. `hotel_rate_caps.csv` (16 rows, 2 columns)
- `city` (PK, String): City name. (Weight: 3.0)
- `max_nightly_rate_usd` (Numeric): Maximum allowable nightly rate. (Weight: 1.5)

### 11. `travel_policy_rules.csv` (7 rows, 3 columns)
- `rule_id` (PK, String): Rule code (e.g., `P01`). (Weight: 3.0)
- `rule_name` (String): Rule title. (Weight: 3.0)
- `description` (String): Rule policy description. (Weight: 1.0)

---

## Actionable Edge Cases for Review

1. **Date Format Divergence:** `expense_reports.csv` uses `DD-Mon-YYYY`, whereas all other files use `YYYY-MM-DD`. Staging models must normalize date parsing.
2. **Email Alias Discrepancy:** Ana Muñoz uses `ana.munoz@old-larkfield.com` on corporate card transactions, but `ana.munoz@larkfieldbio.com` in HR and TMC records. The staging layer must map email aliases to a canonical `employee_id`.
3. **Refund Transactions:** Card transactions include negative amounts (e.g., `-1920` for airfare refunds) that must be handled properly in trip spend aggregations.
4. **Orphaned Records:** 2 hotel stays lack `booking_id`, and 6 expense reports lack `Trip_Reference`. Heuristic date and employee matching will be necessary.
