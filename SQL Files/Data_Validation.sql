create database credit_card_fraud

DROP TABLE FRAUD_TRANSACTIONS 

create table fraud_transactions(
transaction_id INTEGER NOT NULL,
amount_usd NUMERIC(12,2) NOT NULL,
merchant_category TEXT NOT NULL,
card_type TEXT NOT NULL,
auth_method	TEXT NOT NULL,
channel	TEXT NOT NULL,
device_type	TEXT NOT NULL,
is_foreign_transaction BOOLEAN NOT NULL,
hours_since_last_txn NUMERIC(10,2) NOT NULL,
txn_count_last_24h INTEGER NOT NULL,
distance_from_home_km NUMERIC(10,2)	NOT NULL,
card_age_months	INTEGER	NOT NULL,
customer_age SMALLINT NOT NULL,
account_balance_usd	NUMERIC(14,2) NOT NULL,
is_new_merchant	BOOLEAN	NOT NULL,
used_vpn BOOLEAN NOT NULL,
ip_country_mismatch	BOOLEAN	NOT NULL,
billing_shipping_mismatch BOOLEAN NOT NULL,
cvv_retry_count	INTEGER	NOT NULL,
velocity_score	NUMERIC(10,4) NOT NULL,
time_of_day_hour SMALLINT NOT NULL,
day_of_week	SMALLINT NOT NULL,
is_ai_generated_scam_attempt BOOLEAN NOT NULL,
merchant_risk_score	NUMERIC(10,4) NOT NULL,
prior_disputes INTEGER NOT NULL,
is_fraud INTEGER NOT NULL
);

-- DATA UNDERSTANDING
SELECT COUNT(*) AS total_transactions,
    COUNT(DISTINCT transaction_id) AS unique_transactions,
    COUNT(*) - COUNT(DISTINCT transaction_id) AS duplicate_transaction_ids,
    COUNT(*) FILTER (WHERE is_fraud = 1)
        AS fraudulent_transactions,
    COUNT(*) FILTER (WHERE is_fraud = 0) AS legitimate_transactions
FROM fraud_transactions;

-- OVERALL FRAUD RATE
SELECT COUNT(*) AS total_transactions,
SUM(is_fraud) AS fraud_cases,
COUNT(*) - SUM(is_fraud) AS legitimate_cases,
ROUND(SUM(is_fraud)::NUMERIC/ NULLIF(COUNT(*), 0) * 100, 2) AS fraud_rate_percentage
FROM fraud_transactions;

-- TRANSACTION AMOUNT OVERVIEW
SELECT
    ROUND(MIN(amount_usd)::NUMERIC, 2) AS min_amount,
    ROUND(MAX(amount_usd)::NUMERIC, 2) AS max_amount,
    ROUND(AVG(amount_usd)::NUMERIC, 2) AS avg_amount,
    ROUND(PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY amount_usd)::NUMERIC,
        2) AS median_amount,
    ROUND(SUM(amount_usd)::NUMERIC, 2) AS total_transaction_value
FROM fraud_transactions;

-- FRAUDULENT TRANSACTION FINANCIAL IMPACT
SELECT COUNT(*) AS fraud_transactions,
    ROUND(SUM(amount_usd)::NUMERIC, 2)
        AS total_fraud_transaction_value,
    ROUND(AVG(amount_usd)::NUMERIC, 2)
        AS average_fraud_amount,
    ROUND(MAX(amount_usd)::NUMERIC, 2)
        AS highest_fraud_amount
FROM FRAUD_TRANSACTIONS
WHERE is_fraud = 1;

--DATA QUALITY CHECKS
SELECT COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE transaction_id IS NULL
    ) AS null_transaction_ids,
    COUNT(*) FILTER (
        WHERE amount_usd IS NULL
    ) AS null_amounts,
    COUNT(*) FILTER (
        WHERE merchant_category IS NULL
    ) AS null_merchant_categories,
    COUNT(*) FILTER (
        WHERE is_fraud IS NULL
    ) AS null_fraud_labels,
    COUNT(*) FILTER (
        WHERE amount_usd < 0
    ) AS negative_amounts
FROM FRAUD_TRANSACTIONS;