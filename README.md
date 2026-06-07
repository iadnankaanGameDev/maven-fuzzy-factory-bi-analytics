# Maven Fuzzy Factory BI Analytics

An end-to-end e-commerce analytics project using **PostgreSQL**, **DBeaver**, **SQL views**, and **Power BI**.

This project analyzes the Maven Fuzzy Factory e-commerce dataset to understand business growth, revenue trends, conversion performance, product contribution, refund behavior, and marketing channel effectiveness.

---

## Project Overview

The main goal of this project is to transform raw e-commerce CSV files into a structured analytical database and build a Power BI dashboard that answers business questions such as:

* How are sessions, orders, revenue, and conversion rate changing over time?
* Which products generate the most revenue and gross profit?
* Which products have higher refund rates?
* Which traffic sources and campaigns drive stronger performance?
* Are marketing campaigns bringing high-quality traffic or only high-volume traffic?

---

## Tools Used

* **PostgreSQL** — database storage and relational modeling
* **DBeaver** — CSV import, SQL querying, ER diagram generation
* **SQL** — data preparation, constraints, analytical views
* **Power BI** — dashboard design and business visualization
* **Google Sheets** — quick initial data inspection

---

## Repository Structure

```text
maven_fuzzy_factory/
├── data/
│   ├── maven_fuzzy_factory_data_dictionary.csv
│   ├── orders.csv
│   ├── order_items.csv
│   ├── order_item_refunds.csv
│   ├── products.csv
│   ├── website_pageviews.csv
│   └── website_sessions.csv
│
├── queries/
│   ├── maven_fuzzy_data_prep.sql
│   ├── data_type_cleanup.sql
│   ├── creating_views_to_connect_power_bi.sql
│   ├── maven_fuzzy_data_analysis_queries.sql
│   └── maven_fuzzy_data_analysis_queries_after_clean_up.sql
│
├── power_bi_dashboard/
│   └── maven_fuzzy_factory_powerbi_dashboard.pbix
│
├── screenshots/
│   ├── er_diagram.png
│   ├── executive_overview.png
│   └── growth_revenue_overview.png
│
├── .gitignore
└── README.md
```

---

## Data Modeling Workflow

The raw CSV files were imported into PostgreSQL using DBeaver. After the import, primary key and foreign key constraints were added to create a relational data model.

### Main tables

* `website_sessions`
* `website_pageviews`
* `orders`
* `order_items`
* `order_item_refunds`
* `products`

### Relationship structure

```text
website_sessions
    ├── website_pageviews
    └── orders
          └── order_items
                └── order_item_refunds

products
    ├── orders
    └── order_items
```

Primary and foreign key constraints were created to validate relationships and generate the ER diagram in DBeaver.

---

## ER Diagram

![ER Diagram](screenshots/er_diagram.png)

---

## Data Preparation

After importing the CSV files, some columns required type cleanup:

* `created_at` columns were converted from `character varying` to `timestamp`
* monetary columns such as `price_usd`, `cogs_usd`, and `refund_amount_usd` were converted from `real` to `numeric(10,2)`

This made the SQL queries and Power BI model cleaner and more reliable.

---

## SQL Views for Power BI

Instead of exporting query results as CSV files, analytical PostgreSQL views were created and connected directly to Power BI.

Created views include:

* `vw_monthly_growth_overview`
* `vw_monthly_growth_mom`
* `vw_yearly_business_summary`
* `vw_product_performance`
* `vw_traffic_source_campaign_performance`
* `vw_device_performance`

This workflow keeps the project closer to a real BI pipeline:

```text
Raw CSV files → PostgreSQL tables → SQL views → Power BI dashboard
```

---

## Dashboard Pages

### 1. Executive Overview

This page gives a high-level business summary with KPI cards and trend visuals.

Main metrics:

* Total Revenue
* Total Orders
* Total Sessions
* Conversion Rate
* Average Order Value
* Gross Profit

Visuals:

* Total Orders over Time
* Monthly Revenue Trend
* Monthly Conversion Rate
* Revenue by Product
* Revenue by Campaign

![Executive Overview](screenshots/executive_overview.png)

---

### 2. Product & Channel Details

This page provides a deeper look into product and marketing channel performance.

Visuals:

* Revenue by Traffic Source
* Revenue by Product
* Gross Profit by Product
* Refund Rate by Product
* Conversion Rate by Traffic Source
* Revenue per Session by Campaign

![Product and Channel Details](screenshots/growth_revenue_overview.png)

---

## Key Insights

### Business Growth

Revenue, sessions, and orders increased strongly over time. Conversion rate also improved across the dataset, suggesting that traffic quality and/or website performance became stronger over time.

### Product Performance

The Original Mr. Fuzzy is the main revenue driver. However, other products show competitive gross margin performance, which can help identify products worth promoting more aggressively.

### Refund Behavior

Refund rate analysis helps identify products that may need quality checks, better product descriptions, or improved customer expectation management.

### Marketing Channel Performance

Nonbrand campaigns drive high revenue volume, while brand-related traffic tends to show stronger conversion quality. This distinction is important for budget allocation because high traffic volume does not always mean high traffic efficiency.

### Campaign Quality

Revenue per session helps compare campaign quality beyond total revenue. Campaigns with lower total traffic can still be valuable if they generate stronger revenue per visit.

---

## Important Data Note

The dataset covers:

```text
2012-03-19 to 2015-03-19
```

This means:

* 2012 is a partial year
* 2015 is also a partial year
* Full-year comparisons are most reliable between 2013 and 2014

This note is included in the dashboard to avoid misleading yearly comparisons.

---

## Business Recommendations

Based on the analysis:

1. Continue investing in high-performing search campaigns, especially campaigns that generate both strong revenue and strong conversion rates.
2. Monitor low-performing campaigns such as those with weak revenue per session or weak conversion rates.
3. Use product-level gross profit and refund rate together, not revenue alone, when deciding which products to promote.
4. Investigate products with higher refund rates to reduce revenue leakage and improve customer satisfaction.
5. Treat 2015 performance carefully because the dataset only includes the first quarter.

---

## Project Outcome

This project demonstrates the ability to:

* Import and inspect raw business data
* Build a relational PostgreSQL model from CSV files
* Create primary key and foreign key constraints
* Clean data types for analytical use
* Write SQL queries and reusable SQL views
* Connect PostgreSQL views directly to Power BI
* Build a multi-page BI dashboard
* Translate data into business insights and recommendations

---

## Dashboard File

The Power BI report is available in:

```text
power_bi_dashboard/maven_fuzzy_factory_powerbi_dashboard.pbix
```
