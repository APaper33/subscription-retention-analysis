-- MRR - Quanto fatturi ogni mese da abbonamenti attivi? 
-- MRR = somma dei pagamenti ricorrenti effettuati in un mese.

SELECT
    DATE_TRUNC('month', payment_date) AS month,
    SUM(amount) AS mrr
FROM payments
GROUP BY 1
ORDER BY 1;
