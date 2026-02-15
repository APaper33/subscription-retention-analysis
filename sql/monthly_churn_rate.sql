-- Monthly Churn Rate

WITH mau AS (
    SELECT
        DATE_TRUNC('month', p.payment_date) AS month,
        COUNT(DISTINCT s.user_id) AS active_users
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    GROUP BY 1
),
last_payment AS (
    SELECT
        s.user_id,
        MAX(p.payment_date) AS last_payment_date
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    GROUP BY s.user_id
),
churn AS (
    SELECT
        DATE_TRUNC('month', last_payment_date) AS month,
        COUNT(*) AS churned_users
    FROM last_payment
    GROUP BY 1
)
SELECT
    c.month,
    c.churned_users,
    m_prev.active_users AS active_users_prev_month,
    ROUND(
        c.churned_users::numeric / m_prev.active_users,
        4
    ) AS monthly_churn_rate
FROM churn c
JOIN mau m_prev ON m_prev.month = c.month - INTERVAL '1 month'
ORDER BY c.month;

