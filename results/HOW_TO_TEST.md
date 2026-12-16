# Human Review & Sanity-Check Guide (`HOW_TO_TEST.md`)

This playbook provides a practical step-by-step guide for engineering, finance, and Clarasight stakeholders to inspect, audit, and validate the multi-customer, multi-environment travel, spend, and emissions pipeline outputs in `~/repos/larkfield/results`.

---

## 1. Quick Verification & Execution

To run the pipeline from scratch across customers and environments (`dev`, `stage`, `prod`), run:
```bash
python run_pipeline.py --customer larkfield --env dev   # default
python run_pipeline.py --customer larkfield --env stage
python run_pipeline.py --customer larkfield --env prod
```

This single orchestrator command:
1. Syncs global customer metadata from `metadata/customers.csv`.
2. Ingests all 11 raw CSVs from `inbound/{customer}/` with payload SHA256 hashing and tenant traceability.
3. Runs `dbt seed`, `dbt run`, and `dbt test` against the environment and tenant-specific DuckDB database (`larkfield_{env}_{customer}.duckdb`).
4. Exports validated mart outputs and exception logs directly to `results/`.

---

## 2. Spot-Checking Deliverables

### A. `linked_records.csv`
- **What to check:** Verify that every transaction/record across all 6 operational systems (`tmc_bookings`, `flight_segments`, `hotel_stays`, `obt_searches`, `card_transactions`, `expense_reports`) is mapped to an `employee_id` and `trip_id`.
- **Sanity check:** 
  - External guests or unresolvable records correctly display `UNKNOWN` for `employee_id` (with calibrated confidence and clear rationales).
  - Unbooked searches or non-travel expenses correctly display `NO_TRIP` for `trip_id`.
  - Email aliases (e.g., `ana.munoz@old-larkfield.com`) are resolved via the `email_alias_conversion` seed.

### B. `trip_summary.csv`
- **What to check:** One row per active `trip_id` (March–June 2025 date scope).
- **Sanity check:**
  - Verify arithmetic: `total_kgco2e` equals `flight_kgco2e + hotel_kgco2e + rail_kgco2e`.
  - Verify spend is deduplicated against raw extracts (e.g., `Flight+hotel` package totals vs itemized lines).
  - Verify date boundaries fall within March–June 2025.

### C. `review_items.csv`
- **What to check:** Ranked list of finance review items and policy violations (`P01`–`P07`).
- **Sanity check:**
  - Ranked starting at `1` with severity (`High`, `Medium`, `Low`).
  - `related_record_ids` uses semicolon-separated `source:record_id` formatting.
  - Recommended actions provide clear remediation steps for Finance and IT.

### D. `exceptions.csv`
- **What to check:** Row-level rejection/exception tracking log.
- **Sanity check:**
  - Contains `source_file`, `row_number`, `record_id`, `exception_type`, `rejection_reason`, `customer_id`, `run_id`, `loaded_at`, and `env`.
  - Verifiable against source files in `inbound/{customer}/`.

### E. `finance_note.md`
- **What to check:** One-page plain-English executive memo to Controller Omar Saleh.
- **Sanity check:** Matches total spend and emissions figures computed in `trip_summary.csv`.

---

## 3. Automated Data Quality Tests (`dbt test`)
Run `dbt test` to execute built-in assertions (`unique`, `not_null`, `relationships`):
```bash
cd dbt_larkfield
dbt test --target dev
```
All schema and business invariant tests pass successfully.
