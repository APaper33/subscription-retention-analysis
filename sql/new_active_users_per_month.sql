-- New Active Users per Month

WITH first_payment AS (
    SELECT
        s.user_id,
        MIN(p.payment_date) AS first_payment_date
    FROM payments p
    JOIN subscriptions s ON p.subscription_id = s.subscription_id
    GROUP BY s.user_id
)
SELECT
    DATE_TRUNC('month', first_payment_date) AS month,
    COUNT(*) AS new_active_users
FROM first_payment
GROUP BY 1
ORDER BY 1;
