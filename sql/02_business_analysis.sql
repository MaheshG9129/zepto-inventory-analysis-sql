/*
  Zepto Inventory Analytics | Business Analysis
  Prerequisite: run sql/01_data_setup_and_cleaning.sql
*/

-- 1. Executive KPI snapshot
SELECT
    COUNT(*) AS valid_product_rows,
    COUNT(DISTINCT product_name) AS distinct_product_names,
    COUNT(DISTINCT category) AS categories,
    COUNT(*) FILTER (WHERE NOT out_of_stock) AS in_stock_rows,
    COUNT(*) FILTER (WHERE out_of_stock) AS out_of_stock_rows,
    ROUND(100.0 * COUNT(*) FILTER (WHERE out_of_stock) / NULLIF(COUNT(*), 0), 2) AS out_of_stock_pct,
    ROUND(SUM(selling_price_inr * available_quantity), 2) AS estimated_inventory_value_inr,
    ROUND(AVG(discount_percent), 2) AS average_listed_discount_pct
FROM zepto_analytics.vw_zepto_products;

-- 2. Category-level inventory and estimated value
SELECT
    category,
    COUNT(*) AS product_rows,
    SUM(available_quantity) AS units_available,
    ROUND(SUM(selling_price_inr * available_quantity), 2) AS estimated_inventory_value_inr,
    ROUND(AVG(discount_percent), 2) AS avg_discount_pct
FROM zepto_analytics.vw_zepto_products
GROUP BY category
ORDER BY estimated_inventory_value_inr DESC;

-- 3. Stock health by category
SELECT
    category,
    COUNT(*) AS product_rows,
    COUNT(*) FILTER (WHERE out_of_stock) AS out_of_stock_rows,
    ROUND(100.0 * COUNT(*) FILTER (WHERE out_of_stock) / NULLIF(COUNT(*), 0), 2) AS out_of_stock_pct
FROM zepto_analytics.vw_zepto_products
GROUP BY category
ORDER BY out_of_stock_pct DESC, product_rows DESC;

-- 4. Rank products by discount within each category (window function)
WITH ranked_products AS (
    SELECT
        category, product_name, mrp_inr, selling_price_inr, discount_percent,
        DENSE_RANK() OVER (PARTITION BY category ORDER BY discount_percent DESC) AS discount_rank
    FROM zepto_analytics.vw_zepto_products
)
SELECT *
FROM ranked_products
WHERE discount_rank <= 3
ORDER BY category, discount_rank, product_name;

-- 5. Category contribution to estimated inventory value (CTE + window aggregate)
WITH category_value AS (
    SELECT category, SUM(selling_price_inr * available_quantity) AS inventory_value_inr
    FROM zepto_analytics.vw_zepto_products
    GROUP BY category
)
SELECT
    category,
    ROUND(inventory_value_inr, 2) AS inventory_value_inr,
    ROUND(100.0 * inventory_value_inr / NULLIF(SUM(inventory_value_inr) OVER (), 0), 2) AS value_contribution_pct
FROM category_value
ORDER BY inventory_value_inr DESC;

-- 6. Price-per-gram value comparison; exclude zero/unknown weights
SELECT
    category, product_name, weight_in_gms, selling_price_inr,
    ROUND(selling_price_inr / NULLIF(weight_in_gms, 0), 4) AS price_per_gram_inr
FROM zepto_analytics.vw_zepto_products
WHERE weight_in_gms > 0
ORDER BY price_per_gram_inr ASC
LIMIT 25;

-- 7. Weight segmentation
SELECT
    CASE
        WHEN weight_in_gms < 1000 THEN 'Under 1 kg'
        WHEN weight_in_gms < 5000 THEN '1 kg to under 5 kg'
        ELSE '5 kg and above'
    END AS weight_segment,
    COUNT(*) AS product_rows,
    SUM(available_quantity) AS units_available
FROM zepto_analytics.vw_zepto_products
GROUP BY 1
ORDER BY MIN(weight_in_gms);

-- 8. Products with a large price-derived discount discrepancy
SELECT
    product_name, category, mrp_inr, selling_price_inr,
    discount_percent AS source_discount_pct,
    calculated_discount_percent AS price_derived_discount_pct
FROM zepto_analytics.vw_zepto_products
WHERE calculated_discount_percent IS NOT NULL
  AND ABS(discount_percent - calculated_discount_percent) > 2
ORDER BY ABS(discount_percent - calculated_discount_percent) DESC;

-- 9. Category discount bands
SELECT
    category,
    COUNT(*) FILTER (WHERE discount_percent = 0) AS no_discount_rows,
    COUNT(*) FILTER (WHERE discount_percent BETWEEN 1 AND 10) AS low_discount_rows,
    COUNT(*) FILTER (WHERE discount_percent > 10 AND discount_percent <= 25) AS medium_discount_rows,
    COUNT(*) FILTER (WHERE discount_percent > 25) AS high_discount_rows
FROM zepto_analytics.vw_zepto_products
GROUP BY category
ORDER BY category;

-- 10. Inventory weight by category (grams; based on available quantity)
SELECT
    category,
    SUM(weight_in_gms * available_quantity) AS estimated_inventory_weight_g
FROM zepto_analytics.vw_zepto_products
GROUP BY category
ORDER BY estimated_inventory_weight_g DESC;

-- Interpretation note:
-- "Estimated inventory value" is a snapshot proxy (selling price x available quantity),
-- not actual sales, recognized revenue, profit, or forecasted revenue.
