-- COMPARE FRAUD RATES FOR DOMESTIC AND FOREIGN TRANSACTIONS
SELECT is_foreign_transaction,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUNND(SUM(is_fraud)::NUMERIC/ COUNT(*) * 100, 2) AS fraud_rate
FROM fraud_transactions
GROUP BY is_foreign_transaction
ORDER BY fraud_rate DESC;

-- EVALUATE THE RELATIONSHIP BETWEEN VPN USAGE AND FRAUDULENT ACTIVITY
SELECT
    used_vpn,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(SUM(is_fraud)::NUMERIC/ COUNT(*) * 10), 2) AS fraud_rate
FROM fraud_transactions
GROUP BY used_vpn
ORDER BY fraud_rate DESC;

-- INVESTIGATE WHETHER GEOGRAPHICAL INCONSISTENCIES ARE ASSOCIATED WITH HIGHER FRAUD RATES
SELECT
    ip_country_mismatch,
    billing_shipping_mismatch,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY
    ip_country_mismatch,
    billing_shipping_mismatch
ORDER BY fraud_rate DESC;

-- HOW OBSERVED FRAUD RATES CHANGE AS MULTIPLE SUSPICIOUS INDICATORS APPEAR TOGETHER
WITH risk_indicators AS ( 
    SELECT
        transaction_id,
        is_fraud,
        (CASE WHEN used_vpn = TRUE THEN 1 ELSE 0 END
            +
         CASE WHEN ip_country_mismatch = TRUE THEN 1 ELSE 0 END
            +
         CASE WHEN billing_shipping_mismatch = TRUE THEN 1 ELSE 0 END
        ) AS risk_indicator_count
    FROM fraud_transactions
)
SELECT
    risk_indicator_count,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM risk_indicators
GROUP BY risk_indicator_count
ORDER BY risk_indicator_count;
