# Boston 311 Service Request Analysis

![dbt parse](https://github.com/Abhijit1407/boston-311-service-analysis/actions/workflows/dbt-parse.yml/badge.svg)

Analysis of 246,271 Boston 311 service requests (2025) to identify geographic, departmental, and seasonal patterns that can improve response times and resource allocation across the city. The project has two parts: the original exploratory analysis (Databricks/PySpark and Power BI) and a warehouse pipeline (Snowflake and dbt) that rebuilds the department metrics with tests.

## Key Findings

- **Geographic clustering:** Dorchester (31,010 requests) and Roxbury (22,521 requests, including 3,238 needle pickups) are the two highest-demand neighborhoods; the top 10 neighborhoods account for 69.8% of total volume.
- **Department performance disparity:** PWDx resolves 88.1% of requests on time (1.6-day average); BTDT resolves only 32.7% on time (9.9-day average) despite comparable scale.
- **Seasonal demand:** Request volume rises 48.8% from January to September, with Tuesdays consistently the highest-volume day.
- **Digital adoption:** 85.83% of requests are now submitted digitally, versus 12.8% by phone.

The department metrics, row count and on-time rates were reproduced independently in the dbt pipeline below. The geographic, seasonal and channel findings come from the original notebook.

## Tech Stack

- **Databricks / PySpark:** data processing, calculated fields, aggregation (original analysis)
- **Power BI:** interactive dashboard (KPI cards, trend lines, scatter plots, cross-filtering slicers)
- **Python (Jupyter):** exploratory analysis
- **Snowflake + dbt Core:** raw, staging and mart layers with automated tests
- **GitHub Actions:** `dbt parse` check on every push

## Pipeline (Snowflake and dbt)

```mermaid
flowchart LR
  A[Boston 311 CSV] --> B[Snowflake RAW: all columns text]
  B --> C[dbt staging view: typed, null strings cleaned]
  C --> D[fct_requests]
  C --> E[dim_department]
  F[department_names seed] --> E
  D --> G[mart_department_performance]
  E --> G
  G --> H[Power BI dashboard]
```

![dbt lineage graph](docs/lineage.png)

- **Raw layer:** the CSV is loaded as-is into `BOSTON311.RAW.REQUESTS_311` with every column as text, because the file uses the literal string `null` for missing values.
- **Staging (`stg_requests`):** converts `'null'` strings to real nulls, parses timestamps, casts coordinates, and calculates exact resolution time.
- **Marts:** `fct_requests` (one row per request), `dim_department` (department codes and names), and `mart_department_performance` (requests, average days to close, on-time percentage).

## Data Quality

- 246,271 rows loaded and reconciled with the original analysis.
- 2,082 rows (0.8%) have no latitude or longitude.
- 67,932 rows (27.6%) have no close date (open cases).
- Open cases carry an on-time flag in the source data, so on-time percentages include them, as in the original analysis.
- 12 dbt tests: unique and not-null keys, accepted values for `on_time`, department relationships, a row-count reconciliation (246,271), published on-time rates (PWDx 88.1%, BTDT 32.7%), and a check that the notebook's `resolution_days` equals UTC calendar days.
- Department names come from the 311 `subject` field where one value clearly dominates a code. Codes with mixed subjects (INFO, BPS_, BPD_, BHA_, ONS_, DND_, DISB, GRNi, ANML, ECON) are shown as codes, because the data does not identify them unambiguously. The city's CRM Value Codex is the authoritative reference.

## Resolution Time Note

The original notebook computed `resolution_days` as the difference between calendar dates in UTC, which counts a case opened at 23:52 UTC and closed at 00:02 UTC as one day. The dbt model computes exact elapsed time. For PWDx this moves the average from 1.66 to 1.58 days (9,729 cases differ by more than half a day); BTDT is unchanged at 9.9 days. On-time percentages use the city's `on_time` flag and are identical in both.

## Repository Structure

- `notebooks/` : full analysis notebook
- `data/` : dataset notes (see below)
- `outputs/` : generated summary tables, organized by insight area
- `dashboard/` : Power BI dashboard file (.pbix)
- `dbt_311/` : dbt project (models, seed, tests)
- `docs/` : lineage graph
- `.github/workflows/` : CI check
- `REPORT.pdf` : full written analysis and recommendations

## Data

City of Boston. (2025). *311 Service Requests.* Boston Open Data Portal, released under the Open Data Commons Public Domain Dedication and License (PDDL). [https://data.boston.gov/dataset/311-service-requests](https://data.boston.gov/dataset/311-service-requests)

The CSV (about 143 MB) is not committed because it exceeds GitHub's file size limit. Download the 2025 file from the portal above. A fresh download may contain more rows than the 246,271 analyzed here, because the portal updates daily.

## Run the dbt Pipeline

Requires a Snowflake account and dbt Core with the Snowflake adapter.

1. Create `BOSTON311.RAW` and `BOSTON311.ANALYTICS`, and load the CSV into `BOSTON311.RAW.REQUESTS_311` with every column as VARCHAR.
2. Configure a dbt profile named `dbt_311` (database `BOSTON311`, schema `ANALYTICS`).
3. Run:
```bash
cd dbt_311
dbt build
```
The row-count test expects the 246,271-row snapshot. Update it if you load a newer file.

## Recommendations Summary

1. Deploy specialized cleanup crews to Roxbury for public health response
2. Conduct an immediate BTDT process audit; replicate PWDx's practices
3. Implement dynamic seasonal staffing (+40% June to September)
4. Continue mobile app investment while phasing down phone infrastructure