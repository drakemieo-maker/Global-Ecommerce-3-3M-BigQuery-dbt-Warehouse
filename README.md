# 🌎 Global E-Commerce Cloud Data Warehouse (3.33M+ Rows | $2.71M USD)
**Modern Data Stack:** Google BigQuery (Cloud Warehouse) | `dbt` (Medallion Architecture & Automated Quality Tests) | SQL (CTEs, Window Functions) | Python (`Pandas`, `Plotly`, `Streamlit`)

### 🚀 [Click Here to Launch the Live Enterprise Executive BI Web App!](https://global-ecommerce-3-3m-bigquery-dbt-warehouse-a9gaweghcimqrtizr.streamlit.app/)])

---

## 🏗️ Enterprise Data Architecture (Medallion Pattern)
```text
Raw Cloud Data (Google BigQuery: 3,329,298 Rows)
  ├── events (2,431,361 web clickstream rows)
  ├── inventory_items (490,916 rows)
  ├── order_items (181,856 USD line items)
  ├── orders (125,165 rows)
  └── users (100,000 global customers)
          │
          ▼
dbt Staging Layer (models/staging/ — Materialized as Views)
  ├── stg_order_items.sql  (Type casting, negative price filtering)
  ├── stg_products.sql     (Text trimming, unit cost standardization)
  ├── stg_users.sql        (Country & channel normalization)
  └── stg_events.sql       (Clickstream session & event cleaning)
          │
          ▼
dbt Gold Analytics Marts (models/marts/ — Materialized as Tables + schema.yml Tests)
  ├── mart_country_revenue_usd.sql      (Window Function global revenue share %)
  ├── mart_web_funnel_2_4m.sql          (2.43M event conversion funnel)
  └── mart_category_profitability.sql   (RANK() OVER gross profit & return rate audit)
          │
          ▼
Executive BI Consumption Layer (Live Plotly + Streamlit Web Application)
