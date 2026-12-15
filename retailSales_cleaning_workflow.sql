
-- SWYNEX Data Analyst Internship: Clean Transaction Records
-- Reproducible PostgreSQL cleaning and verification workflow


-- 1. Single-scan profiling of raw staging table (retail_sales_raw)
SELECT
  COUNT(*) AS raw_row_count,
  COUNT(DISTINCT order_id) AS distinct_order_ids,
  COUNT(*) - COUNT(DISTINCT order_id) AS duplicate_rows,
  COUNT(*) FILTER (WHERE date IS NULL OR TRIM(date) = '' OR LOWER(TRIM(date)) = 'invalid-date') AS invalid_or_missing_dates,
  COUNT(*) FILTER (WHERE unit_price IS NULL OR TRIM(unit_price) = '') AS missing_unit_prices,
  COUNT(*) FILTER (WHERE category IS NULL OR TRIM(category) = '') AS missing_categories
FROM retail_sales_raw;

-- 2. Deduplicate using ROW_NUMBER() across all columns (525 > 500 unique rows)
DROP TABLE IF EXISTS retail_sales_clean;

CREATE TABLE retail_sales_clean AS
WITH ranked_orders AS (
  SELECT
    TRIM(order_id) AS order_id,
    TRIM(date) AS date,
    TRIM(region) AS region,
    TRIM(category) AS category,
    TRIM(quantity) AS quantity,
    TRIM(unit_price) AS unit_price,
    TRIM(unit_cost) AS unit_cost,
    ROW_NUMBER() OVER (
      PARTITION BY TRIM(order_id), TRIM(date), TRIM(region), TRIM(category), TRIM(quantity), TRIM(unit_price), TRIM(unit_cost)
      ORDER BY TRIM(order_id)
    ) AS row_num
  FROM retail_sales_raw
)
SELECT
  order_id,
  date,
  region,
  category,
  quantity,
  unit_price,
  unit_cost
FROM ranked_orders
WHERE row_num = 1;

-- 3. Normalize invalid/blank entries to NULL and standardize category casing
UPDATE retail_sales_clean
SET date = NULL
WHERE date IS NULL
  OR LOWER(TRIM(date)) = 'invalid-date'
  OR date !~ '^\d{4}-\d{2}-\d{2}$';

UPDATE retail_sales_clean
SET unit_price = NULL
WHERE unit_price IS NULL
  OR TRIM(unit_price) = '';

UPDATE retail_sales_clean
SET category = INITCAP(TRIM(category));

-- 4. Cast columns to proper data types
ALTER TABLE retail_sales_clean
  ALTER COLUMN date TYPE DATE USING date::DATE,
  ALTER COLUMN quantity TYPE INTEGER USING quantity::INTEGER,
  ALTER COLUMN unit_price TYPE NUMERIC(10, 2) USING unit_price::NUMERIC(10, 2),
  ALTER COLUMN unit_cost TYPE NUMERIC(10, 2) USING unit_cost::NUMERIC(10, 2);

-- 5. Post-cleaning verification (supports T01, T02, and T03)
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT order_id) AS unique_order_ids,
  COUNT(*) - COUNT(DISTINCT order_id) AS remaining_duplicates,
  COUNT(date) AS valid_iso_dates,
  COUNT(*) FILTER (WHERE date IS NULL) AS null_dates,
  COUNT(*) FILTER (WHERE unit_price IS NULL) AS null_unit_prices,
  COUNT(DISTINCT category) AS distinct_categories,
  COUNT(*) FILTER (WHERE category <> INITCAP(TRIM(category))) AS unstandardized_categories
FROM retail_sales_clean;