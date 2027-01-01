-- 04_customer_360.sql: join the clean tables, one row per customer
USE churn_db;

-- indexes
CREATE INDEX idx_usage_customer   ON usage_clean(customerID);
CREATE INDEX idx_support_customer ON support_clean(customerID);

-- join
CREATE TABLE customer_360 AS
SELECT
  c.*,
  b.PaymentMethod, b.MonthlyCharges, b.TotalCharges,
  b.LatePayments_12m, b.BillingDisputes_12m,
  u.UsageChangePct_3m, u.ServiceOutages_12m,
  s.SupportTickets_12m, s.SupportSatisfaction, s.DaysSinceLastContact
FROM customers_clean c
LEFT JOIN billing_clean b ON c.customerID = b.customerID
LEFT JOIN usage_clean   u ON c.customerID = u.customerID
LEFT JOIN support_clean s ON c.customerID = s.customerID;

-- checks
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM customer_360;

SELECT SUM(MonthlyCharges IS NULL)      AS null_billing,
       SUM(UsageChangePct_3m IS NULL)   AS null_usage,
       SUM(SupportTickets_12m IS NULL)  AS null_support,
       SUM(SupportSatisfaction IS NULL) AS null_satisfaction
FROM customer_360;

SELECT (SELECT SUM(MonthlyCharges) FROM customer_360)  AS total_in_360,
       (SELECT SUM(MonthlyCharges) FROM billing_clean) AS total_in_billing;
SELECT Churn, COUNT(*) AS n FROM customer_360    GROUP BY Churn;
SELECT Churn, COUNT(*) AS n FROM customers_clean GROUP BY Churn;
