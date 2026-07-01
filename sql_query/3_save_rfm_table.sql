
-- STEP 3: Save RFM output as a real table

-- WHY: Power BI / further SQL phases need a stable table to query,
-- not a CTE that disappears after one run.

USE ecommerce_churn;

DROP TABLE IF EXISTS customer_rfm_scores;

CREATE TABLE customer_rfm_scores AS
WITH customer_rfm AS (
    SELECT
        CustomerID,
        DATEDIFF('2011-12-10', MAX(InvoiceDate)) AS recency_days,
        COUNT(DISTINCT Invoice)                   AS frequency,
        SUM(Revenue)                              AS monetary
    FROM ecommerce_churn
    GROUP BY CustomerID
),
rfm_scored AS (
    SELECT
        CustomerID,
        recency_days,
        frequency,
        monetary,
        6 - NTILE(5) OVER (ORDER BY recency_days ASC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)        AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)         AS m_score
    FROM customer_rfm
)
SELECT
    CustomerID,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CONCAT(r_score, f_score, m_score) AS rfm_cell
FROM rfm_scored;

-- check
SELECT * FROM customer_rfm_scores ORDER BY monetary DESC LIMIT 10;



-- STEP 3b: Add segment column directly into saved table

-- WHY: Power BI should import a flat table with segment already
-- baked in, not recompute CASE WHEN logic in DAX. Keeps the SQL
-- layer as single source of truth for business logic.

ALTER TABLE customer_rfm_scores ADD COLUMN rfm_total INT;
ALTER TABLE customer_rfm_scores ADD COLUMN segment VARCHAR(20);

SET SQL_SAFE_UPDATES = 0;
UPDATE customer_rfm_scores
SET
    rfm_total = r_score + f_score + m_score,
    segment = CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3                  THEN 'Loyal'
        WHEN r_score <= 2 AND f_score >= 3                  THEN 'At-Risk'
        WHEN r_score <= 2 AND f_score <= 2                  THEN 'Lost'
        ELSE 'Needs Attention'
    END;

-- check
SELECT segment, COUNT(*) AS customers, SUM(monetary) AS segment_revenue
FROM customer_rfm_scores
GROUP BY segment
ORDER BY segment_revenue DESC;

