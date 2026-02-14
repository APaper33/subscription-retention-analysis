import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.ticker as mtick
from sqlalchemy import create_engine

# Connect to PostgreSQL 
engine = create_engine("postgresql://max:max123@localhost/retention_analysis")

# Monthly active users (MAU) query
query_mau = """
SELECT
    DATE_TRUNC('month', p.payment_date) AS month,
    COUNT(DISTINCT s.user_id) AS monthly_active_users
FROM payments p
JOIN subscriptions s ON p.subscription_id = s.subscription_id
GROUP BY 1
ORDER BY 1;
"""

df_mau = pd.read_sql_query(query_mau, engine)

# Plot MAU
plt.figure()
plt.plot(df_mau["month"], df_mau["monthly_active_users"])
plt.xticks(rotation=45, ha="right")
plt.xlabel("Month")
plt.ylabel("Monthly Active Users")
plt.title("Monthly Active Users Over Time")
plt.tight_layout()

# Save figure
plt.savefig("output/monthly_active_users.png", bbox_inches="tight")
plt.close()

#-------------------------------------------------------------------

# Monthly churn rate query 
query_mcr = """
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
"""

df_mcr = pd.read_sql_query(query_mcr, engine)

plt.figure()
plt.plot(df_mcr["month"], df_mcr["monthly_churn_rate"])
plt.gca().yaxis.set_major_formatter(mtick.PercentFormatter(1.0))
plt.xticks(rotation=45, ha="right")
plt.xlabel("Month")
plt.ylabel("Monthly Churn Rate")
plt.title("Monthly Churn Rate Over Time")
plt.savefig("output/churn_rate_over_time.png", bbox_inches="tight")
plt.close()

#----------------------------------------------------------------------

# Cohort retention heatmap
query_retention = """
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
"""

df_retention = pd.read_sql_query(query_retention, engine)

pivot = df_retention.pivot(
    index="cohort_month",
    columns="months_since_start",
    values="retention_rate"
)

plt.figure()
im = plt.imshow(pivot, aspect="auto")
cbar = plt.colorbar(im)
cbar.set_label("Retention Rate")
cbar.ax.yaxis.set_major_formatter(mtick.PercentFormatter(1.0))
plt.xlabel("Months Since Start")
plt.ylabel("Cohort Month")
plt.title("Monthly Cohort Retention Heatmap")
plt.savefig("output/cohort_retention_heatmap.png", bbox_inches="tight")
plt.close()

#--------------------------------------------------------------------------

# NRR over time
query_nrr = """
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
"""

df_nrr = pd.read_sql_query(query_nrr, engine)

plt.figure()
plt.plot(df_nrr["month"], df_nrr["nrr"])
plt.gca().yaxis.set_major_formatter(mtick.PercentFormatter(1.0))
plt.xticks(rotation=45, ha="right")
plt.xlabel("Month")
plt.ylabel("Net Revenue Retention")
plt.title("Net Revenue Retention Over Time")
plt.savefig("output/nrr_over_time.png", bbox_inches="tight")
plt.close()
