-- WHICH TRANSACTION CHARACTERISTICS CONSISTENTLY DIFFER BETWEEN FRAUDULENT AND LEGITIMATE TRANSACTIONS?
SELECT is_fraud,
    COUNT(*) AS transaction_count,
    ROUND(AVG(amount_usd)::NUMERIC, 2)
        AS avg_amount,
    ROUND(AVG(hours_since_last_txn)::NUMERIC, 2)
        AS avg_hours_since_last_txn,
    ROUND(AVG(txn_count_last_24h)::NUMERIC, 2)
        AS avg_txn_count_24h,
    ROUND(AVG(cvv_retry_count)::NUMERIC, 2)
        AS avg_cvv_retries,
    ROUND(AVG(velocity_score)::NUMERIC, 2)
        AS avg_velocity_score,
    ROUND(AVG(merchant_risk_score)::NUMERIC, 2)
        AS avg_merchant_risk,
    ROUND(AVG(prior_disputes)::NUMERIC, 2)
        AS avg_prior_disputes
FROM fraud_transactions
GROUP BY is_fraud
ORDER BY is_fraud;

-- WHICH MERCHANT CATEGORY HAS THE HIGHEST NUMBER OF FRAUD RATES
SELECT
    merchant_category,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(SUM(is_fraud)::NUMERIC/ COUNT(*) * 100, 2) AS fraud_rate
FROM fraud_transactions
GROUP BY merchant_category
ORDER BY fraud_rate DESC;

-- FRAUD RATE BY AUTHENTICATION METHOD
SELECT auth_method,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY auth_method
ORDER BY fraud_rate DESC;

-- INVESTIGATE WHETHER FRAUD PATTERNS VARY BY CARD TYPE AND TRANSACTION CHANNEL
SELECT card_type, channel,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(SUM(is_fraud)::NUMERIC/ COUNT(*) * 100, 2) AS fraud_rate
FROM fraud_transactions
GROUP BY card_type, channel
ORDER BY fraud_rate DESC;

-- DETERMINE WHETHER AI-GENERATED SCAM INDICATOR IS ASSOCIATED WITH HIGHER OBSERVED FRAUD RATES
SELECT is_ai_generated_scam_attempt,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(SUM(is_fraud)::NUMERIC/ COUNT(*) * 100, 2) AS fraud_rate
FROM fraud_transactions
GROUP BY is_ai_generated_scam_attempt
ORDER BY fraud_rate DESC;
