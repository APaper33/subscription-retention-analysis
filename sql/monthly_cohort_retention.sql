-- Monthly Cohort Retention

WITH first_payment AS (
    SELECT
        s.user_id,
        MIN(p.payment_date) AS first_payment_date
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    GROUP BY s.user_id
),
payments_with_cohort AS (
    SELECT
        s.user_id,
        DATE_TRUNC('month', fp.first_payment_date) AS cohort_month,
        DATE_TRUNC('month', p.payment_date) AS activity_month
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    JOIN first_payment fp ON fp.user_id = s.user_id
),
cohort_activity AS (
    SELECT
        cohort_month,
        activity_month,
        COUNT(DISTINCT user_id) AS active_users
    FROM payments_with_cohort
    GROUP BY 1, 2
),
cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT user_id) AS cohort_users
    FROM payments_with_cohort
    GROUP BY 1
)
SELECT
    ca.cohort_month,
    ca.activity_month,
    (EXTRACT(YEAR FROM ca.activity_month) - EXTRACT(YEAR FROM ca.cohort_month)) * 12 +
    (EXTRACT(MONTH FROM ca.activity_month) - EXTRACT(MONTH FROM ca.cohort_month)) AS months_since_start,
    ca.active_users,
    cs.cohort_users,
    ROUND(ca.active_users::numeric / cs.cohort_users, 4) AS retention_rate
FROM cohort_activity ca
JOIN cohort_size cs ON ca.cohort_month = cs.cohort_month
ORDER BY ca.cohort_month, months_since_start;
