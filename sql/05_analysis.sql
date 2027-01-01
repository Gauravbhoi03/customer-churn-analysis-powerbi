-- 05_analysis.sql: churn rate by each factor
USE churn_db;

-- overall churn
SELECT COUNT(*) AS total_customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360;

-- contract
SELECT Contract, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY Contract ORDER BY churn_pct DESC;

-- region
SELECT Region, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY Region ORDER BY churn_pct DESC;

-- tenure
SELECT CASE WHEN tenure_months <= 12 THEN '1. 0-12'
            WHEN tenure_months <= 24 THEN '2. 13-24'
            WHEN tenure_months <= 36 THEN '3. 25-36'
            WHEN tenure_months <= 48 THEN '4. 37-48'
            WHEN tenure_months <= 60 THEN '5. 49-60'
            ELSE '6. 61-72' END AS tenure_group,
       COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY tenure_group ORDER BY tenure_group;

-- billing
SELECT BillingDisputes_12m, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY BillingDisputes_12m ORDER BY BillingDisputes_12m;

SELECT LatePayments_12m, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY LatePayments_12m ORDER BY LatePayments_12m;

SELECT PaymentMethod, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY PaymentMethod ORDER BY churn_pct DESC;

-- service and support
SELECT ServiceOutages_12m, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY ServiceOutages_12m ORDER BY ServiceOutages_12m;

SELECT SupportTickets_12m, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY SupportTickets_12m ORDER BY SupportTickets_12m;

SELECT SupportSatisfaction, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY SupportSatisfaction ORDER BY SupportSatisfaction;

-- usage
SELECT CASE WHEN UsageChangePct_3m <= -10 THEN '1. Down more than 10%'
            WHEN UsageChangePct_3m < 0    THEN '2. Down 0-10%'
            WHEN UsageChangePct_3m <= 10  THEN '3. Up 0-10%'
            ELSE '4. Up more than 10%' END AS usage_group,
       COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY usage_group ORDER BY usage_group;

SELECT PlanChanges, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY PlanChanges ORDER BY PlanChanges;

SELECT ServiceType, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 GROUP BY ServiceType ORDER BY churn_pct DESC;

-- churn % for each scoring rule
SELECT 'Satisfaction 1 or 2' AS warning_sign, COUNT(*) AS customers, SUM(Churn = 'Yes') AS churned,
       ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1) AS churn_pct
FROM customer_360 WHERE SupportSatisfaction <= 2
UNION ALL
SELECT '2+ billing disputes', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE BillingDisputes_12m >= 2
UNION ALL
SELECT '3+ outages', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE ServiceOutages_12m >= 3
UNION ALL
SELECT '3+ support tickets', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE SupportTickets_12m >= 3
UNION ALL
SELECT 'Usage down 10%+', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE UsageChangePct_3m <= -10
UNION ALL
SELECT 'Month-to-month', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE Contract = 'Month-to-month'
UNION ALL
SELECT '2+ late payments', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE LatePayments_12m >= 2
UNION ALL
SELECT 'Tenure 12 months or less', COUNT(*), SUM(Churn = 'Yes'), ROUND(SUM(Churn = 'Yes') * 100 / COUNT(*), 1)
FROM customer_360 WHERE tenure_months <= 12;
