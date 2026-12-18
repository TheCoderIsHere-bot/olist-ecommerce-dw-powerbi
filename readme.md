# Olist E-Commerce Data Warehouse & Power BI Analytics Suite

An end-to-end **Business Intelligence & Data Warehousing** project transforming raw relational e-commerce CSV data (**100K+ orders**) into a **Medallion Architecture (`Bronze` → `Silver` → `Gold`)** PostgreSQL data warehouse, connected to an executive **Power BI** dashboard.

![Executive Overview](screenshots/executive_overview.png)

---

## Project Architecture

```text
Raw Kaggle CSVs (Olist E-Commerce)
            │
            ▼
  PostgreSQL: bronze schema (Raw unmodified tables)
            │
            ▼
  PostgreSQL: silver schema (Cleaned, typed, deduplicated, English translations)
            │
            ▼
  PostgreSQL: gold schema (Star Schema: 1 Fact + 3 Dimensions with PKs)
            │
            ▼
  Power BI Desktop (Import Mode, Query Folding, Incremental Refresh, DAX)
```

---

## Key Technical Highlights

### 1. SQL Data Warehousing (PostgreSQL)
* **Medallion Architecture:** Separated ingestion (`bronze`), data cleansing/transformation (`silver`), and analytics-ready modeling (`gold`).
* **Data Quality & Transformation (`02_silver_clean.sql`):**
  * Cast raw string timestamps into proper `TIMESTAMP` types.
  * Translated Portuguese product categories into English using a `LEFT JOIN` with `COALESCE(..., 'unknown')` for missing values.
  * Standardized customer city/state casing (`INITCAP`, `UPPER`), deduplicated records, and filtered invalid pricing (`price > 0`).
* **Star Schema Modeling (`03_gold_star_schema.sql`):**
  * **`gold.fact_sales`** *(Grain: 1 row per order line item)* — `112,650` rows
  * **`gold.dim_customer`** — `99,441` rows
  * **`gold.dim_product`** — `32,951` rows
  * **`gold.dim_date`** *(2016-01-01 to 2018-12-31)* — `1,096` rows

![Star Schema Model](screenshots/star_schema_model.png)

### 2. Advanced SQL Analytics (`04_analytics_queries.sql`)
* Top 3 selling product categories per state using **CTEs** and **`DENSE_RANK()`**.
* Month-over-Month (MoM) revenue growth using **`LAG()`**.
* Latest order per unique customer using **`ROW_NUMBER()`** with tie-breaking.

### 3. Power BI & DAX Engineering (`olist_sales_dashboard.pbix`)
* **Query Folding & Incremental Refresh:** Configured case-sensitive `RangeStart` and `RangeEnd` (`Date/Time`) parameters in Power Query and verified native SQL folding via **View Native Query**.
* **Time Intelligence & Core DAX Measures (`_Measures` table):**
  * `Total Revenue = SUM('gold fact_sales'[total_amount])`
  * `Total Orders = DISTINCTCOUNT('gold fact_sales'[order_id])`
  * `YTD Revenue = TOTALYTD([Total Revenue], 'gold dim_date'[date_key])`
  * `PY Revenue = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR('gold dim_date'[date_key]))`
  * `YoY Growth % = DIVIDE([Total Revenue] - [PY Revenue], [PY Revenue], 0)`
* **Interactive UX:** Cross-page **Synced Slicers** (`Year`, `State`), Top-N dynamic category filtering, rule-based **Conditional Formatting** (Green/Red for YoY Growth %), and clean Star Schema `1:*` single-direction relationships.

---

## Dashboard Pages & Key Insights

### Page 1: Executive Overview
* **Total Revenue:** `$15.84M` (`$15,843,553.24`) across **`98,666` orders** (2016–2018).
* **YTD Revenue (2018):** `$8.64M` with **`120.05%` YoY Growth**.
* **Top Categories:** `health_beauty` (`$1.44M`), `watches_gifts` (`$1.31M`), and `bed_bath_table` (`$1.24M`) drive the highest share of revenue.
* *(Note: The sharp dip in `2018-09` reflects partial-month data cutoff in the source dataset.)*

### Page 2: Regional & Product Insights
* **Geographic Concentration:** São Paulo (`SP`), Rio de Janeiro (`RJ`), and Minas Gerais (`MG`) generate the majority of total revenue.
* **Category Growth Table:** Ranks all product categories by revenue, total orders, and conditionally formatted YoY growth %.

![Regional & Product Insights](screenshots/regional_product_insights.png)

---

## Repository Structure

```text
olist-dw-project/
├── sql/
│   ├── 01_bronze.sql
│   ├── 02_silver_clean.sql
│   ├── 03_gold_star_schema.sql
│   └── 04_analytics_queries.sql
├── screenshots/
│   ├── executive_overview.png
│   ├── regional_product_insights.png
│   └── star_schema_model.png
├── olist_sales_dashboard.pbix
└── README.md
```

---

## How to Run Locally

1. Download the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) from Kaggle and unzip the CSVs into a local `data/` folder.
2. Create a PostgreSQL database named `olist_dw` and run the SQL scripts in order: `01_bronze.sql` → `02_silver_clean.sql` → `03_gold_star_schema.sql`.
3. Open `olist_sales_dashboard.pbix` in Power BI Desktop, update the PostgreSQL connection string to `localhost:5432` / `olist_dw`, and click **Refresh**.