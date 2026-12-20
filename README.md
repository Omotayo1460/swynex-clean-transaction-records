# Clean Transaction Records — SWYNEX Data Analyst Internship

## Overview
This project cleans, standardizes, and validates a retail transaction dataset in PostgreSQL and documents data quality issues and verification tests in WPS Office (`quality_log` and `validation-evidence`).

## Tools Used
- **PostgreSQL (pgAdmin):** Data profiling, deduplication, `NULL` normalization, type casting, and post-cleaning verification queries.
- **WPS Office (Spreadsheets):** Logging data quality issues (`Q01`–`Q04`), recording validation test evidence (`T01`–`T03`), and reviewing exported CSV output.

## Repository Contents
- `cleaned_retail-sales.csv` — Cleaned retail transaction dataset (`500` unique `order_id` rows; typed columns).
- `retailSales_cleaning_workflow.sql` — Reproducible SQL script covering profiling, deduplication, standardization, type casting, and verification.
- `quality_Logs.xlsx` — Data quality log (`Q01`–`Q04`) documenting column-level issues, affected row counts, actions taken, and rationale.
- `validation-evidence.xlsx` — Verification test suite (`T01`–`T03`) recording expected outputs, observed results, pass/fail status, and SQL query evidence.
- `README.md` — Project overview, workflow summary, assumptions, and limitations.

## Cleaning Steps & Key Decisions
1. **Single-Scan Data Profiling:** Profiled the raw staging table (`525` rows) in a single query pass to identify duplicate `order_id` records, invalid date strings, inconsistent category casing, and blank `unit_price` entries.
2. **Deduplication (`525` → `500` rows):** Partitioned records with `ROW_NUMBER()` and removed `25` exact duplicate rows (`row_num > 1`), preserving `500` unique `order_id` transactions.
3. **Invalid Date Handling (`10` rows → `NULL`):** Converted non-ISO `'invalid-date'` strings (`12` raw occurrences; `10` unique rows after deduplication) to `NULL` and cast `date` to `DATE` so valid transaction rows were not dropped.
4. **Category Standardization (`8` rows):** Trimmed whitespace and standardized casing with `INITCAP` across `Accessories`, `Electronics`, `Home`, and `Office`.
5. **Missing Unit Prices (`8` rows → `NULL`):** Converted blank `unit_price` values to `NULL` and cast the column to `NUMERIC(10, 2)`. Spot checks confirmed that `unit_price` to `unit_cost` markups vary across transactions without a fixed formula or product catalog, so prices were preserved as `NULL` rather than estimated.

## Verification Summary
- **T01 (Normal Input):** Confirmed `500` unique rows, `490` valid ISO `DATE` entries, and `4` standardized categories (`Pass`).
- **T02 (Missing / Empty Input):** Confirmed `10` `NULL` `date` values and `8` `NULL` `unit_price` values with all `500` rows retained (`Pass`).
- **T03 (Constraint Violation):** Confirmed `0` remaining duplicate `order_id`s, `0` non-ISO date strings, and `0` unstandardized category names (`Pass`).

## Assumptions & Limitations
- **Synthetic Practice Data:** All transaction records in this dataset are synthetic and used solely for internship assessment purposes.
- **Preserved `NULL` Values:** Keeping `NULL` in `date` (`10` rows) and `unit_price` (`8` rows) maintains accurate transaction counts and avoids fabricating dates or selling prices; downstream time-series or revenue aggregations should filter or handle `NULL` values explicitly.
