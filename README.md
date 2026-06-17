# Vehicle Data Matching (dbt + Athena)

A dbt project that matches UK vehicle records across three industry data sources — DVLA registrations, SMMT specifications, and Thatcham insurance group data — using a weighted scoring algorithm to find the best ABI code match for each vehicle.

This is the kind of problem every UK motor insurer faces: given a vehicle registration (VRM), determine the correct Thatcham insurance group. The data rarely joins cleanly on a single key, so we use fuzzy multi-attribute matching.

## How the Scoring Works

Each vehicle from DVLA/SMMT is cross-joined against Thatcham records of the same make, then scored across 7 dimensions:

| Attribute     | Max Score | Logic |
|---------------|-----------|-------|
| Date range    | 15        | Manufacture year within Thatcham's start/end year range |
| Engine CC     | 15        | Exact match = 15, within 4cc = 8, within 49cc = 4 |
| BHP           | 8         | Exact = 8, within 1% = 7, within 5% = 6, within 10% = 5 |
| Body style    | 5         | Partial string match (LIKE) |
| Fuel type     | 5         | Exact match |
| Doors         | 5         | Exact match |
| Transmission  | 5         | Exact match |

**Maximum possible score: 58**

The best match per VRM (highest total_score) becomes the final `fct_vehicle_matches` row.

## Architecture

```
┌─────────┐  ┌────────┐  ┌──────────┐
│  DVLA   │  │  SMMT  │  │ Thatcham │    S3 (CSV)
└────┬────┘  └───┬────┘  └────┬─────┘
     │           │             │
     ▼           ▼             ▼
 stg_dvla    stg_smmt    stg_thatcham     dbt views (type casting)
     │           │             │
     └─────┬─────┘             │
           ▼                   │
  int_dvla_smmt_combined       │           Enrich DVLA with SMMT specs
           │                   │
           └─────────┬─────────┘
                     ▼
           int_scored_matches              Cross-join + scoring
                     │
                     ▼
           fct_vehicle_matches             Best match per VRM
```

## Tech Stack

- dbt-core with dbt-athena adapter
- AWS Athena (Iceberg tables)
- AWS S3 (source CSVs in landing zone)
- AWS Glue Data Catalog

## Running It

```bash
cd dbt
dbt deps
dbt run --full-refresh   # First run creates Iceberg tables
dbt run                  # Subsequent runs
```

## Key dbt Patterns Used

- **Source definitions** with freshness checks
- **Intermediate models** to break complex logic into testable steps
- **Iceberg table materialisation** for ACID writes on Athena
- **Window functions** (ROW_NUMBER) for best-match selection
- **Cross join with filter** — deliberate pattern for scoring scenarios where no clean join key exists
