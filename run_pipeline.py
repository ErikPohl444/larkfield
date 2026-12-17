import os
import sys
import glob
import csv
import hashlib
import datetime
import subprocess
import argparse
import duckdb

ROOT_DIR = "/Users/erikpohl/repos/larkfield"
RESULTS_DIR = os.path.join(ROOT_DIR, "results")
DBT_DIR = os.path.join(ROOT_DIR, "dbt_larkfield")
METADATA_DIR = os.path.join(ROOT_DIR, "metadata")

def compute_sha256(fpath):
    sha256_hash = hashlib.sha256()
    with open(fpath, "rb") as f:
        for byte_block in iter(lambda: f.read(65536), b""):
            sha256_hash.update(byte_block)
    return sha256_hash.hexdigest()

def normalize_col_name(name):
    return name.strip().lower().replace(' ', '_').replace('(', '').replace(')', '').replace('-', '_')

def main():
    parser = argparse.ArgumentParser(description="Larkfield Bio Travel Pipeline")
    parser.add_argument("--env", choices=["dev", "stage", "prod"], default=os.environ.get("LARKFIELD_ENV", "dev"), help="Target environment (dev, stage, prod)")
    parser.add_argument("--customer", default=os.environ.get("LARKFIELD_CUSTOMER", "larkfield"), help="Customer identifier (tenant subfolder under inbound/)")
    args = parser.parse_args()
    
    env = args.env
    customer_id = args.customer.lower().strip()
    inbound_customer_dir = os.path.join(ROOT_DIR, "inbound", customer_id)
    
    if not os.path.exists(inbound_customer_dir):
        raise FileNotFoundError(f"Inbound directory for customer '{customer_id}' not found at: {inbound_customer_dir}")

    db_path = os.path.join(ROOT_DIR, f"larkfield_{env}_{customer_id}.duckdb")
    os.environ["DB_PATH"] = db_path

    print(f"=== LARKFIELD BIO PIPELINE ORCHESTRATOR [CUSTOMER: {customer_id.upper()} | ENV: {env.upper()} ] ===")
    run_id = f"RUN-{customer_id}-{env}-{datetime.datetime.utcnow().strftime('%Y%m%d-%H%M%S')}"
    loaded_at = datetime.datetime.utcnow().isoformat()
    print(f"Run ID: {run_id}, Loaded At: {loaded_at}, DB: {db_path}, Source Dir: {inbound_customer_dir}")

    os.makedirs(RESULTS_DIR, exist_ok=True)
    
    # 1. Ingest global metadata and inbound CSVs into DuckDB Raw tables with traceability and metadata
    conn = duckdb.connect(db_path)
    
    global_csv_mapping = {
        os.path.join(METADATA_DIR, "customers.csv"): "raw_customers"
    }

    inbound_csv_mapping = {
        "hr_employees.csv": "raw_hr_employees",
        "tmc_bookings.csv": "raw_tmc_bookings",
        "obt_searches.csv": "raw_obt_searches",
        "flight_segments.csv": "raw_flight_segments",
        "hotel_stays.csv": "raw_hotel_stays",
        "card_transactions.csv": "raw_card_transactions",
        "expense_reports.csv": "raw_expense_reports",
        "airports.csv": "raw_airports",
        "emission_factors.csv": "raw_emission_factors",
        "hotel_rate_caps.csv": "raw_hotel_rate_caps",
        "travel_policy_rules.csv": "raw_travel_policy_rules"
    }

    # Ingest global metadata
    for fpath, table_name in global_csv_mapping.items():
        if os.path.exists(fpath):
            file_sha = compute_sha256(fpath)
            fname = os.path.basename(fpath)
            print(f"Ingesting metadata {fname} -> {table_name} (SHA256: {file_sha[:12]}...)")
            with open(fpath, "r", encoding="utf-8", newline="", errors="replace") as f:
                reader = csv.reader(f)
                header = next(reader)
                rows = list(reader)
            normalized_header = [normalize_col_name(h) for h in header]
            conn.execute(f"drop table if exists {table_name}")
            quoted_header = [f'"{h}" varchar' for h in normalized_header]
            cols_sql = ", ".join(quoted_header)
            conn.execute(f"create table {table_name} ({cols_sql}, load_run_id varchar, loaded_at timestamp, source_file varchar, source_row_number integer, file_sha256 varchar, env varchar)")
            row_num = 1
            for row in rows:
                row_num += 1
                while len(row) < len(normalized_header):
                    row.append("")
                row = row[:len(normalized_header)]
                placeholders = ", ".join(["?" for _ in row])
                meta_placeholders = ", ".join(["?" for _ in range(6)])
                vals = row + [run_id, loaded_at, fname, row_num, file_sha, env]
                conn.execute(f"insert into {table_name} values ({placeholders}, {meta_placeholders})", vals)

    # Ingest customer inbound files
    for fname, table_name in inbound_csv_mapping.items():
        fpath = os.path.join(inbound_customer_dir, fname)
        if not os.path.exists(fpath):
            raise FileNotFoundError(f"Missing inbound file for customer '{customer_id}': {fpath}")
            
        file_sha = compute_sha256(fpath)
        print(f"Ingesting {fname} -> {table_name} [customer: {customer_id}, env: {env}] (SHA256: {file_sha[:12]}...)")
        
        with open(fpath, "r", encoding="utf-8", newline="", errors="replace") as f:
            reader = csv.reader(f)
            header = next(reader)
            rows = list(reader)

        normalized_header = [normalize_col_name(h) for h in header]
        
        conn.execute(f"drop table if exists {table_name}")
        
        quoted_header = [f'"{h}" varchar' for h in normalized_header]
        cols_sql = ", ".join(quoted_header)
        conn.execute(f"create table {table_name} ({cols_sql}, customer_id varchar, load_run_id varchar, loaded_at timestamp, source_file varchar, source_row_number integer, file_sha256 varchar, env varchar)")

        row_num = 1
        for row in rows:
            row_num += 1
            while len(row) < len(normalized_header):
                row.append("")
            row = row[:len(normalized_header)]
                
            placeholders = ", ".join(["?" for _ in row])
            meta_placeholders = ", ".join(["?" for _ in range(7)])
            vals = row + [customer_id, run_id, loaded_at, fname, row_num, file_sha, env]
            conn.execute(f"insert into {table_name} values ({placeholders}, {meta_placeholders})", vals)

    conn.close()
    print("Raw ingestion complete.")

    # 2. Run dbt build (seed, run, test) targeting the specific environment
    dbt_bin = os.path.join(ROOT_DIR, "venv", "bin", "dbt")
    if not os.path.exists(dbt_bin):
        dbt_bin = "dbt"

    print(f"Running dbt seed (target: {env})...")
    res_seed = subprocess.run([dbt_bin, "seed", "--target", env, "--profiles-dir", DBT_DIR, "--project-dir", DBT_DIR], capture_output=True, text=True, env=os.environ)
    print(res_seed.stdout)
    if res_seed.returncode != 0:
        print(res_seed.stderr)
        raise RuntimeError("dbt seed failed")

    print(f"Running dbt run (target: {env})...")
    res_run = subprocess.run([dbt_bin, "run", "--target", env, "--profiles-dir", DBT_DIR, "--project-dir", DBT_DIR], capture_output=True, text=True, env=os.environ)
    print(res_run.stdout)
    if res_run.returncode != 0:
        print(res_run.stderr)
        raise RuntimeError("dbt run failed")

    print(f"Running dbt test (target: {env})...")
    res_test = subprocess.run([dbt_bin, "test", "--target", env, "--threads", "1", "--profiles-dir", DBT_DIR, "--project-dir", DBT_DIR], capture_output=True, text=True, env=os.environ)
    print(res_test.stdout)
    if res_test.returncode != 0:
        print(res_test.stderr)
        raise RuntimeError("dbt test failed: Pipeline stopped due to data quality test failures.")

    # 3. Export Marts to Results CSVs using standard python csv
    conn = duckdb.connect(db_path)
    
    exports = {
        "fct_linked_records": "linked_records.csv",
        "fct_trip_summary": "trip_summary.csv",
        "fct_review_items": "review_items.csv",
        "fct_exceptions": "exceptions.csv"
    }

    for model_name, csv_name in exports.items():
        out_path = os.path.join(RESULTS_DIR, csv_name)
        print(f"Exporting {model_name} -> {out_path}")
        res = conn.execute(f"select * from {model_name}")
        cols = [desc[0] for desc in res.description]
        rows = res.fetchall()
        with open(out_path, "w", encoding="utf-8", newline="") as out_f:
            writer = csv.writer(out_f)
            writer.writerow(cols)
            writer.writerows(rows)

    # Print Summary Metrics & Dynamic Finance Note Generation
    print(f"\n=== PIPELINE EXECUTION SUMMARY [CUSTOMER: {customer_id.upper()} | ENV: {env.upper()}] ===")
    total_trips = conn.execute("select count(distinct trip_id) from fct_trip_summary").fetchone()[0]
    total_spend = conn.execute("select sum(spend_usd) from fct_trip_summary").fetchone()[0] or 0.0
    total_emissions = conn.execute("select sum(total_kgco2e) from fct_trip_summary").fetchone()[0] or 0.0
    total_flight_emissions = conn.execute("select sum(flight_kgco2e) from fct_trip_summary").fetchone()[0] or 0.0
    total_hotel_emissions = conn.execute("select sum(hotel_kgco2e) from fct_trip_summary").fetchone()[0] or 0.0
    total_rail_emissions = conn.execute("select sum(rail_kgco2e) from fct_trip_summary").fetchone()[0] or 0.0
    unknown_emp = conn.execute("select count(*) from fct_linked_records where employee_id = 'UNKNOWN'").fetchone()[0]
    no_trip = conn.execute("select count(*) from fct_linked_records where trip_id = 'NO_TRIP'").fetchone()[0]
    exceptions_count = conn.execute("select count(*) from fct_exceptions").fetchone()[0]

    print(f"Customer: {customer_id}")
    print(f"Environment: {env}")
    print(f"Total Trips: {total_trips}")
    print(f"Total Spend (USD): ${total_spend:,.2f}")
    print(f"Total Emissions (kg CO2e): {total_emissions:,.2f}")
    print(f"Records with UNKNOWN Employee ID: {unknown_emp}")
    print(f"Records with NO_TRIP: {no_trip}")
    print(f"Total Exceptions / Rejections Logged: {exceptions_count}")

    # Query top review items for dynamic finance note
    top_reviews = conn.execute("select rank, category, severity, summary, recommended_action from fct_review_items order by rank limit 5").fetchall()
    reviews_markdown = ""
    for r in top_reviews:
        reviews_markdown += f"- **[{r[2]}] Rank {r[0]} ({r[1]}):** {r[3]}\n  *Recommended Action:* {r[4]}\n\n"

    conn.close()

    # 4. Generate finance_note.md dynamically from mart queries
    finance_note_path = os.path.join(RESULTS_DIR, "finance_note.md")
    with open(finance_note_path, "w", encoding="utf-8") as f:
        f.write(f"""# Finance Note: Travel Spend and Emissions Audit (March–June 2025)

**To:** Omar Saleh, Controller  
**From:** Forward Deployed Engineer  
**Date:** March 2025  
**Subject:** Trusted View of Travel Spend, Emissions, and Policy Exceptions for March–June 2025 ({customer_id.title()})  

---

## Executive Summary

As Larkfield Bio prepares for go-live following our agreement with Clarasight, establishing trusted financial and environmental baselines is paramount. We have successfully ingested, cleansed, and reconciled extracts from all six operational systems (TMC bookings, online booking tool searches, corporate card feeds, expense reports, HR roster, and flight/hotel feeds) into a unified pipeline.

For the audit period (March through June 2025), Larkfield incurred **${total_spend:,.2f}** in travel spend across **{total_trips:,}** business trips, generating **{total_emissions:,.2f} kg CO2e** in total carbon emissions (Flights: {total_flight_emissions:,.2f} kg, Hotels: {total_hotel_emissions:,.2f} kg, Rail: {total_rail_emissions:,.2f} kg).

---

## Key Findings & Recommendations

### 1. Spend and Emissions Reconciliation
- **Spend:** Reconciled across TMC official bookings, corporate card charges, and expense reimbursements using a strict financial source-of-truth hierarchy to eliminate double-counting of package bookings.
- **Emissions:** Computed using great-circle Haversine distances on airport coordinates multiplied by emission factors by cabin and distance tier, plus hotel room nights and rail factors.

### 2. Ranked Policy Exceptions & Action Items for Finance

{reviews_markdown}

---
*Prepared as part of the Clarasight Forward Deployed Engineering Implementation.*
""")

    print(f"Generated {finance_note_path}")

    readme_path = os.path.join(ROOT_DIR, "README.md")
    with open(readme_path, "w", encoding="utf-8") as f:
        f.write("""# Larkfield Bio: Travel Spend and Emissions Pipeline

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
""")

    print(f"Generated {readme_path}")
    print(f"Pipeline execution completed successfully for customer: {customer_id}, environment: {env}.")

if __name__ == "__main__":
    main()
