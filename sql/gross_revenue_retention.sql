-- GRR - GRR misura quanta revenue trattieni dai clienti esistenti, ignorando: nuovi clienti, expansion

-- GRR(M) = (MRR_start − MRR_churned_M - MRR_downgrade) / MRR_start
-- GRR(M) = (MRR(M-1) − MRR_churn(M) - MRR_downgrade) / MRR(M−1)

-- Tradotto: se all’inizio del mese avevo 100k e ne perdo 8k → GRR = 92%
-- GRR del mese M usa:
-- Denominatore → MRR all’inizio di M → che in pratica è MRR totale del mese M−1
-- Numeratore (perdita) → MRR churned durante M → cioè la revenue che smette di esistere a fine M
-- In questo caso MRR_downgrade = 0

-- Gross significa:
-- ignora tutto ciò che aumenta la revenue
-- considera solo ciò che perdi
-- Quindi:
-- downgrade → conta come perdita
-- churn → conta come perdita
-- upgrade → ignorato
-- nuovi clienti → ignorati

-- Definizione operativa
-- GRR indica quanta revenue ricorrente mantieni dai clienti esistenti in un periodo, 
-- ignorando qualsiasi crescita interna (upgrade, upsell).
-- Lettura diretta:
-- 100% → nessuna perdita di fatturato
-- 95% → perdi il 5% della revenue nel periodo
-- 90% → perdi il 10%; senza crescita esterna sei in declino rapido
-- Cosa sta dicendo davvero:
-- Misura quanto il prodotto riesce a trattenere valore
-- Isola solo le perdite (churn + downgrade)
-- Non può essere “salvata” da upsell o marketing
-- Come usarla:
-- GRR alta e stabile → prodotto solido
-- GRR bassa o volatile → problema strutturale (fit, pricing, qualità)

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
    ROUND(1 - (c.mrr_churned / m_prev.mrr), 4) AS grr
FROM mrr_churned c
JOIN mrr m_prev
    ON m_prev.month = c.month - INTERVAL '1 month'
ORDER BY c.month;
