-- 07_dashboard_table.sql: final table for Power BI
USE churn_db;

CREATE INDEX idx_call_customer ON retention_call_list(customerID);

-- dashboard table
CREATE TABLE customer_dashboard AS
SELECT
  c.*,
  r.risk_score,
  r.risk_tier,
  r.customer_value,
  CASE WHEN rc.customerID IS NOT NULL THEN 'Yes' ELSE 'No' END AS on_call_list
FROM customer_360 c
JOIN customer_risk r ON c.customerID = r.customerID
LEFT JOIN retention_call_list rc ON c.customerID = rc.customerID;

-- checks
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT customerID) AS unique_customers FROM customer_dashboard;
SELECT on_call_list, COUNT(*) AS customers FROM customer_dashboard GROUP BY on_call_list;

SELECT ROUND(SUM(MonthlyCharges), 2) AS monthly_revenue_at_risk
FROM customer_dashboard
WHERE risk_tier = 'High' AND Churn = 'No';
