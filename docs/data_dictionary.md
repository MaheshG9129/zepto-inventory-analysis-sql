# Data Dictionary & Metric Definitions

## Source

- File: `zepto_v2.csv`
- Rows in supplied file: 3,732 data rows (header excluded)
- Fields: 9
- Categories observed: 14
- Database: PostgreSQL

## Source columns

| Source field | Type | Meaning |
|---|---|---|
| Category | Text | Product category |
| name | Text | Product name |
| mrp | Numeric | Maximum retail price; source values are in paise |
| discountPercent | Numeric | Discount percentage supplied in the source |
| availableQuantity | Integer | Available inventory quantity |
| discountedSellingPrice | Numeric | Discounted selling price; source values are in paise |
| weightInGms | Integer | Product weight in grams |
| outOfStock | Boolean | Source stock-status flag |
| quantity | Integer | Quantity field supplied by the source; confirm business meaning before using in KPIs |

## Cleaning and modeling decisions

1. Preserve source rows in `zepto_analytics.stg_zepto_products`.
2. Trim whitespace from category and product names in the analytical view.
3. Convert MRP and discounted selling price from paise to INR by dividing by 100.
4. Exclude rows with missing category/name, non-positive prices, discount outside 0–100, or negative quantity/weight from the analytical view. Raw rows remain available for review.
5. Do not assume `quantity` and `availableQuantity` mean the same thing. The dashboard's inventory measures use `available_quantity`.
6. Use positive product weight only for price-per-gram comparisons.

## KPI definitions

| KPI | Definition | Important limitation |
|---|---|---|
| Product rows | Count of valid rows in the cleaned view | Rows/SKUs may repeat a product name |
| Distinct product names | Count distinct product names | Not necessarily unique SKUs |
| Out-of-stock rate | Out-of-stock rows / all valid rows | Row-level rate, not unit-level rate |
| Average discount | Average source discount percentage | Simple row average, not weighted |
| Estimated inventory value | Selling price × available quantity, summed | Snapshot estimate, not actual revenue or profit |
| Estimated inventory weight | Weight in grams × available quantity, summed | Assumes each available unit has the listed weight |
| Price per gram | Selling price / weight in grams | Compare only products with positive weight |

## Data-quality checks to report

- Null or blank category/product names
- Zero or invalid prices
- Discount values outside the 0–100 range
- Negative inventory or weight
- Difference between source discount and price-derived discount
- Duplicate product names and repeated category/product combinations

Do not publish final business findings until the cleaned dataset has been loaded and the SQL results have been reviewed.
