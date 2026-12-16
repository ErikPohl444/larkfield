# Codebase Walkthrough (`WALKTHROUGH.md`)

This document provides a comprehensive walkthrough of every component in the `larkfield` repository, detailing its purpose, architecture, hierarchical entity resolution, financial spend source-of-truth reconciliation, global customer metadata registry, multi-tenant inbound design, environment wiring, and instructions for execution.

---

## 1. Repository Directory Structure

```text
larkfield/
├── metadata/                     # Global metadata catalog
│   └── customers.csv             # Global customer tenant configuration registry
├── inbound/                      # Multi-customer tenant inbound subfolders
│   └── larkfield/                # Larkfield Bio raw CSV extracts (6 systems + reference tables)
├── results/                      # Final case study deliverables and guides
│   ├── linked_records.csv
│   ├── trip_summary.csv
│   ├── review_items.csv
│   ├── exceptions.csv
│   ├── finance_note.md
│   ├── AI_USAGE.md
│   ├── nonconforming_columnwidth.csv
│   └── HOW_TO_TEST.md
├── data_shape/                   # Profiling scripts, ERD.md, and profiling JSON reports
├── dbt_larkfield/                # dbt project directory
│   ├── dbt_project.yml
│   ├── profiles.yml              # Three-environment DuckDB targets (dev, stage, prod)
│   ├── seeds/
│   │   └── email_alias_conversion.csv # Standard seed conversion table for email aliases
│   ├── models/
│   │   ├── staging/              # Cleaned and typed source views (with NULLIF empty string sanitization)
│   │   ├── intermediate/         # Hierarchical entity resolution, trip grouping, and emissions calculation
│   │   └── marts/                # Final deliverables (linked records, summary, review items, exceptions)
└── run_pipeline.py               # Thin Python orchestrator CLI with multi-tenant and multi-env support
```

---

## 2. Component Reference

### A. Orchestration & Runner (`run_pipeline.py`)
- **What it does:** Acts as the thin Python orchestrator supporting multi-tenant customer separation (`--customer larkfield`), global metadata syncing from `metadata/customers.csv` to dbt seeds, and environment targets (`--env dev|stage|prod`). It reads from `inbound/{customer}/`, computes SHA256 hashes, ingests raw tables with tenant and environment traceability (`customer_id`, `load_run_id`, `loaded_at`, `source_file`, `source_row_number`, `file_sha256`, `env`), executes `dbt seed`, `dbt run`, and `dbt test`, exports query results to `results/`, and generates executive summaries and documentation.
- **How it does it:** Uses standard library `duckdb`, `subprocess`, `hashlib`, `shutil`, and `csv`.

### B. Global Metadata & Seeds (`metadata/` & `dbt_larkfield/seeds/`)
- **`metadata/customers.csv`:** Global customer tenant configuration registry (`customer_id`, `customer_name`, `home_currency`, `default_policy_set`, `status`) synced into dbt seeds at runtime.
- **`dbt_larkfield/seeds/email_alias_conversion.csv`:** Standard conversion table mapping legacy or abbreviated email aliases (e.g., `ana.munoz@old-larkfield.com`, `ananya.i@larkfieldbio.com`) to canonical `work_email` records without hardcoding.

### C. Staging Layer (`dbt_larkfield/models/staging/`)
- **What it does:** Cleans, casts, and normalizes raw tables into typed views, explicitly sanitizing empty strings to `NULL` (`NULLIF(trim(col), '')`) and attaching `customer_id`, traceability, and environment metadata.
- **Key Files:** `stg_hr_employees.sql`, `stg_tmc_bookings.sql`, `stg_obt_searches.sql`, `stg_flight_segments.sql`, `stg_hotel_stays.sql`, `stg_card_transactions.sql`, `stg_expense_reports.sql`, `stg_airports.sql`, `stg_emission_factors.sql`, `stg_hotel_rate_caps.sql`, `stg_travel_policy_rules.sql`, and `schema.yml`.

### D. Intermediate & Marts Layer (`dbt_larkfield/models/intermediate/` & `marts/`)
- **What it does:** Implements **Hierarchical Entity Resolution** (downstream flight segments and hotel stays inherit employee IDs and trip context directly from parent TMC bookings via `record_locator` or `booking_id`), computes emissions, and enforces a strict **Financial Source-of-Truth Hierarchy** (prioritizing approved expense claims and corporate card charges over itemized flight/hotel records to eliminate package double-counting).
- **Key Files:** `int_trip_grouping.sql`, `int_emissions_calculation.sql`, `fct_trip_summary.sql`, `fct_linked_records.sql`, `fct_review_items.sql`, `fct_exceptions.sql`.

---

## 3. How to Run Across Customers and Environments

1. **Default (`--customer larkfield --env dev`):**
   ```bash
   python run_pipeline.py
   ```
2. **Specify Customer and Environment:**
   ```bash
   python run_pipeline.py --customer larkfield --env stage
   python run_pipeline.py --customer larkfield --env prod
   ```
