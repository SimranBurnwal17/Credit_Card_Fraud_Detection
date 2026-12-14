# Credit Card Fraud Detection – End-to-End Data Analysis

An end-to-end data analytics project focused on identifying fraudulent transaction patterns, analyzing risk indicators, evaluating rule-based fraud alert thresholds, and translating analytical findings into actionable business recommendations.

**Tools & Technologies:** Python | Pandas | NumPy | SciPy | PostgreSQL | Power BI

---

## 1. Project Overview

Credit card fraud is a significant challenge for financial institutions. Identifying suspicious transaction patterns while minimizing unnecessary alerts is essential for effective fraud monitoring.

This project analyzes credit card transaction data to understand how fraudulent transactions differ from legitimate transactions, identify patterns associated with fraud, develop a rule-based risk scoring framework, and evaluate different fraud alert thresholds.

The project follows an end-to-end data analytics workflow using Python for exploratory data analysis and statistical testing, PostgreSQL for structured business analysis, and Power BI for interactive dashboard development.

## 2. Business Problem

Financial institutions process large volumes of transactions, making it challenging to identify fraudulent activities without generating excessive false alerts.

An effective fraud monitoring approach needs to balance two objectives:

- Detect as many fraudulent transactions as possible.
- Minimize unnecessary alerts on legitimate transactions.

This project investigates transaction characteristics and combinations of risk indicators that can help prioritize suspicious transactions for further investigation.

## 3. Business Question

**"Which transaction patterns consistently signal fraudulent behaviour, and what triggers should be set in a real-time fraud alert system?"**

To answer this question, the project explores:

- Which transaction characteristics differ between fraudulent and legitimate transactions?
- Which merchant categories and authentication methods have higher observed fraud rates?
- Are foreign transactions and geographical inconsistencies associated with higher fraud rates?
- How do multiple suspicious indicators influence observed fraud rates?
- Can a rule-based risk scoring system classify transactions into meaningful risk categories?
- Which alert threshold provides a reasonable balance between fraud detection and false-positive volume?
- What actions could a fraud monitoring team consider for different risk levels?

## 4. Project Objectives

1. Understand the structure, distribution and quality of the transaction dataset.
2. Compare fraudulent and legitimate transaction behaviour.
3. Identify statistically significant differences and associations in transaction characteristics.
4. Perform business-focused fraud analysis using PostgreSQL.
5. Develop a rule-based transaction risk scoring framework.
6. Evaluate alert thresholds using precision, recall, F1 score and alert coverage.
7. Build an interactive Power BI dashboard.
8. Translate analytical findings into actionable business recommendations.

## 5. Dataset Information

**Dataset:** `credit_card_fraud_2026.csv`

The project uses a credit card transaction dataset containing 20,000 transactions and 26 columns.

The dataset includes transaction details, merchant information, payment methods, geographical indicators, behavioural characteristics and fraud labels.

### Dataset Summary

| Metric | Value |
|---|---:|
| Total transactions | 20,000 |
| Total columns | 26 |
| Fraudulent transactions | 339 |
| Legitimate transactions | 19,661 |
| Fraud rate | 1.695% |
| Legitimate transaction rate | 98.305% |
| Missing values | 0 |
| Duplicate rows | 0 |

### Target Variable

The target variable is `is_fraud`.

| Value | Meaning |
|---|---|
| 0 | Legitimate transaction |
| 1 | Fraudulent transaction |

### Dataset Features

The dataset contains the following categories of variables:

| Category | Example columns |
|---|---|
| Transaction details | `transaction_id`, `amount_usd` |
| Merchant and payment | `merchant_category`, `card_type`, `auth_method` |
| Transaction behaviour | `hours_since_last_txn`, `txn_count_last_24h`, `cvv_retry_count` |
| Geographical indicators | `is_foreign_transaction`, `ip_country_mismatch`, `billing_shipping_mismatch` |
| Device and network | `device_type`, `used_vpn`, `channel` |
| Risk-related variables | `velocity_score`, `merchant_risk_score`, `prior_disputes` |
| Target variable | `is_fraud` |

### Dataset Location

The original CSV file is included in the repository under:

`Dataset/credit_card_fraud_2026.csv`

The dataset is used throughout the Python, PostgreSQL and Power BI analyses.

## 6. Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Exploratory data analysis and statistical testing |
| Pandas | Data inspection, cleaning and manipulation |
| NumPy | Numerical operations |
| Matplotlib | Data visualization |
| Seaborn | Statistical visualization |
| SciPy | Statistical hypothesis testing |
| Statsmodels | Multiple-testing correction |
| PostgreSQL | SQL-based fraud analysis and risk evaluation |
| pgAdmin | Database management |
| Power BI | Interactive dashboard development |

