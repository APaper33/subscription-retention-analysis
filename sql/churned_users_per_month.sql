-- Churned Users per Month

WITH last_payment AS (
    SELECT
        s.user_id,
        MAX(p.payment_date) AS last_payment_date
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    GROUP BY s.user_id
)
SELECT
    DATE_TRUNC('month', last_payment_date) AS month,
    COUNT(*) AS churned_users
FROM last_payment
GROUP BY 1
ORDER BY 1;
