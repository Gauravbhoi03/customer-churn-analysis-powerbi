-- 01_setup_and_load.sql: create the database and raw tables
CREATE DATABASE IF NOT EXISTS churn_db;
USE churn_db;

-- raw tables
CREATE TABLE customers_raw (
  customerID VARCHAR(50), gender VARCHAR(50), SeniorCitizen VARCHAR(50),
  Region VARCHAR(50), ServiceType VARCHAR(50), tenure_months VARCHAR(50),
  Contract VARCHAR(50), InternetService VARCHAR(50), PlanChanges VARCHAR(50),
  Churn VARCHAR(50)
);

CREATE TABLE billing_raw (
  customerID VARCHAR(50), PaymentMethod VARCHAR(100), MonthlyCharges VARCHAR(50),
  TotalCharges VARCHAR(50), LatePayments_12m VARCHAR(50), BillingDisputes_12m VARCHAR(50)
);

CREATE TABLE usage_raw (
  customerID VARCHAR(50), UsageChangePct_3m VARCHAR(50), ServiceOutages_12m VARCHAR(50)
);

CREATE TABLE support_raw (
  customerID VARCHAR(50), SupportTickets_12m VARCHAR(50),
  SupportSatisfaction VARCHAR(50), DaysSinceLastContact VARCHAR(50)
);

-- row count check
SELECT 'customers_raw' AS table_name, COUNT(*) AS total_rows,
       COUNT(DISTINCT customerID) AS unique_customers FROM customers_raw
UNION ALL
SELECT 'billing_raw', COUNT(*), COUNT(DISTINCT customerID) FROM billing_raw
UNION ALL
SELECT 'usage_raw', COUNT(*), COUNT(DISTINCT customerID) FROM usage_raw
UNION ALL
SELECT 'support_raw', COUNT(*), COUNT(DISTINCT customerID) FROM support_raw;
