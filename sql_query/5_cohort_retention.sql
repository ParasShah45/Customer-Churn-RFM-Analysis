
-- STEP 5: Cohort Retention Table

-- WHY: RFM table = one row per customer, no time dimension.
-- Cohort analysis needs: "of customers who FIRST bought in month X,
-- what % were still buying in month X+1, X+2, ... X+n?"
-- This is THE retention-curve visual recruiters expect to see.

USE ecommerce_churn;

DROP TABLE IF EXISTS cohort_retention;

CREATE TABLE cohort_retention AS
WITH first_purchase AS (
    -- each customer's cohort = month of their first ever order
    SELECT
        CustomerID,
        DATE_FORMAT(MIN(InvoiceDate), '%Y-%m-01') AS cohort_month
    FROM ecommerce_churn
    GROUP BY CustomerID
),
monthly_activity AS (
    -- every (customer, month) pair where they made a purchase
    SELECT DISTINCT
        CustomerID,
        DATE_FORMAT(InvoiceDate, '%Y-%m-01') AS activity_month
    FROM ecommerce_churn
),
cohort_index AS (
    -- months since first purchase = "cohort age" (0, 1, 2, 3...)
    SELECT
        m.CustomerID,
        f.cohort_month,
        m.activity_month,
        PERIOD_DIFF(
            EXTRACT(YEAR_MONTH FROM m.activity_month),
            EXTRACT(YEAR_MONTH FROM f.cohort_month)
        ) AS month_number
    FROM monthly_activity m
    JOIN first_purchase f ON m.CustomerID = f.CustomerID
)
SELECT
    cohort_month,
    month_number,
    COUNT(DISTINCT CustomerID) AS active_customers
FROM cohort_index
GROUP BY cohort_month, month_number
ORDER BY cohort_month, month_number;

-- check
SELECT * FROM cohort_retention LIMIT 10;



-- STEP 5b: Save retention % as a real table

-- WHY: Power BI needs retention % directly, not just raw counts.
-- Self-join: a = any month_number, b = forced month_number=0
-- (cohort's original size) for same cohort_month.


DROP TABLE IF EXISTS cohort_retention_pct;

CREATE TABLE cohort_retention_pct AS
SELECT
    a.cohort_month,
    a.month_number,
    a.active_customers,
    b.active_customers AS cohort_size,
    ROUND(a.active_customers / b.active_customers * 100, 1) AS retention_pct
FROM cohort_retention a
JOIN cohort_retention b
    ON a.cohort_month = b.cohort_month AND b.month_number = 0
ORDER BY a.cohort_month, a.month_number;

-- check
SELECT * FROM cohort_retention_pct LIMIT 10;