## 7. Project Workflow

The project was completed through the following analytical stages.

### Phase 1 – Data Understanding and Validation (Python)

- Imported the transaction dataset using Pandas.
- Examined dataset dimensions, column names and data types.
- Checked missing values and duplicate records.
- Examined transaction ID uniqueness.
- Performed validation checks on numerical variables.
- Investigated categorical and Boolean variables.
- Examined numerical distributions, descriptive statistics and potential outliers.

### Phase 2 – Exploratory Data Analysis (Python)

Compared fraudulent and legitimate transactions across numerical, categorical and Boolean variables.

The analysis included:

- Distribution analysis.
- Mean and median comparisons.
- Histograms and box plots.
- Fraud rate analysis by merchant category and authentication method.
- Foreign transaction and geographical mismatch analysis.
- Hourly and daily fraud pattern analysis.

### Phase 3 – Statistical Analysis

Statistical tests were performed to investigate whether observed differences and associations were statistically meaningful.

**Mann–Whitney U Test**

Used to compare the distributions of numerical variables between fraudulent and legitimate transactions.

**Benjamini–Hochberg Correction**

Applied to adjust p-values for multiple hypothesis testing.

**Rank-Biserial Correlation**

Used to evaluate the magnitude and direction of differences between fraudulent and legitimate transaction distributions.

**Chi-Square Test and Cramér's V**

Used to investigate associations between categorical variables and the fraud label, with multiple-testing correction applied to p-values.

**Spearman Correlation**

Used to examine monotonic associations between numerical or encoded variables and the fraud target.

### Phase 4 – SQL Analysis (PostgreSQL)

The transaction dataset was imported into PostgreSQL for structured business analysis.

SQL analysis was organized into five scripts:

| SQL file | Analysis |
|---|---|
| `Data_Validation.sql` | Dataset overview, transaction statistics and data quality checks |
| `Fraud_Analysis.sql` | Fraud rates by merchant category, authentication method, card type and channel |
| `Risk_Indicator.sql` | Foreign transactions, VPN usage, geographical inconsistencies and combined risk indicators |
| `Time_Analysis.sql` | Hourly, daily and time-period fraud patterns |
| `Risk_Score.sql` | Rule-based scoring, risk categories, threshold evaluation and false-positive impact |

SQL concepts used include:

- Common Table Expressions (CTEs)
- CASE statements
- Aggregate functions
- Conditional aggregation
- GROUP BY and ORDER BY
- Subqueries
- Percentage calculations
- Precision, recall and F1 score calculations

### Phase 5 – Rule-Based Risk Scoring

A rule-based risk score was developed using seven transaction indicators.

Each satisfied condition contributes one point.

| Risk indicator | Condition | Score |
|---|---|---:|
| CVV retries | `cvv_retry_count >= 2` | +1 |
| Transaction frequency | `txn_count_last_24h >= 5` | +1 |
| Merchant risk | `merchant_risk_score >= 70` | +1 |
| Foreign transaction | `is_foreign_transaction = TRUE` | +1 |
| VPN usage | `used_vpn = TRUE` | +1 |
| IP-country mismatch | `ip_country_mismatch = TRUE` | +1 |
| Billing-shipping mismatch | `billing_shipping_mismatch = TRUE` | +1 |

The maximum possible risk score is 7.

Transactions were classified into three categories:

| Risk score | Risk category |
|---|---|
| 0–1 | Low Risk |
| 2–3 | Medium Risk |
| 4–7 | High Risk |

### Phase 6 – Fraud Alert Threshold Evaluation

Seven alert thresholds, from 1 to 7, were evaluated.

A transaction is flagged when its risk score is greater than or equal to the selected threshold.

The following performance metrics were calculated:

- True Positives
- False Positives
- False Negatives
- True Negatives
- Precision
- Recall (Fraud Capture Rate)
- F1 Score
- Alert Coverage
- Fraud Transaction Value Captured

The objective was to understand the trade-off between detecting fraudulent transactions and generating unnecessary alerts.

### Phase 7 – Power BI Dashboard Development

An interactive four-page Power BI dashboard was developed to communicate the analysis and business recommendations.

#### Page 1 – Executive Overview

Provides a high-level overview of transaction volume, fraudulent transactions, legitimate transactions and transaction value.

#### Page 2 – Fraud Patterns & Risk Analysis

