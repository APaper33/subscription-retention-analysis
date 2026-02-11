-- Monthly active users

SELECT
    DATE_TRUNC('month', p.payment_date) AS month,
    COUNT(DISTINCT s.user_id) AS monthly_active_users
FROM payments p
JOIN subscriptions s ON p.subscription_id = s.subscription_id
GROUP BY 1
ORDER BY 1;
