# Codebase Walkthrough (`WALKTHROUGH.md`)

This document provides a comprehensive walkthrough of every component in the `larkfield` repository, detailing its purpose, architecture, key logic, and instructions for execution across environments (`dev`, `stage`, `prod`).

---

## 1. Repository Directory Structure

```text
larkfield/
├── inbound/                      # Raw CSV extracts from 6 source systems + reference tables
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
│   │   ├── staging/              # Cleaned and typed source views
│   │   ├── intermediate/         # Entity resolution, trip grouping, and emissions calculation
│   │   └── marts/                # Final deliverables (linked records, trip summary, review items, exceptions)
└── run_pipeline.py               # Thin Python orchestrator script
```

---

## 2. Component Reference

### A. Orchestration & Runner (`run_pipeline.py`)
- **What it does:** Acts as the thin Python orchestrator. It parses CLI flags (`--env dev|stage|prod`), connects to the environment-specific DuckDB database (`larkfield_{env}.duckdb`), computes SHA256 hashes of inbound CSVs, ingests raw tables with traceability metadata (`load_run_id`, `loaded_at`, `source_file`, `source_row_number`, `file_sha256`, `env`), executes `dbt seed`, `dbt run`, and `dbt test`, exports query results to `results/`, and generates executive summaries and documentation.
- **How it does it:** Uses standard library `duckdb`, `subprocess`, `hashlib`, and `csv`.

### B. Seed Conversion Table (`dbt_larkfield/seeds/email_alias_conversion.csv`)
- **What it does:** Standard conversion table mapping legacy or abbreviated email aliases (e.g., `ana.munoz@old-larkfield.com`, `ananya.i@larkfieldbio.com`) to canonical `work_email` records.
- **How it does it:** Loaded into DuckDB as a dbt seed table and joined in staging models (`stg_tmc_bookings`, `stg_card_transactions`, `stg_expense_reports`, `stg_obt_searches`) to ensure zero in-code hardcoding.

### C. Staging Layer (`dbt_larkfield/models/staging/`)
- **What it does:** Cleans, casts, and normalizes raw tables into typed views, attaching traceability and environment metadata.
- **Key Files:** `stg_hr_employees.sql`, `stg_tmc_bookings.sql`, `stg_obt_searches.sql`, `stg_flight_segments.sql`, `stg_hotel_stays.sql`, `stg_card_transactions.sql`, `stg_expense_reports.sql`, `stg_airports.sql`, `stg_emission_factors.sql`, `stg_hotel_rate_caps.sql`, `stg_travel_policy_rules.sql`, and `schema.yml`.

### D. Intermediate Layer (`dbt_larkfield/models/intermediate/`)
- **What it does:** Handles entity resolution across employee rosters, groups transactional records into logical trips (`TRP-001` to `TRP-n` or `NO_TRIP`), computes great-circle Haversine distances and carbon emissions (`flight_kgco2e`, `hotel_kgco2e`, `rail_kgco2e`), and audits travel policy rules (`P01`–`P07`).
- **Key Files:** `int_entity_resolution.sql`, `int_trip_grouping.sql`, `int_emissions_calculation.sql`.

### E. Marts Layer (`dbt_larkfield/models/marts/`)
- **What it does:** Produces the exact final delivery tables required by the case study contract.
- **Key Files:**
  - `fct_linked_records.sql` -> `results/linked_records.csv`
  - `fct_trip_summary.sql` -> `results/trip_summary.csv`
  - `fct_review_items.sql` -> `results/review_items.csv`
  - `fct_exceptions.sql` -> `results/exceptions.csv`

---

## 3. How to Run Across Environments

1. **Default (`dev`):**
   ```bash
   python run_pipeline.py
   ```
2. **Stage:**
   ```bash
   python run_pipeline.py --env stage
   ```
3. **Prod:**
   ```bash
   python run_pipeline.py --env prod
   ```
