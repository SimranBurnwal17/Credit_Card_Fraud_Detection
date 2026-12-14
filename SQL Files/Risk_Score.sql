-- ASSIGNING A RISK SCORE BETWEEN 0 AND 7 TO EACH TRANSACTION
WITH risk_scoring AS (
    SELECT
        transaction_id,
        amount_usd,
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2
                 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5
                 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70
                 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction = TRUE
                 THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn = TRUE
                 THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch = TRUE
                 THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch = TRUE
                 THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
)
SELECT
    transaction_id,
    amount_usd,
    risk_score,
    is_fraud
FROM risk_scoring
ORDER BY risk_score DESC;

-- CONVERT NUMERICAL SCORES INTO RISK LEVEL CATEGORIES
WITH risk_scoring AS (
    SELECT
        transaction_id,
        amount_usd,
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2
                 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5
                 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70
                 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction
                 THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn
                 THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch
                 THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch
                 THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
)
SELECT
    transaction_id,
    amount_usd,
    risk_score,
    CASE
        WHEN risk_score >= 4
            THEN 'High Risk'
        WHEN risk_score >= 2
            THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_category,
    is_fraud
FROM risk_scoring
ORDER BY risk_score DESC;

-- DETERMINE WHETHER HIGH RISK TRANSACTIONS ACTUALLY HAVE HIGHER OBSERVED FRAUD RATES
WITH risk_scoring AS (
    SELECT
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2
                 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5
                 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70
                 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction
                 THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn
                 THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch
                 THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch
                 THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
)
SELECT
    CASE
        WHEN risk_score >= 4 THEN 'High Risk'
        WHEN risk_score >= 2 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_category,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate,
    ROUND(
        SUM(amount_usd)::NUMERIC,
        2
    ) AS transaction_value
