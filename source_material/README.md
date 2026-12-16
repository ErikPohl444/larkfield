# Larkfield Bio: travel spend and emissions

## The situation

Larkfield Bio has just signed with Clarasight, and you're the Forward Deployed Engineer on the implementation. Before go live, Omar Saleh, their Controller, wants numbers his team can trust: what Larkfield spent on travel between March and June 2025, what that travel emitted, and which trips need a closer look.

Larkfield has sent extracts from six systems:

- the **TMC** (their travel agency)
- the **booking tool** employees use to search for and book travel
- the **corporate card** feed
- the **expense tool**
- **HR**
- **flight and hotel** feeds

Your job is to build a small pipeline that turns these extracts into one trusted view of trips, spend and emissions, then explain the result to Omar.

## Timebox

Spend no more than **2 hours**. There's more here than anyone can finish in that time, so partial work is fine.

## What the pipeline should produce

1. **Who travelled?** Resolve each record to an employee in the HR file.
2. **Which records belong together?** Group records into trips.
3. **What did each trip cost and emit?**
4. **What needs a closer look?** Rank the issues Larkfield's Finance team should review.

All amounts are in USD. Emissions use the factors in `data/emission_factors.csv`. Measure distances as great circle distance (haversine, earth radius 6,371 km). Report emissions in kg CO2e. The factors are simplified for this exercise and aren't Clarasight's methodology.

## How we'd like it built

- **One command** runs the whole pipeline, from the files in `data/` to your outputs. Put the command in a short README.
- **Safe to rerun.** Larkfield will send new files every month.
- **Checks** that would catch a bad file or a bad run.
- **Any tools you like.** Explore in a notebook if you want, but the outputs must come from the pipeline.
- **No hardcoded answers.** Don't hardcode record IDs or names to get a result. If you had to special case something to finish in time, say so.

## What to submit

A folder or zip containing the following.

### 1. Code and README

How to run it, what it needs installed, and the main assumptions you made.

### 2. `linked_records.csv`

| column | description |
|---|---|
| `source` | One of `tmc_bookings`, `flight_segments`, `hotel_stays`, `obt_searches`, `card_transactions`, `expense_reports` |
| `record_id` | The record's ID in its source file |
| `employee_id` | HR employee ID, or `UNKNOWN` |
| `trip_id` | Your own trip ID, or `NO_TRIP` for records that aren't part of a trip |
| `confidence` | 0.0 to 1.0 |
| `rationale` | Short evidence note |

### 3. `trip_summary.csv`

One row per trip, using the same trip IDs as `linked_records.csv`.

| column | description |
|---|---|
| `trip_id` | Your trip ID |
| `employee_id` | HR employee ID, or `UNKNOWN` |
| `traveler_name` | Name as you'd show it to Finance |
| `start_date`, `end_date` | YYYY-MM-DD |
| `origin`, `destination` | Airport code or city |
| `spend_usd` | Spend for the trip |
| `flight_kgco2e`, `hotel_kgco2e`, `rail_kgco2e` | Emissions by type |
| `total_kgco2e` | Sum of the three |
| `notes` | Anything Finance should know about the trip |

### 4. `review_items.csv`

| column | description |
|---|---|
| `rank` | 1 is most important |
| `category` | Your own issue type |
| `severity` | `High`, `Medium` or `Low` |
| `related_record_ids` | Semicolon separated, each in `source:record_id` form |
| `summary` | What you found |
| `recommended_action` | What Finance should do next |
| `confidence` | 0.0 to 1.0 |

### 5. `finance_note.md`

One page, written to Omar Saleh, explaining the results and anything his team needs to act on. Plain language, no code. We'll ask you to walk us through it in the follow up session.

### 6. `AI_USAGE.md`

AI tools are allowed. Tell us which tools you used, what you asked them to do, and what you checked yourself. A template is in `submission_templates/`.

## Data files

Everything is in `data/`. Columns are listed in `data_dictionary.md`.

| file | what it is |
|---|---|
| `hr_employees.csv` | Employee roster |
| `tmc_bookings.csv` | TMC bookings |
| `obt_searches.csv` | Booking tool searches and booking attempts |
| `flight_segments.csv` | Flight segments |
| `hotel_stays.csv` | Hotel reservations and stays |
| `card_transactions.csv` | Corporate card transactions |
| `expense_reports.csv` | Expense lines, exactly as Larkfield's expense tool exported them |
| `airports.csv` | Airport lookup with coordinates |
| `emission_factors.csv` | Emission factors for this exercise |
| `travel_policy_rules.csv` | Larkfield's travel policy |
| `hotel_rate_caps.csv` | Nightly hotel rate caps by city |
