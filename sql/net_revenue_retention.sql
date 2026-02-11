-- NRR - Domanda a cui risponde: Dai clienti che avevo all’inizio del mese, oggi fatturo di più o di meno?
-- A differenza della GRR: 
-- include expansion, downgrade, churn
-- esclude nuovi clienti

-- NRR = (MRR start − MRR churned + MRR expansion) / MRR start
-- NRR(M) = (MRR(M−1) − MRR_churn(M) + MRR_expansion(M)) / MRR(M−1)

-- Nel tuo dataset:
-- non hai piani che cambiano nel tempo
-- non hai upgrade/downgrade espliciti
-- Quindi:
-- expansion = 0
-- Risultato pratico: NRR = GRR

-- Questo non è un problema. È una limitazione dichiarabile nel README.

-- Definizione operativa
-- NRR indica se i clienti esistenti valgono più o meno nel tempo, considerando:
-- churn
-- downgrade
-- upgrade / expansion
-- Lettura diretta:
-- < 100% → perdi valore sui clienti esistenti
-- = 100% → mantieni esattamente lo stesso valore
-- > 100% → cresci senza nuovi clienti
-- Cosa sta dicendo davvero:
-- Misura la capacità di crescere dall’interno
-- Combina qualità del prodotto + pricing + upsell
-- È la metrica preferita da investitori e leadership
-- Come usarla:
-- NRR > 100% → crescita sana
-- NRR alta ma GRR bassa → crescita fragile
-- NRR alta e GRR alta → prodotto eccellente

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
