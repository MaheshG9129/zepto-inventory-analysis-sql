# Zepto Inventory & Pricing Analytics

<p align="center"><strong>Retail Inventory Analysis • PostgreSQL • Advanced SQL • Power BI</strong></p>

<p align="center">
<img alt="PostgreSQL" src="https://img.shields.io/badge/Database-PostgreSQL-4169E1?logo=postgresql&logoColor=white">
<img alt="SQL" src="https://img.shields.io/badge/Analysis-SQL-4479A1">
<img alt="Power BI" src="https://img.shields.io/badge/Dashboard-Power%20BI-F2C811?logo=powerbi&logoColor=black">
<img alt="Status" src="https://img.shields.io/badge/Project-In%20Progress-orange">
</p>

## Project Overview

An end-to-end retail analytics project built around a Zepto product catalogue and inventory snapshot. The goal is to turn raw product-level data into clear insights about inventory availability, pricing, discounts, and estimated inventory value.

The project combines a reproducible PostgreSQL workflow, advanced analytical SQL, documented metric definitions, and a Power BI dashboard specification.

> **Metric clarification:** Estimated inventory value is discounted selling price × available quantity. It is a snapshot-based estimate, not actual sales revenue, recognized revenue, profit, or a forecast.

## Project Snapshot

| Item | Details |
|---|---|
| Source file | `zepto_v2.csv` |
| Source records | 3,732 data rows |
| Source fields | 9 |
| Product categories | 14 |
| Database | PostgreSQL |
| Visualization | Power BI |
| Project status | SQL and documentation foundation added; dashboard build pending |

## Business Objectives

- Understand product and category distribution.
- Evaluate in-stock and out-of-stock availability.
- Compare MRP, discounted selling price, and discount percentages.
- Estimate the value represented by available inventory.
- Compare product value using price per gram where weight is available.
- Identify data-quality issues that could affect business reporting.

## Repository Structure

```text
zepto-inventory-analysis-sql/
├── assets/
│   └── dashboard/              # Dashboard screenshots (to be added)
├── docs/
│   ├── data_dictionary.md
│   └── power_bi_dashboard_guide.md
├── sql/
│   ├── 01_data_setup_and_cleaning.sql
│   └── 02_business_analysis.sql
├── Project_Query.sql           # Original project queries
├── zepto_schema.sql            # Original table schema
├── zepto_v2.csv                # Source dataset
└── README.md
```

## Workflow

1. **Source review** — inspect the CSV structure, fields, and data quality.
2. **Staging** — load source values into a PostgreSQL staging table without overwriting the original CSV.
3. **Cleaning & standardization** — trim text, validate numeric ranges, and convert source prices from paise to INR in an analytical view.
4. **Exploratory analysis** — review product counts, categories, stock status, and pricing.
5. **Advanced SQL analysis** — use CTEs, window functions, conditional aggregation, and KPI calculations.
6. **Visualization** — build an executive overview, inventory health, and pricing/discount report in Power BI.
7. **Communication** — document definitions, assumptions, limitations, and business observations.

## SQL Analysis

| File | Purpose |
|---|---|
| `sql/01_data_setup_and_cleaning.sql` | Staging table, CSV import, data-quality checks, cleaned analytical view |
| `sql/02_business_analysis.sql` | Executive KPIs, category analysis, stock health, discount ranking, value contribution, price-per-gram analysis |

### SQL concepts demonstrated

- DDL and staging-table design
- Data validation and cleaning views
- Aggregate and conditional aggregate functions
- CTEs and subqueries
- Window functions: `DENSE_RANK()` and `SUM() OVER()`
- `CASE` expressions
- Null-safe calculations with `NULLIF()`
- Category-level KPI analysis

## Dashboard Plan

The Power BI report is planned as three pages:

1. **Executive Overview** — product rows, category count, stock availability, estimated inventory value.
2. **Inventory Health** — stock status by category, available units, estimated inventory weight.
3. **Pricing & Discounts** — discount distribution, MRP vs selling price, price per gram, discount validation.

See [Power BI Dashboard Guide](docs/power_bi_dashboard_guide.md) for connection steps, page layout, and starter DAX measures.

## Getting Started

### Requirements

- PostgreSQL
- A PostgreSQL client such as pgAdmin or psql
- Power BI Desktop for the dashboard stage

### Run the SQL workflow

1. Clone or download this repository.
2. Open PostgreSQL and connect to your target database.
3. Run `sql/01_data_setup_and_cleaning.sql` from the repository root in psql. Update the CSV path in the `\copy` command if required.
4. Review the data-quality exception queries.
5. Run `sql/02_business_analysis.sql`.
6. Follow the Power BI guide to build the report.

The setup script creates objects under the `zepto_analytics` schema. It drops and recreates only its staging table, so review the script before rerunning it if you have manually modified that table.

## Data & Metric Notes

- The supplied MRP and discounted selling price values are treated as paise and converted to INR by dividing by 100.
- The source `quantity` field is retained but not used as a substitute for `availableQuantity`.
- The cleaned view excludes invalid price rows and invalid discount/quantity/weight ranges; the staging table retains source rows for review.
- Out-of-stock percentage is a row-level measure.
- Average discount is a simple average across valid product rows.
- Price-per-gram analysis excludes zero-weight rows.

Detailed definitions are in [Data Dictionary](docs/data_dictionary.md).

## Current Deliverables & Next Steps

- [x] Repository structure and project documentation
- [x] PostgreSQL staging and cleaning workflow
- [x] Advanced business-analysis SQL
- [x] Data dictionary and KPI definitions
- [x] Power BI dashboard specification
- [ ] Execute and validate SQL against a local PostgreSQL database
- [ ] Build and save the Power BI .pbix report
- [ ] Add dashboard screenshots and verified findings

## Author

**Mahesh**

This repository is a portfolio project demonstrating SQL-based data preparation, analytical thinking, and business-focused reporting.
