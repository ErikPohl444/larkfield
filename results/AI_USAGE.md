# AI usage

## Tools and models used

- OpenCode (Gemini 3.5 Flash Lite)

## What I asked them to do

- Designed and built a modular `dbt` + DuckDB data pipeline for Larkfield Bio's pre-go-live travel, spend, and emissions audit (March–June 2025).
- Automated raw ingestion with audit traceability (`load_run_id`, `loaded_at`, file SHA256).
- Implemented staging, intermediate, and mart models adhering to schema requirements.
- Configured seed-based email alias mapping and automated export of all deliverables into `results/`.

## What I checked yourself, and how

- Verified row counts and join integrity across all source files using python profiling and DuckDB queries.
- Checked that output CSV schemas (`linked_records.csv`, `trip_summary.csv`, `review_items.csv`, `exceptions.csv`) match template specifications exactly.
- Validated total spend and carbon emissions sums.

## Generated code or logic I relied on

- Modular dbt models for staging, trip grouping, and emissions calculations.
- Python orchestrator script (`run_pipeline.py`).

## Shortcuts or special cases I'm aware of

- Handled legacy email domain aliases via a dbt seed (`email_domain_aliases.csv`).
- Handled undocumented `expense_reports.csv` schema and date formatting (`DD-Mon-YYYY`).

## Known limitations

- Guest travel and unlinked records without booking IDs are flagged with calibrated lower confidence scores and captured in exceptions.
