# Larkfield Bio: Travel Spend and Emissions Pipeline

A modular, idempotent dbt + DuckDB data pipeline for Larkfield Bio's pre-go-live travel, spend, and emissions audit (March–June 2025).

## Architecture & Stack

- **Orchestration:** Python (`run_pipeline.py`) with global customer metadata registry (`metadata/customers.csv`), multi-customer subfolders (`inbound/{customer}/`), and 3-environment support (`dev`, `stage`, `prod`).
- **Transformation & Modeling:** `dbt` (Data Build Tool) with `dbt-duckdb`
- **Database:** Local embedded DuckDB (`larkfield_{env}_{customer}.duckdb`)
- **Data Quality:** Built-in `dbt` schema tests (`unique`, `not_null`, `relationships`) and strict fail-fast execution (`exceptions.csv`).

## How to Run

1. Ensure Python 3.12+ and virtual environment are set up.
2. Run the single orchestrator command (defaults to customer `larkfield`, environment `dev`):
   ```bash
   python run_pipeline.py
   # Or specify customer and environment:
   python run_pipeline.py --customer larkfield --env dev
   python run_pipeline.py --customer larkfield --env stage
   python run_pipeline.py --customer larkfield --env prod
   ```

This command ingests global customer metadata from `metadata/customers.csv`, ingests inbound customer CSVs from `inbound/{customer}/` with full traceability, builds dbt staging, intermediate, and mart models, runs data tests (failing loudly on assertion failures), and exports all required deliverables directly into `results/`.

## Deliverables in `results/`

- `linked_records.csv`: Source-to-trip and employee linkages with confidence scores and rationales.
- `trip_summary.csv`: Trip-level spend and carbon emissions (`flight_kgco2e`, `hotel_kgco2e`, `rail_kgco2e`, `total_kgco2e`).
- `review_items.csv`: Ranked finance review items and policy violations.
- `exceptions.csv`: Row-level exception and rejection tracking log (including `customer_id` and `env`).
- `finance_note.md`: Plain-English memo to Controller Omar Saleh (dynamically generated from mart queries).
- `HOW_TO_TEST.md`: Human review and sanity-check playbook.
- `WALKTHROUGH.md`: Complete codebase walkthrough.
