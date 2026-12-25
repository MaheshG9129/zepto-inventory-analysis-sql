# Power BI Dashboard Build Guide

This repository contains the SQL model and dashboard specification. The actual interactive report should be built and saved as a Power BI `.pbix` file after connecting Power BI Desktop to PostgreSQL.

## 1. Connect the data

1. Run `sql/01_data_setup_and_cleaning.sql` in PostgreSQL.
2. In Power BI Desktop, choose **Get Data → PostgreSQL database**.
3. Enter the server and database details.
4. Select the `zepto_analytics.vw_zepto_products` view.
5. Load the view. Prefer Import mode for a simple portfolio demo unless a live connection is specifically required.

## 2. Suggested report pages

### Page 1 — Executive Overview
- KPI cards: valid product rows, categories, in-stock rows, out-of-stock rate, estimated inventory value.
- Bar chart: estimated inventory value by category.
- Donut or 100% stacked bar: in-stock vs out-of-stock rows.
- Slicers: category and stock status.

### Page 2 — Inventory Health
- Bar chart: out-of-stock rate by category.
- Column chart: units available by category.
- Bar chart: estimated inventory weight by category.
- Detail table: product, category, available quantity, stock status.

### Page 3 — Pricing & Discounts
- Bar chart: average discount by category.
- Scatter plot: MRP vs selling price, sized by available quantity.
- Table: highest discounts and price-derived discount discrepancy.
- Table: price per gram for products with positive weight.

## 3. Starter DAX measures

Create these measures after loading the view. Confirm the table name in the Fields pane and replace `vw_zepto_products` if Power BI uses a different name.

```dax
Product Rows = COUNTROWS(vw_zepto_products)

Distinct Products = DISTINCTCOUNT(vw_zepto_products[product_name])

Categories = DISTINCTCOUNT(vw_zepto_products[category])

Out of Stock Rows =
CALCULATE(
    [Product Rows],
    vw_zepto_products[out_of_stock] = TRUE()
)

Out of Stock % =
DIVIDE([Out of Stock Rows], [Product Rows], 0)

Units Available = SUM(vw_zepto_products[available_quantity])

Estimated Inventory Value (INR) =
SUMX(
    vw_zepto_products,
    vw_zepto_products[selling_price_inr] * vw_zepto_products[available_quantity]
)

Average Discount % = AVERAGE(vw_zepto_products[discount_percent])
```

## 4. Presentation guidelines

- Use a clean, light background and consistent typography.
- Use INR currency formatting for price/value measures.
- Format percentages to one or two decimal places.
- Add descriptive chart titles and meaningful tooltips.
- Keep slicers in a consistent location across pages.
- Add a small note: **Estimated inventory value is not actual sales revenue or profit.**
- Include screenshots of all three report pages in `assets/dashboard/` after building the report.

## 5. Deliverables

Save the finished report as `dashboard/zepto_inventory_dashboard.pbix` and export page screenshots to `assets/dashboard/`. Do not commit confidential database credentials or local connection strings.
