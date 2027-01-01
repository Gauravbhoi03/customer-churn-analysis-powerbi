-- 02_profiling.sql: data quality checks
USE churn_db;

-- duplicates
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers
FROM customers_raw;

-- exact spellings
SELECT gender COLLATE utf8mb4_bin AS gender_exact, COUNT(*) AS n
FROM customers_raw GROUP BY gender_exact;

SELECT Region COLLATE utf8mb4_bin AS region_exact, COUNT(*) AS n
FROM customers_raw GROUP BY region_exact;

SELECT PaymentMethod COLLATE utf8mb4_bin AS payment_exact, COUNT(*) AS n
FROM billing_raw GROUP BY payment_exact;

SELECT Churn COLLATE utf8mb4_bin AS churn_exact, COUNT(*) AS n
FROM customers_raw GROUP BY churn_exact;

-- blanks and NULLs
SELECT SUM(MonthlyCharges IS NULL)      AS null_monthly,
       SUM(TRIM(MonthlyCharges) = '')   AS blank_monthly,
       SUM(TotalCharges IS NULL)        AS null_total,
       SUM(TRIM(TotalCharges) = '')     AS blank_total
FROM billing_raw;

SELECT SUM(SupportSatisfaction IS NULL)      AS null_satisfaction,
       SUM(TRIM(SupportSatisfaction) = '')   AS blank_satisfaction
FROM support_raw;

SELECT SUM(TRIM(UsageChangePct_3m) = '')  AS blank_usage,
       SUM(TRIM(ServiceOutages_12m) = '') AS blank_outages
FROM usage_raw;

-- non-numeric values
SELECT SUM(TRIM(MonthlyCharges) <> '' AND MonthlyCharges NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS bad_monthly,
       SUM(TRIM(TotalCharges)   <> '' AND TotalCharges   NOT REGEXP '^[0-9]+(\\.[0-9]+)?$') AS bad_total
FROM billing_raw;

-- tenure range
SELECT MIN(CAST(tenure_months AS SIGNED)) AS min_tenure,
       MAX(CAST(tenure_months AS SIGNED)) AS max_tenure
FROM customers_raw;