Explores fraud patterns across merchant categories, authentication methods, transaction timing, CVV retries and selected risk indicators.

#### Page 3 – Fraud Risk Scoring & Alert Performance

Evaluates risk categories, fraud rates, alert thresholds, precision, recall, true positives and false positives.

#### Page 4 – Fraud Alert Strategy & Business Recommendations

Summarizes the proposed alert threshold, fraud detection results, risk-based actions and key business insights.

## 8. Dashboard Preview

The Power BI dashboard contains four report pages.

### Page 1 – Executive Overview

![Executive Overview](images/page1_executive_overview.png)

### Page 2 – Fraud Patterns & Risk Analysis

![Fraud Patterns and Risk Analysis](images/page2_fraud_patterns.png)

### Page 3 – Fraud Risk Scoring & Alert Performance

![Fraud Risk Scoring](images/page3_risk_scoring.png)

### Page 4 – Fraud Alert Strategy & Business Recommendations

![Fraud Alert Strategy](images/page4_business_recommendations.png)

## 9. Key Business Insights

The analysis produced several findings that help explain the transaction patterns associated with fraudulent activity.

### 9.1 Overall Fraud Distribution

Out of 20,000 transactions, 339 were fraudulent.

The overall fraud rate was approximately **1.70%**, indicating a highly imbalanced target variable.

### 9.2 Transaction Behaviour

Statistical comparisons identified several numerical variables with statistically significant distributional differences after multiple-testing correction.

The strongest rank-biserial effect sizes included:

| Variable | Rank-biserial effect size |
|---|---:|
| Merchant risk score | 0.4252 |
| CVV retry count | 0.4022 |
| Velocity score | 0.3862 |
| Transactions in last 24 hours | 0.2406 |

These variables showed comparatively stronger differences between fraudulent and legitimate transaction distributions.

### 9.3 Authentication and Merchant Categories

- Transactions with no authentication had an observed fraud rate of **4.44%**.
- Crypto Exchange transactions had an observed fraud rate of **4.99%**.
- Gift Card transactions had an observed fraud rate of **4.38%**.
- Authentication method and merchant category showed statistically significant associations with fraud, although their Cramér's V values were relatively small.

### 9.4 Geographical Behaviour

Foreign transactions had an observed fraud rate of **5.89%**, compared with **1.42%** for domestic transactions.

Geographical inconsistencies, including IP-country mismatch and billing-shipping mismatch, also showed positive associations with the fraud label.

### 9.5 Combined Risk Indicator Analysis

A separate analysis evaluated three indicators:

- VPN usage
- IP-country mismatch
- Billing-shipping mismatch

Observed fraud rates increased as the number of these selected indicators increased:

| Selected risk indicators | Transactions | Fraud cases | Fraud rate |
|---:|---:|---:|---:|
| 0 | 16,417 | 142 | 0.86% |
| 1 | 3,371 | 160 | 4.75% |
| 2 | 209 | 35 | 16.75% |
| 3 | 3 | 2 | 66.67% |

The three-indicator combination had a high observed fraud rate, but it was based on only three transactions and should be interpreted cautiously.

An important finding is that **41.89% of all fraud cases occurred in the zero-indicator group**. Therefore, these three indicators alone are insufficient for fraud detection.

### 9.6 Risk Category Analysis

The seven-indicator risk scoring framework produced the following results:

| Risk category | Transactions | Fraud cases | Fraud rate |
|---|---:|---:|---:|
| Low Risk | 18,112 | 158 | 0.87% |
| Medium Risk | 1,869 | 169 | 9.04% |
| High Risk | 19 | 12 | 63.16% |

The observed fraud rate increased with the risk category.

However, the High Risk category contains only 19 transactions, so its fraud rate should not be interpreted as a stable estimate of future fraud probability.

### 9.7 Alert Threshold Evaluation

Threshold 3 achieved the highest F1 score among the seven tested thresholds, based on the reported transaction counts.

| Metric | Threshold 3 |
|---|---:|
| Risk score threshold | 3 |
| Flagged transactions | 254 |
| True positives | 60 |
| False positives | 194 |
| False negatives | 279 |
| Precision | 23.62% |
| Recall | 17.70% |
| F1 Score | 20.24% |
| Alert coverage | 1.27% |

Threshold 3 offers the best observed precision-recall balance among the tested thresholds, but it captures only 60 of the 339 fraudulent transactions.

It should therefore be considered a candidate for further validation, not a complete or production-ready fraud detection solution.

## 10. Business Recommendations

