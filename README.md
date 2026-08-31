# Nepal Floods & Climate Trend Analysis (SQL Project)

Analyzes whether Nepal's flood/landslide/GLOF disaster history correlates
with global climate trends, and quantifies the Aug 2026 Langtang glacier
collapse flood against historical events.

## Data sources
- `data/owid-co2-data.csv` — full OWID CO2/GHG dataset, public GitHub raw
  (no auth), ~50k rows, all countries/years.
- `data/climate_filtered.csv` — filtered to Nepal, India, China, Bangladesh,
  Pakistan, Bhutan, Sri Lanka, World, Asia, EU27, US, 1960+.
- `data/nepal_disaster_events.csv` — 11 hand-compiled Nepal flood/landslide/
  GLOF events, 1978–2026, sourced from Wikipedia, USGS, CARE, CNN, Nepal DRR
  Portal, and Arcos Gonzalez et al. 2015 (academic paper citing EM-DAT).
  **Note**: EM-DAT bulk export requires a free account login — not
  automated here. If you want the fuller historical record, register at
  https://www.emdat.be and export Nepal flood/landslide events to extend
  `stg_disasters_raw`.

## Stack
SQLite (via Python's built-in `sqlite3` module — no server, no install).
All actual data work is plain SQL in `sql/*.sql`; Python is only used to
load CSVs into staging tables and execute the `.sql` files.

## Run it
```bash
python3 -c "
import sqlite3
conn = sqlite3.connect('nepal_flood_climate.db')
cur = conn.cursor()
for f in ['sql/01_schema.sql','sql/03_transform.sql','sql/07_reporting_views.sql']:
    cur.executescript(open(f).read())
conn.commit()
"
```
Then run any query in `sql/04_*.sql`, `05_*.sql`, `06_*.sql` against
`nepal_flood_climate.db`.

## Structure
```
nepal-flood-climate-sql/
├── data/
│   ├── owid-co2-data.csv          # raw full OWID download
│   ├── climate_filtered.csv       # filtered subset actually loaded
│   └── nepal_disaster_events.csv  # hand-compiled disaster events
├── sql/
│   ├── 01_schema.sql              # DDL: staging + star schema
│   ├── 03_transform.sql           # staging -> dim/fact
│   ├── 04_disaster_trends.sql     # frequency, ranking, running totals
│   ├── 05_climate_correlation.sql # join climate to disasters by year/decade
│   ├── 06_2026_event_deep_dive.sql# 2024 vs 2025 vs 2026 comparison
│   └── 07_reporting_views.sql     # reusable views
├── nepal_flood_climate.db         # built SQLite database
├── findings.md                    # answers with actual numbers
└── README.md
```

## Key finding
The Aug 2026 Langtang glacier-collapse flood accounts for 75.9% of all
recorded deaths across every Nepal flood/landslide/GLOF event in this
dataset (1978–2026) — and was triggered by glacier failure, not monsoon
rain, meaning the region's monsoon-tuned early warning systems weren't
built to catch it. Full write-up in `findings.md`.
