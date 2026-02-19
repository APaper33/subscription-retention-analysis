# Subscription Service Retention & Revenue Analysis (PostgreSQL + Python)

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
- WSL
- PostgreSQL (data storage and SQL analytics)
- SQL 
- Python (pandas, matplotlib, sqlalchemy)
- Git / Github

## Database Schema
The schema.sql file defines the relational structure of the database. It contains:
- Table creation statements
- Primary keys
- Foreign key constraints
- Data types and relationships between entities

This file is executed in PostgreSQL to initialize the database before importing the CSV data.

Example execution: 

psql -U <username> -d <databse_name> -f sql/schema.sql

After the schema is created, raw CSV files are imported using PostgreSQL's \copy command.

In the payments table, payment_id is defined as SERIAL PRIMARY KEY. This allows PostgreSQL to automatically generate a unique incremental identifier for each row during insertion, avoiding potential duplicate key conflicts during bulk import.

## General Definitions
### Cohort 
A cohort is a group of customers who share a common starting event within the same time
period (e.g., first signup, first purchase).

Cohorts are used to track and compare behavior over time while controlling for differences
in acquisition date.

### Retention
Retention measures the proportion of customers from a given cohort who remain active after a
specified period of time.

Formula:
Retention(t) = Active customers from the cohort at time t / Initial customers in the cohort

Retention evaluates the ability of a product or business to keep customers over time.

### Churn
Churn measures the proportion of customers lost during a specific time interval.

Formula:
Churn = Customers lost during the period / Customers at the start of the period

Churn quantifies customers attrition and represents the inverse perspective of retention for
the same time frame.

## SQL Analysis
### Monthly Active Users (MAU)
Number of distinct customers who made at least one payment in a given month.

Represents the active customer base over time and serves as a reference denominator for
churn calculations.

### Monthly Churn Rate 
Percentage of customers who churned in a given month relative to the number of active customers in the previous month.

Quantify customer loss.

Formula: 

monthly churn rate = churned customers in month M / active customers in month M-1

SQL Logic:
- Calculate churned customers per month by identifying each customer’s last payment date and
aggregating customers by the month of their last payment.
- Divide the number of churned customers in month M by the number of active customers in month M-1.

### Monthly Cohort Retention
Percentage of customers from a specific cohort (customers who made their first payment in 
the same month) who remain active in each subsequent month.

It shows how well a product retains customers over time by tracking the continued activity of
the same group of customers across months.

Formula: 

monthly cohort retention = active customers from cohort c in month M / cohort c size

SQL Logic:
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

SQL Logic:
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

SQL Logic: 
- Same as GRR, since no expansion or downgrade is present in the dataset and GRR = NRR.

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
### Monthly Active Users (MAU)
- Initial growth phase driven by new customer accumulation.
- Stabilization period.
- Structural decline starting mid-2023.

The decline indicates that churn systematically exceeds new customer acquisition.

### Monthly Churn Rate Over Time
- Gradual increase over time.
- Strong acceleration starting mid/late-2023.
- Peak values approaching extreme levels in the final months.

As MAU declines, the denominator "active customers in month M-1" shrinks.

The rising churn rate confirms retention weakness.

### Cohort Retention Heatmap
- All cohorts start at 100% by definition.
- Retention decays steadily over time.
- No newer cohort outperforms earlier ones.

This indicates weak retention mechanics, and its decay is consistent with rising churn and
declining MAU.

### Net Revenue Retention (NRR)
- NRR remains below below 100% throughout.
- Progressive deterioration over time.
- Sharp drop in final months.

Since no expansion revenue is modeled, NRR strictly reflects revenue loss due to churn.

## Boundary Effects
The sharp spikes or drops observed in the final months of the analysis are due to the fixed
end date of the dataset, which affects all metrics based on month-to-month comparisons. As
the observation window closes, the active customer base shrinks mechanically and some
customers appear as churned simply because no future data is available. This leads to
amplified movements in churn rate, MAU, and NRR that reflect dataset boundaries rather than
additional behavioral changes.

## Overall Consistency
All four analyses are internally consistent and the metrics collectively describe a
subscription system with deteriorating retention and no compensating growth mechanism.
