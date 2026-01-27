import pandas as pd
import numpy as np
from datetime import datetime, timedelta

np.random.seed(42)

# ------------------------
# PARAMETRI GLOBALI
# ------------------------
N_USERS = 1000
START_DATE = datetime(2022, 1, 1)
END_DATE = datetime(2023, 12, 31)

COUNTRIES = ["NL", "DE", "UK", "FR", "Other"]
COUNTRY_WEIGHTS = [0.35, 0.25, 0.2, 0.1, 0.1]

PLANS = {
    "Basic": {"price": 20, "monthly_churn": 0.12},
    "Standard": {"price": 40, "monthly_churn": 0.07},
    "Premium": {"price": 80, "monthly_churn": 0.04},
}

PLAN_WEIGHTS = [0.5, 0.35, 0.15]

# ------------------------
# USERS
# ------------------------
signup_dates = pd.to_datetime(
    np.random.choice(
        pd.date_range(START_DATE, END_DATE, freq="D"),
        size=N_USERS,
        replace=True
    )
)

users = pd.DataFrame({
    "user_id": range(1, N_USERS + 1),
    "signup_date": signup_dates,
    "country": np.random.choice(COUNTRIES, size=N_USERS, p=COUNTRY_WEIGHTS)
})

# ------------------------
# SUBSCRIPTIONS
# ------------------------
subscriptions = []
sub_id = 1

for _, user in users.iterrows():
    n_subs = np.random.choice([1, 2], p=[0.8, 0.2])
    start = user.signup_date + timedelta(days=np.random.randint(0, 30))

    for _ in range(n_subs):
        plan = np.random.choice(list(PLANS.keys()), p=PLAN_WEIGHTS)
        churn_prob = PLANS[plan]["monthly_churn"]

        duration_months = np.random.geometric(churn_prob)
        duration_days = int(duration_months * 30)

        end = start + timedelta(days=duration_days)
        if end > END_DATE:
            end = None

        subscriptions.append({
            "subscription_id": sub_id,
            "user_id": user.user_id,
            "start_date": start,
            "end_date": end,
            "plan_type": plan
        })

        sub_id += 1

        if end is None:
            break

        start = end + timedelta(days=np.random.randint(60, 150))

subscriptions = pd.DataFrame(subscriptions)

# ------------------------
# PAYMENTS
# ------------------------
payments = []

for _, sub in subscriptions.iterrows():
    last_date = END_DATE if sub.end_date is None else sub.end_date
    current = sub.start_date

    while current <= last_date:
        payments.append({
            "subscription_id": sub.subscription_id,
            "payment_date": current,
            "amount": PLANS[sub.plan_type]["price"]
        })
        current += timedelta(days=30)

payments = pd.DataFrame(payments)

# ------------------------
# SPORCO CONTROLLATO (solo subscriptions)
# ------------------------
n_dirty = int(0.015 * len(subscriptions))
dirty_idx = np.random.choice(subscriptions.index, n_dirty, replace=False)
subscriptions.loc[dirty_idx, "end_date"] = (
    subscriptions.loc[dirty_idx, "start_date"] - timedelta(days=10)
)

# ------------------------
# EXPORT
# ------------------------
users.to_csv("../data/raw/users_raw.csv", index=False)
subscriptions.to_csv("../data/raw/subscriptions_raw.csv", index=False)
payments.to_csv("../data/raw/payments_raw.csv", index=False)
