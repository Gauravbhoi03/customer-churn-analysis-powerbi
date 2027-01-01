-- 03_cleaning.sql: build the cleaned tables
USE churn_db;
SET SQL_SAFE_UPDATES = 0;

-- customers
CREATE TABLE customers_clean AS
SELECT DISTINCT
  customerID,
  CONCAT(UPPER(LEFT(gender,1)), LOWER(SUBSTRING(gender,2)))  AS gender,
  CAST(SeniorCitizen AS SIGNED)                              AS SeniorCitizen,
  CONCAT(UPPER(LEFT(Region,1)), LOWER(SUBSTRING(Region,2)))  AS Region,
  ServiceType,
  CAST(tenure_months AS SIGNED)                              AS tenure_months,
  Contract,
  InternetService,
  CAST(PlanChanges AS SIGNED)                                AS PlanChanges,
  Churn
FROM customers_raw;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM customers_clean;

-- billing
CREATE TABLE billing_clean AS SELECT DISTINCT * FROM billing_raw;

-- payment method spelling
UPDATE billing_clean
SET PaymentMethod = CASE
  WHEN LOWER(PaymentMethod) = 'bank transfer (automatic)' THEN 'Bank transfer (automatic)'
  WHEN LOWER(PaymentMethod) = 'credit card (automatic)'   THEN 'Credit card (automatic)'
  WHEN LOWER(PaymentMethod) = 'electronic check'          THEN 'Electronic check'
  WHEN LOWER(PaymentMethod) = 'mailed check'              THEN 'Mailed check'
  ELSE PaymentMethod
END
WHERE CAST(PaymentMethod AS BINARY) NOT IN
  ('Bank transfer (automatic)','Credit card (automatic)','Electronic check','Mailed check');

-- blanks to NULL
UPDATE billing_clean SET MonthlyCharges = NULL WHERE TRIM(MonthlyCharges) = '';
UPDATE billing_clean SET TotalCharges   = NULL WHERE TRIM(TotalCharges) = '';

-- data types
ALTER TABLE billing_clean
  MODIFY MonthlyCharges DECIMAL(10,2),
  MODIFY TotalCharges   DECIMAL(12,2);

-- fill missing charges
CREATE INDEX idx_cust_clean ON customers_clean(customerID);
CREATE INDEX idx_bill_clean ON billing_clean(customerID);

UPDATE billing_clean b JOIN customers_clean c ON b.customerID = c.customerID
SET b.MonthlyCharges = b.TotalCharges / c.tenure_months
WHERE b.MonthlyCharges IS NULL;

UPDATE billing_clean b JOIN customers_clean c ON b.customerID = c.customerID
SET b.TotalCharges = b.MonthlyCharges * c.tenure_months
WHERE b.TotalCharges IS NULL;

ALTER TABLE billing_clean
  MODIFY LatePayments_12m INT,
  MODIFY BillingDisputes_12m INT;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM billing_clean;
SELECT SUM(MonthlyCharges IS NULL) AS null_monthly, SUM(TotalCharges IS NULL) AS null_total FROM billing_clean;
SELECT SUM(CAST(LEFT(PaymentMethod,1) AS BINARY) = CAST(LOWER(LEFT(PaymentMethod,1)) AS BINARY)) AS starts_lowercase,
       COUNT(DISTINCT CAST(PaymentMethod AS BINARY)) AS different_spellings
FROM billing_clean;

-- support
CREATE TABLE support_clean AS SELECT DISTINCT * FROM support_raw;
UPDATE support_clean SET SupportSatisfaction = NULL WHERE TRIM(SupportSatisfaction) = '';
ALTER TABLE support_clean
  MODIFY SupportTickets_12m INT,
  MODIFY SupportSatisfaction INT,
  MODIFY DaysSinceLastContact INT;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM support_clean;

-- usage
CREATE TABLE usage_clean AS SELECT DISTINCT * FROM usage_raw;
ALTER TABLE usage_clean
  MODIFY UsageChangePct_3m DECIMAL(6,2),
  MODIFY ServiceOutages_12m INT;

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM usage_clean;
DESCRIBE usage_clean;
