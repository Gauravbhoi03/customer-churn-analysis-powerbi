-- 06_risk_score_and_call_list.sql: risk score, priority list and call list
USE churn_db;

-- risk score
CREATE TABLE customer_risk AS
SELECT
  customerID,
  Churn,
  CASE WHEN SupportSatisfaction <= 2      THEN 2 ELSE 0 END
  + CASE WHEN BillingDisputes_12m >= 2    THEN 2 ELSE 0 END
  + CASE WHEN ServiceOutages_12m >= 3     THEN 2 ELSE 0 END
  + CASE WHEN SupportTickets_12m >= 3     THEN 2 ELSE 0 END
  + CASE WHEN UsageChangePct_3m <= -10    THEN 1 ELSE 0 END
  + CASE WHEN Contract = 'Month-to-month' THEN 1 ELSE 0 END
  + CASE WHEN LatePayments_12m >= 2       THEN 1 ELSE 0 END
  + CASE WHEN tenure_months <= 12         THEN 1 ELSE 0 END  AS risk_score
FROM customer_360;

-- tiers
SET SQL_SAFE_UPDATES = 0;
ALTER TABLE customer_risk ADD COLUMN risk_tier VARCHAR(10);
UPDATE customer_risk
SET risk_tier = CASE WHEN risk_score >= 6 THEN 'High'
                     WHEN risk_score >= 3 THEN 'Medium'
                     ELSE 'Low' END;

-- test: churn should rise from Low to High
SELECT risk_tier, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_risk GROUP BY risk_tier ORDER BY churn_pct DESC;

-- customer value
CREATE INDEX idx_risk_customer ON customer_risk(customerID);
CREATE INDEX idx_360_customer  ON customer_360(customerID);

ALTER TABLE customer_risk ADD COLUMN customer_value DECIMAL(12,2);
UPDATE customer_risk r JOIN customer_360 c ON r.customerID = c.customerID
SET r.customer_value = c.MonthlyCharges * c.tenure_months;

-- top 25% cut-off
SELECT customer_value FROM customer_risk
ORDER BY customer_value DESC LIMIT 1 OFFSET 2499;

-- priority list
CREATE TABLE priority_customers AS
SELECT customerID, risk_score, risk_tier, customer_value, Churn
FROM customer_risk
WHERE risk_tier = 'High' AND customer_value >= 2165.40;

-- call list (still with the company)
CREATE TABLE retention_call_list AS
SELECT customerID, risk_score, risk_tier, customer_value
FROM priority_customers
WHERE Churn = 'No';

-- checks
SELECT COUNT(*) AS high_value_customers FROM customer_risk WHERE customer_value >= 2165.40;
SELECT COUNT(*) AS priority_count FROM priority_customers;
SELECT COUNT(*) AS call_list_count FROM retention_call_list;

SELECT COUNT(*) AS customers, ROUND(SUM(c.MonthlyCharges), 2) AS monthly_revenue
FROM retention_call_list rc JOIN customer_360 c ON rc.customerID = c.customerID;
