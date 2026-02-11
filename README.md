# Subscription Retention Analysis (PostgreSQL + Python)

## Project Overview
This project analyzes customer retention, churn and revenue dynamics for a subscription-based business. 
The goal is to demonstrate:
- relational data modeling
- advanced SQL queries
- realistic business KPIs
- visualize data to understand how customer behavior evolves over time

## Dataset
The dataset simulates a more realistic subscription-based business, it was generated via Python, and consists of three tables:
- users_raw: user_id, signup_date, country
- subscriptions_raw: subscription_id, user_id, start_date, end_date, plan_type
- payments_raw: subscription_id, payment_date, amount

The data intentionally includes realistic behavior such as churn and multiple subscriptions per customer. 

The dataset spans January 2022 - December 2023. 

## Project Structure 
```text
data/
  raw/                      # Raw CSV data
    users_raw.csv
    subscriptions_raw.csv
    payments_raw.csv
sql/
  monthly_active_users.sql          # Analysis queries
  new_active_users_per_month.sql
  monthly_recurring_revenue.sql
  churned_users_per_month.sql
  monthly_recurring_revenue_churned.sql
  monthly_churn_rate.sql
  monthly_cohort_retention.sql
  gross_revenue_retention.sql
  net_revenue_retention.sql
  schema.sql                        # Database schema
src/
  analysis.py               # Python analysis script
  generate_data.py          # Database-generate script
output/
  monthly_active_users.png
  churn_rate_over_time.png      
  cohort_retention_heatmap.png
  nrr_over_time.png
README.md  
```

## Tools & Technologies
- PostgreSQL (data storage and SQL analytics)
- SQL 
- Python (pandas, matplotlib, sqlalchemy)
- Git / Github

## Database Schema


## SQL Analysis
### Monthly Active Users (MAU)
Number of distinct customers who made at least one payment in a given month.

Represents the active customer base over time and serves as a reference denominator for
churn calculations.

### Monthly Churn Rate 
Percentage of customers who churned in a given month relative to the number of active customers in the previous month.

Quantify customer loss.

Formula: monthly churn rate = churned customers in month M / active customers in month M-1

SQL Logic:
- Calculate churned users per month by identifying each user’s last payment date and
aggregating users by the month of their last payment.
- Divide the number of churned customers in month M by the number of active customers in month M-1.

### Monthly Cohort Retention
Percentage of customers from a specific cohort (customers who made their first payment in 
the same month) who remain active in each subsequent month.

It shows how well a product retains customers over time by tracking the continued activity of
the same group of customers across months.

Formula: 

monthly cohort retention = active customers from cohort c in month M / cohort c size

SQL Logic
- Assign each customer to a cohort based on first payment date.
- For each cohort, calculate its size and track its activity on subsequent months.
- For each cohort and month M, divide the number of active customers in month M by the
initial cohort size.

### Gross Revenue Retention 
Percentage of recurring revenue retained from existing customers over time, excluding any
expansion revenue and excluding new customers.

It measures how much revenue is preserved from the same group of customers between two
consecutive months, accounting only for churn and downgrade.

Formula:
     
GRR(M) = (MRR(M-1) − MRR_churn(M) - MRR_downgrade) / MRR(M−1)

where MRR = Monthly Recurring Revenue.

In this specific case MRR_downgrade = 0. 

SQL Logic
- Calculate total MRR for each month by summing payments grouped by month.
- Identify the last payment date for each subscription.
- Assign churned MRR to the month following the last payment date.
- Aggregate churned MRR by month.
- For each month M, compute GRR as 1 − (MRR_churn(M) / MRR(M−1)).

### Net Revenue Retention 
Percentage of recurring revenue retained from existing customers over time, including
expansion revenue and excluding new customers.

It measures the net revenue evolution of the same customer base between two consecutive
months, accounting for churn, contraction, and expansion.

Formula:

NRR(M) = (MRR(M−1) − MRR_churn(M) + MRR_expansion) / MRR(M−1)

where MRR = Monthly Recurring Revenue.

In this specific case MRR_expansion = 0, therefore: NRR = GRR

SQL Logic 
- Same as GRR since no expansion or downgrade is present in the dataset and GRR = NRR.

## Python Analysis & Visualization
The following plots are generated using matplotlib and saved as files:
- Monthly Active Users over time
- Monthly Churn Rate over time
- Monthly Cohort Retention heatmap
- Net Revenue Retention over time

## Example Output
![Monthly Active Users over time](output/monthly_active_users.png)

![Monthly Churn Rate over time](output/churn_rate_over_time.png)

![Monthly Cohort Retention heatmap](output/cohort_retention_heatmap.png)

![Net Revenue Retention over time](output/nrr_over_time.png)

## Key Takeaways
