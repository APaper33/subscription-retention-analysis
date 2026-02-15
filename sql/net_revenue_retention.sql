-- NRR - it measures how much revenue you retain from existing customers, including expansion and excluding new customers

-- NRR = (MRR start − MRR churned + MRR expansion) / MRR start
-- NRR(M) = (MRR(M−1) − MRR_churn(M) + MRR_expansion(M)) / MRR(M−1)

WITH mrr AS (
    SELECT
        DATE_TRUNC('month', payment_date) AS month,
        SUM(amount) AS mrr
    FROM payments
    GROUP BY 1
),
last_payment AS (
    SELECT
        subscription_id,
        MAX(payment_date) AS last_payment_date
    FROM payments
    GROUP BY subscription_id
),
mrr_churned AS (
    SELECT
        DATE_TRUNC('month', lp.last_payment_date) + INTERVAL '1 month' AS month,
        SUM(p.amount) AS mrr_churned
    FROM last_payment lp
    JOIN payments p ON p.subscription_id = lp.subscription_id AND p.payment_date = lp.last_payment_date
    GROUP BY 1
)
SELECT
    c.month,
    m_prev.mrr AS mrr_start,
    c.mrr_churned,
    ROUND(1 - (c.mrr_churned / m_prev.mrr), 4) AS nrr
FROM mrr_churned c
JOIN mrr m_prev
    ON m_prev.month = c.month - INTERVAL '1 month'
ORDER BY c.month;