FROM (
    SELECT
        is_fraud,
        amount_usd,
        (
            CASE WHEN cvv_retry_count >= 2 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
) scored
GROUP BY risk_category
ORDER BY fraud_rate DESC;

-- IDENTIFY THE HIGHEST RISK TRANSACTIONS
SELECT
    transaction_id,
    amount_usd,
    merchant_category,
    auth_method,
    cvv_retry_count,
    txn_count_last_24h,
    merchant_risk_score,
    is_foreign_transaction,
    used_vpn,
    ip_country_mismatch,
    billing_shipping_mismatch,
    is_fraud
FROM fraud_transactions
WHERE
    (
        CASE WHEN cvv_retry_count >= 2 THEN 1 ELSE 0 END
        +
        CASE WHEN txn_count_last_24h >= 5 THEN 1 ELSE 0 END
        +
        CASE WHEN merchant_risk_score >= 70 THEN 1 ELSE 0 END
        +
        CASE WHEN is_foreign_transaction THEN 1 ELSE 0 END
        +
        CASE WHEN used_vpn THEN 1 ELSE 0 END
        +
        CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
        +
        CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
    ) >= 4
ORDER BY amount_usd DESC;
WITH scored AS (
    SELECT
        transaction_id,
        amount_usd,
        is_fraud,
        (
            CASE WHEN used_vpn THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
        ) AS risk_indicator_count
    FROM fraud_transactions
),
thresholds AS (
    SELECT generate_series(1, 3) AS threshold
),
evaluation AS (
    SELECT
        t.threshold,
        COUNT(*) FILTER (
            WHERE s.risk_indicator_count >= t.threshold
        ) AS flagged_transactions,
        COUNT(*) FILTER (
            WHERE s.risk_indicator_count >= t.threshold
              AND s.is_fraud = 1
        ) AS true_positives,
        COUNT(*) FILTER (
            WHERE s.risk_indicator_count >= t.threshold
              AND s.is_fraud = 0
        ) AS false_positives,
        COUNT(*) FILTER (
            WHERE s.risk_indicator_count < t.threshold
              AND s.is_fraud = 1
        ) AS false_negatives,
        COUNT(*) FILTER (
            WHERE s.risk_indicator_count < t.threshold
              AND s.is_fraud = 0
        ) AS true_negatives,
        SUM(s.amount_usd) FILTER (
            WHERE s.risk_indicator_count >= t.threshold
              AND s.is_fraud = 1
        ) AS fraud_value_captured
    FROM scored s
    CROSS JOIN thresholds t
    GROUP BY t.threshold
)
SELECT
    threshold,
    flagged_transactions,
    true_positives,
    false_positives,
    false_negatives,
    true_negatives,
    ROUND(
        true_positives::NUMERIC
        / NULLIF(true_positives + false_positives, 0) * 100,
        2
    ) AS precision_percentage,
    ROUND(
        true_positives::NUMERIC
        / NULLIF(true_positives + false_negatives, 0) * 100,
        2
    ) AS recall_percentage,
    ROUND(
        2.0 * true_positives
        / NULLIF(
            2 * true_positives
            + false_positives
            + false_negatives,
            0
        ) * 100,
        2
    ) AS f1_score_percentage,
    ROUND(
        flagged_transactions::NUMERIC
        / (SELECT COUNT(*) FROM fraud_transactions) * 100,
        2
    ) AS alert_coverage_percentage,
    ROUND(
        COALESCE(fraud_value_captured, 0)::NUMERIC,
        2
    ) AS fraud_value_captured
FROM evaluation
ORDER BY threshold;


WITH scored AS (
    SELECT
        transaction_id,
        amount_usd,
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
),
thresholds AS (
    SELECT generate_series(1, 7) AS threshold
),
evaluation AS (
    SELECT
        t.threshold,
        COUNT(*) FILTER (
            WHERE s.risk_score >= t.threshold
        ) AS flagged_transactions,
        COUNT(*) FILTER (
            WHERE s.risk_score >= t.threshold
              AND s.is_fraud = 1
        ) AS true_positives,
        COUNT(*) FILTER (
            WHERE s.risk_score >= t.threshold
              AND s.is_fraud = 0
        ) AS false_positives,
        COUNT(*) FILTER (
            WHERE s.risk_score < t.threshold
              AND s.is_fraud = 1
        ) AS false_negatives,
        COUNT(*) FILTER (
            WHERE s.risk_score < t.threshold
              AND s.is_fraud = 0
        ) AS true_negatives,
        SUM(s.amount_usd) FILTER (
            WHERE s.risk_score >= t.threshold
              AND s.is_fraud = 1
        ) AS fraud_value_captured
    FROM scored s
    CROSS JOIN thresholds t
    GROUP BY t.threshold
)
SELECT
    threshold,
    flagged_transactions,
    true_positives,
    false_positives,
    false_negatives,
    true_negatives,
    ROUND(
        true_positives::NUMERIC
        / NULLIF(true_positives + false_positives, 0) * 100,
        2
    ) AS precision_percentage,
    ROUND(
        true_positives::NUMERIC
        / NULLIF(true_positives + false_negatives, 0) * 100,
        2
    ) AS recall_percentage
    ROUND(
        2.0 * true_positives
        / NULLIF(
            2 * true_positives
            + false_positives
            + false_negatives,
            0
        ) * 100,
        2
    ) AS f1_score_percentage,
    ROUND(
        flagged_transactions::NUMERIC
        / (SELECT COUNT(*) FROM fraud_transactions) * 100,
        2
    ) AS alert_coverage_percentage,
    ROUND(
        COALESCE(fraud_value_captured, 0)::NUMERIC,
        2
    ) AS fraud_value_captured
FROM evaluation
ORDER BY threshold;


WITH scored AS (
    SELECT
        amount_usd,
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
)
SELECT
    COUNT(*) FILTER (
        WHERE risk_score >= 2 AND is_fraud = 0
    ) AS false_positive_transactions,
    ROUND(
        SUM(amount_usd) FILTER (
            WHERE risk_score >= 2 AND is_fraud = 0
        )::NUMERIC,
        2
    ) AS legitimate_transaction_value_flagged,
    COUNT(*) FILTER (
        WHERE risk_score >= 2 AND is_fraud = 1
    ) AS fraud_transactions_flagged,
    ROUND(
        SUM(amount_usd) FILTER (
            WHERE risk_score >= 2 AND is_fraud = 1
        )::NUMERIC,
        2
    ) AS fraudulent_transaction_value_flagged
FROM scored;


WITH scored AS (
    SELECT
        amount_usd,
        is_fraud,
        (
            CASE WHEN cvv_retry_count >= 2 THEN 1 ELSE 0 END
            +
            CASE WHEN txn_count_last_24h >= 5 THEN 1 ELSE 0 END
            +
            CASE WHEN merchant_risk_score >= 70 THEN 1 ELSE 0 END
            +
            CASE WHEN is_foreign_transaction THEN 1 ELSE 0 END
            +
            CASE WHEN used_vpn THEN 1 ELSE 0 END
            +
            CASE WHEN ip_country_mismatch THEN 1 ELSE 0 END
            +
            CASE WHEN billing_shipping_mismatch THEN 1 ELSE 0 END
        ) AS risk_score
    FROM fraud_transactions
),
categorized AS (
    SELECT
        amount_usd,
        is_fraud,
        CASE
            WHEN risk_score >= 4 THEN 'High Risk'
            WHEN risk_score >= 2 THEN 'Medium Risk'
            ELSE 'Low Risk'
        END AS risk_category
    FROM scored
)
SELECT
    risk_category,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    COUNT(*) - SUM(is_fraud)
        AS legitimate_transactions,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate,
    ROUND(
        SUM(amount_usd) FILTER (
            WHERE is_fraud = 1
        )::NUMERIC,
        2
    ) AS fraud_transaction_value,
    ROUND(
        SUM(amount_usd) FILTER (
            WHERE is_fraud = 0
        )::NUMERIC,
        2
    ) AS legitimate_transaction_value
FROM categorized
GROUP BY risk_category
ORDER BY
    CASE risk_category
        WHEN 'High Risk' THEN 1
        WHEN 'Medium Risk' THEN 2
        ELSE 3
    END;