import pandas as pd
import numpy as np
import xgboost as xgb
import joblib
import os

print("Spinning up Financial Forge XGBoost Pipeline...")

# 1. Generate Synthetic Dataset (10,000 users)
np.random.seed(42)
n_samples = 10000

# Features:
# - salary_credits_monthly: 1, 2, or 0 credits per month.
# - median_balance: 500 to 1,500,000 INR
# - emi_bounce_rate_6m: 0 to 5 bounces
# - cbdc_utilization_ratio: 0.0 to 1.0 (How much e-Rupee they use)
# 
# Target: 'stable_credit_score' (300 to 900)

salary = np.random.choice([0, 1, 2], size=n_samples, p=[0.1, 0.8, 0.1])
med_balance = np.random.lognormal(mean=10, sigma=1.5, size=n_samples)
med_balance = np.clip(med_balance, 500, 1500000)
emi_bounces = np.random.choice([0, 1, 2, 3, 4, 5], size=n_samples, p=[0.7, 0.15, 0.08, 0.04, 0.02, 0.01])
cbdc_util = np.random.uniform(0.0, 1.0, size=n_samples)

df = pd.DataFrame({
    'salary_credits': salary,
    'median_balance': med_balance,
    'emi_bounces': emi_bounces,
    'cbdc_utilization': cbdc_util
})

# Engineer Target Variable Logic:
# Base 650. Bounces destroy score. Salary drives up. CBDC provides a slight boost.
target = 650 + (df['salary_credits'] * 25) + (df['cbdc_utilization'] * 40) - (df['emi_bounces'] * 60) + (np.log1p(df['median_balance']) * 5)
df['target_score'] = np.clip(target, 300, 900)

print(f"Generated DataFrame shape: {df.shape}")

X = df[['salary_credits', 'median_balance', 'emi_bounces', 'cbdc_utilization']]
y = df['target_score']

# 2. Train XGBoost Model
print("Training XGBRegressor...")
model = xgb.XGBRegressor(
    n_estimators=100,
    learning_rate=0.05,
    max_depth=4,
    objective='reg:squarederror'
)

model.fit(X, y)

# 3. Export to Joblib Binary
output_path = os.path.join(os.path.dirname(__file__), 'rupeeforge_cb_v1.joblib')
joblib.dump(model, output_path)

print(f"Success! Model binary exported to: {output_path}")
