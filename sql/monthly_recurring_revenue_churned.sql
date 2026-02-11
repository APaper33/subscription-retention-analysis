-- MRR churned - Quanta revenue perdi ogni mese? 
-- MRR churned in un mese = revenue degli utenti che pagavano prima e non pagano più dopo quel mese

WITH last_payment AS (
    SELECT
        subscription_id,
        MAX(payment_date) AS last_payment_date
    FROM payments
    GROUP BY subscription_id
)
SELECT
    DATE_TRUNC('month', last_payment_date) + INTERVAL '1 month' AS churn_month,
    SUM(p.amount) AS mrr_churned
FROM last_payment lp
JOIN payments p ON p.subscription_id = lp.subscription_id AND p.payment_date = lp.last_payment_date
GROUP BY 1
ORDER BY 1;
