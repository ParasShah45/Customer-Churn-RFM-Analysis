
-- STEP 4: Customer Segmentation (Champions / Loyal / At-Risk / Lost / Needs Attention)

-- WHY this matters for the business story:
-- Raw RFM scores (e.g. '532') mean nothing to a stakeholder.
-- Bucketing into named tiers turns the analysis into an action list:
--   Champions/Loyal  -> protect & upsell
--   At-Risk          -> the revenue-at-risk pool, target with retention offers
--   Lost             -> low recovery priority, don't waste budget here
--   Needs Attention  -> send ads and attract
--
-- Input: customer_rfm_scores (built in 3_save_rfm_tabel.sql)
-- Output: same table + rfm_total, rfm_code, segment label

USE ecommerce_churn;

SELECT
    CustomerID,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score)      AS rfm_total,
    CONCAT(r_score, f_score, m_score)  AS rfm_code,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3                  THEN 'Loyal'
        WHEN r_score <= 2 AND f_score >= 3                  THEN 'At-Risk'
        WHEN r_score <= 2 AND f_score <= 2                  THEN 'Lost'
        ELSE 'Needs Attention'
    END AS segment
FROM customer_rfm_scores
ORDER BY rfm_total DESC;