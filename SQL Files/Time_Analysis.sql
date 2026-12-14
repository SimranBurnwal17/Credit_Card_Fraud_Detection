-- IDENTIFY HOURS WITH ELEVATED FRAUD RATES
SELECT
    time_of_day_hour,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY time_of_day_hour
ORDER BY time_of_day_hour;

-- ARE THERE ANY PARTICULAR DAY WHERE FRAUD TRANSACTIONS ARE MORE?
SELECT
    day_of_week,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY day_of_week
ORDER BY day_of_week;

-- WHICH TIME PERIOD OF THE DAY HAS MAXIMUM FRAUD RATES
SELECT
    CASE
        WHEN time_of_day_hour BETWEEN 0 AND 5
            THEN 'Late Night'
        WHEN time_of_day_hour BETWEEN 6 AND 11
            THEN 'Morning'
        WHEN time_of_day_hour BETWEEN 12 AND 17
            THEN 'Afternoon'
        ELSE 'Evening'
    END AS time_period,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY time_period
ORDER BY fraud_rate DESC;

-- DETERMINE WHETHER PARTICULAR TRANSACTION CHANNELS SHOW DIFFERENT FRAUD PATTERNS AT DIFFERENT HOURS
SELECT
    time_of_day_hour,
    channel,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_cases,
    ROUND(
        SUM(is_fraud)::NUMERIC
        / COUNT(*) * 100,
        2
    ) AS fraud_rate
FROM fraud_transactions
GROUP BY
    time_of_day_hour,
    channel
ORDER BY
    time_of_day_hour,
    fraud_rate DESC;