Based on the observed transaction patterns and rule-based risk analysis, the following actions are proposed.

### 10.1 Risk-Based Transaction Monitoring

Use risk categories to prioritize transaction monitoring.

| Risk category | Risk score | Proposed action |
|---|---|---|
| Low Risk | 0–1 | Normal processing with routine monitoring |
| Medium Risk | 2–3 | Step-up authentication and additional transaction review |
| High Risk | 4–7 | Priority manual investigation |

These are proposed guidelines, not validated operational policies.

### 10.2 Monitor High-Value Risk Indicators

Give additional attention to:

- Repeated CVV failures.
- High transaction frequency.
- Elevated merchant risk scores.
- Foreign transactions.
- IP-country and billing-shipping mismatches.

These indicators should be evaluated in combination with other transaction context rather than used as standalone proof of fraud.

### 10.3 Balance Fraud Detection and False Positives

Threshold 1 captures a larger share of fraud but flags substantially more transactions.

Threshold 3 reduces alert volume but misses many fraudulent transactions.

Alert threshold selection should consider review capacity, customer friction, fraud exposure and the costs of false positives and false negatives.

### 10.4 Validate Before Operational Deployment

Before using the proposed rules in a live fraud monitoring environment:

- Test the rules on unseen transaction data.
- Verify that indicators are available at transaction authorization time.
- Evaluate false-positive handling costs.
- Monitor changes in fraud patterns.
- Reassess threshold performance periodically.

## 11. Important Limitations

- The analysis is based on a single dataset containing 20,000 transactions.
- The risk scoring framework uses manually defined, equally weighted rules; it is not a trained machine learning model.
- Statistical associations do not establish causation.
- Some risk categories, particularly High Risk, contain small transaction counts.
- Threshold performance is retrospective and has not been validated on an independent test dataset.
- The analysis does not establish actual financial losses prevented or recovered.
- The selected alert threshold is a candidate based on the F1 score, not a proven operational optimum.

## 12. Repository Structure

```text
Credit_Card_Fraud_Detection/
│
├── README.md
│
├── Dataset/
│   └── credit_card_fraud_2026.csv
│
├── EDA/
│   └── Credit_Card_Fraud_EDA.ipynb
│
├── sql/
│   ├── Data_Validation.sql
│   ├── Fraud_Analysis.sql
│   ├── Risk_Indicator.sql
│   ├── Time_Analysis.sql
│   └── Risk_Score.sql
│
├── powerbi/
│   └── Credit_Card_Fraud_Dashboard.pbix
│
└── images/
    ├── Overview.png
    ├── fraud_patterns.png
    ├── risk_scoring.png
    └── business_recommendations.png
```

## 13. How to Run the Project

### Python – Exploratory Data Analysis

1. Clone the repository.
2. Install the required Python packages.
3. Open `EDA/Credit_Card_Fraud_EDA.ipynb` in Jupyter Notebook or Google Colab.
4. Ensure the dataset path points to `Dataset/credit_card_fraud_2026.csv`.
5. Execute the notebook cells.

Install the main dependencies:

```bash
pip install pandas numpy matplotlib seaborn scipy statsmodels jupyter
```

### PostgreSQL – SQL Analysis

1. Install PostgreSQL and open pgAdmin.
2. Create a database named `credit_card_fraud`.
3. Import the CSV dataset into a table named `fraud_transactions`.
4. Open the SQL files in the `sql/` directory.
5. Execute the scripts in pgAdmin.

### Power BI – Dashboard

1. Open `powerbi/Credit_Card_Fraud_Dashboard.pbix` using Power BI Desktop.
2. If required, update the data source path to your local CSV or database.
3. Refresh the data.
4. Explore the four report pages.

## 14. Conclusion

This project demonstrates an end-to-end data analytics workflow using Python, PostgreSQL and Power BI.

The analysis identified transaction characteristics and risk indicators associated with fraudulent activity, evaluated a rule-based risk scoring framework, and compared alert thresholds using fraud detection and false-positive metrics.

The findings highlight the importance of combining multiple transaction signals, balancing fraud detection with operational workload, and validating analytical rules before real-world deployment.

The final outcome is a business-oriented fraud monitoring analysis that translates transaction data into measurable insights and proposed risk-based actions.

---

**Project Type:** End-to-End Data Analytics  
**Domain:** Banking and Financial Services | Fraud Analytics  
**Tools:** Python, PostgreSQL, Power BI  
**Focus:** Exploratory Data Analysis, Statistical Testing, SQL Analytics, Risk Scoring, Dashboarding and Business Recommendations
