/*
  Zepto Inventory Analytics | PostgreSQL
  Run from the repository root after updating the CSV path in the \copy command.
  Source prices are stored in paise in the supplied CSV; convert to INR only
  in the cleaned view. The raw source table is retained for traceability.
*/

CREATE SCHEMA IF NOT EXISTS zepto_analytics;

DROP TABLE IF EXISTS zepto_analytics.stg_zepto_products;

CREATE TABLE zepto_analytics.stg_zepto_products (
    staging_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category TEXT,
    product_name TEXT,
    mrp_paise NUMERIC(12,2),
    discount_percent NUMERIC(6,2),
    available_quantity INTEGER,
    discounted_selling_price_paise NUMERIC(12,2),
    weight_in_gms INTEGER,
    out_of_stock BOOLEAN,
    quantity INTEGER
);

-- Run in psql from the repository root. Adjust the path if needed.
\copy zepto_analytics.stg_zepto_products(category, product_name, mrp_paise, discount_percent, available_quantity, discounted_selling_price_paise, weight_in_gms, out_of_stock, quantity) FROM 'zepto_v2.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');

-- Review source quality before analysis.
SELECT COUNT(*) AS source_rows FROM zepto_analytics.stg_zepto_products;

SELECT
    COUNT(*) FILTER (WHERE category IS NULL OR BTRIM(category) = '') AS missing_category,
    COUNT(*) FILTER (WHERE product_name IS NULL OR BTRIM(product_name) = '') AS missing_product_name,
    COUNT(*) FILTER (WHERE mrp_paise IS NULL) AS missing_mrp,
    COUNT(*) FILTER (WHERE discounted_selling_price_paise IS NULL) AS missing_selling_price,
    COUNT(*) FILTER (WHERE discount_percent IS NULL) AS missing_discount,
    COUNT(*) FILTER (WHERE available_quantity IS NULL) AS missing_available_quantity,
    COUNT(*) FILTER (WHERE out_of_stock IS NULL) AS missing_stock_flag
FROM zepto_analytics.stg_zepto_products;

-- Keep raw values intact; standardize and convert paise to INR in a view.
CREATE OR REPLACE VIEW zepto_analytics.vw_zepto_products AS
SELECT
    staging_id AS product_row_id,
    INITCAP(BTRIM(category)) AS category,
    BTRIM(product_name) AS product_name,
    mrp_paise / 100.0 AS mrp_inr,
    discount_percent,
    available_quantity,
    discounted_selling_price_paise / 100.0 AS selling_price_inr,
    weight_in_gms,
    out_of_stock,
    quantity,
    CASE
        WHEN mrp_paise > 0
        THEN ROUND((mrp_paise - discounted_selling_price_paise) * 100.0 / mrp_paise, 2)
        ELSE NULL
    END AS calculated_discount_percent
FROM zepto_analytics.stg_zepto_products
WHERE category IS NOT NULL
  AND BTRIM(category) <> ''
  AND product_name IS NOT NULL
  AND BTRIM(product_name) <> ''
  AND mrp_paise > 0
  AND discounted_selling_price_paise > 0
  AND discount_percent BETWEEN 0 AND 100
  AND available_quantity >= 0
  AND weight_in_gms >= 0;

-- Data-quality exceptions: investigate rather than silently deleting them.
SELECT *
FROM zepto_analytics.stg_zepto_products
WHERE mrp_paise <= 0
   OR discounted_selling_price_paise <= 0
   OR discount_percent NOT BETWEEN 0 AND 100
   OR available_quantity < 0
   OR weight_in_gms < 0
   OR category IS NULL
   OR product_name IS NULL;

-- Compare stated and price-derived discount percentages.
SELECT
    product_row_id, product_name, mrp_inr, selling_price_inr,
    discount_percent, calculated_discount_percent,
    ABS(discount_percent - calculated_discount_percent) AS discount_gap
FROM zepto_analytics.vw_zepto_products
WHERE calculated_discount_percent IS NOT NULL
  AND ABS(discount_percent - calculated_discount_percent) > 2
ORDER BY discount_gap DESC;
