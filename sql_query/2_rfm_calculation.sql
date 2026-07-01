
-- STEP 2: RFM Calculation (CTE + Window Functions)

-- WHY this matters for the business story:
-- Recency = "are they still coming back?" (most predictive churn signal)
-- Frequency = "how loyal/habitual are they?"
-- Monetary = "how much $ do we lose if they leave?"
-- Combining all 3 avoids the trap of treating a one-time big spender
-- the same as a regular repeat buyer.

USE ecommerce_churn;

-- CTE 1: raw RFM numbers per customer
WITH customer_rfm AS (
    SELECT
        CustomerID,
        DATEDIFF('2011-12-10', MAX(InvoiceDate)) AS recency_days,
        COUNT(DISTINCT Invoice)                   AS frequency,
        SUM(Revenue)                              AS monetary
    FROM ecommerce_churn
    GROUP BY CustomerID
),

-- CTE 2: score each metric 1-5 using NTILE (window function)
-- NTILE splits customers into 5 equal-size buckets ranked by each metric
-- Recency is scored in REVERSE: fewer days since last order = higher score
rfm_scored AS (
    SELECT
        CustomerID,
        recency_days,
        frequency,
        monetary,
        -- recency: rank ascending (smallest days = best), then flip 5->1 to 1->5
        6 - NTILE(5) OVER (ORDER BY recency_days ASC)   AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)          AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)           AS m_score
    FROM customer_rfm
)

-- Final RFM table: scores 1 (worst) to 5 (best) on each dimension
SELECT
    CustomerID,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CONCAT(r_score, f_score, m_score) AS rfm_cell   -- e.g. '555' = best possible customer
FROM rfm_scored
ORDER BY rfm_cell DESC;
