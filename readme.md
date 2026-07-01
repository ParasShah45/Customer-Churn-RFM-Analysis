# Customer Churn & RFM Segmentation Dashboard

End-to-end analytics project: raw e-commerce transaction data is cleaned in Python, loaded into MySQL, transformed with SQL (RFM scoring + cohort retention), and visualized in Power BI to identify churn risk and revenue at risk.

## Project Goal

Most "churn" projects stop at a prediction score. This one goes further — it segments every customer into actionable business tiers (Champions, Loyal, At-Risk, Lost, Needs Attention) and quantifies exactly how much revenue and how many customers sit in the at-risk zone, so the output is something a business stakeholder can act on immediately, not just a model output.

## Pipeline

```
Raw transactions (CSV)
        │
        ▼
Python (pandas) — cleaning, dedup, revenue calc
        │
        ▼
MySQL — load via SQLAlchemy
        │
        ▼
SQL — RFM scoring (NTILE window functions) + segmentation
        │
        ▼
SQL — Cohort retention analysis
        │
        ▼
Power BI — KPI cards, segment breakdown, RFM heatmap, retention curve
```

## Tech Stack

- **Python** (pandas, SQLAlchemy, PyMySQL) — data cleaning and load
- **MySQL** — storage and transformation layer
- **SQL** — window functions (NTILE), CTEs, cohort analysis
- **Power BI** — DAX measures, dashboard visuals

## Repository Structure

```
customer_churn_project/
│
├── dashboard/
│   └── customer_churn_dashboard.png
│
├── data/
│   ├── raw/
│   │   └── online_retail_II.xlsx
│   └── processed/
│       └── cleaned_transactions.csv
│
├── notebook/
│   └── 01_data_cleaning.ipynb
│
├── power_bi/
│   └── customer_churn.pbix
│
├── sql_query/
│   ├── 01_load_table.sql
│   ├── 02_rfm_calculation.sql
│   ├── 03_save_rfm_table.sql
│   ├── 04_rfm_segmentation.sql
│   └── 05_cohort_retention.sql
│
├── dashboard/
│   └── customer_churn_dashboard.png
│
├── README.md
├── dax_measures.md
├── requirements.txt
└── .gitignore
```

> Note: `2_rfm_calculation.sql` and `4_rfm_segmentation.sql` are kept as standalone audit/debug scripts — they don't write to any table the dashboard depends on. Only `1`, `3`, and `5` are required to refresh the data the dashboard reads.

## RFM Segmentation Logic

Each customer is scored 1–5 on Recency, Frequency, and Monetary value using `NTILE(5)` window functions, then bucketed into a business-friendly segment:

| Segment | Criteria | Action |
|---|---|---|
| Champions | R≥4, F≥4, M≥4 | Protect & upsell |
| Loyal | R≥3, F≥3 | Nurture |
| At-Risk | R≤2, F≥3 | Target with retention offers |
| Lost | R≤2, F≤2 | Low recovery priority |
| Needs Attention | Everything else | Monitor |

## Cohort Retention

Customers are grouped by the month of their first purchase (cohort), and tracked across subsequent months to measure what percentage remain active — the standard retention-curve view used to visualize churn over time.

## Dashboard

The Power BI dashboard includes:
- Revenue at Risk / Customers at Risk KPI cards (with % of total)
- Segment breakdown (donut/bar chart)
- RFM heatmap (Recency × Frequency, colored by revenue/customer concentration)
- Cohort retention curve

See [`dax_measures.md`](dax_measures.md) for the full measure list.

## How to Run

1. Clone the repo and install dependencies:
   ```
   pip install -r requirements.txt
   ```
2. Run the cleaning notebook (`notebooks/data_cleaning.ipynb`) to produce `cleaned_transactions.csv` and load it into MySQL. Update the database connection string with your own credentials (do **not** hardcode them — use environment variables).
3. Run the SQL scripts in order: `1_load_tabel.sql` → `3_save_rfm_tabel.sql` → `5_cohort_retention.sql`.
4. Open the Power BI file and point it at your MySQL instance, or import the DAX measures from `powerbi/dax_measures.md` into your own report.

## Dataset

Built on a standard e-commerce transaction dataset (invoice-level data with CustomerID, InvoiceDate, and revenue fields).
