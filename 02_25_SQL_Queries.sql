-- Telecom Customer Churn & Retention Analytics
-- 25 business queries | MySQL 8.0 | synthetic dataset (8 tables, 1,000 customers)
-- Author: Navjyot Kaluram Masane

-- Run 01_Database_Setup.sql first to create the database and data.

USE telecom_churn_retention_db;

-- ------------------------------------------------------------
-- Query 1: What are the overall churn, retention and paused rates?
-- ------------------------------------------------------------
SELECT COUNT(*) AS total_customers,
       ROUND(AVG(account_status = 'Churned') * 100, 1) AS churn_rate_pct,
       ROUND(AVG(account_status = 'Active')  * 100, 1) AS retention_rate_pct,
       ROUND(AVG(account_status = 'Paused')  * 100, 1) AS paused_rate_pct
FROM customers;

-- ------------------------------------------------------------
-- Query 2: Which states have the highest churn rate?
-- ------------------------------------------------------------
SELECT state, COUNT(*) AS total, SUM(account_status = 'Churned') AS churned,
       ROUND(AVG(account_status = 'Churned') * 100, 2) AS churn_rate_pct
FROM customers GROUP BY state ORDER BY churn_rate_pct DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 3: How many customers signed up each month, and how many of them churned?
-- ------------------------------------------------------------
SELECT DATE_FORMAT(signup_date, '%Y-%m') AS signup_month, COUNT(*) AS signups,
       SUM(account_status = 'Churned') AS churned
FROM customers GROUP BY signup_month ORDER BY signup_month LIMIT 10;

-- ------------------------------------------------------------
-- Query 4: Which churned customers had escalated support issues?
-- ------------------------------------------------------------
SELECT DISTINCT customer_id, first_name, last_name, issue_type
FROM customers JOIN support_tickets USING (customer_id)
WHERE account_status = 'Churned' AND resolution_status = 'Escalated' LIMIT 10;

-- ------------------------------------------------------------
-- Query 5: Which customers churned without ever receiving a retention offer?
-- ------------------------------------------------------------
SELECT customer_id, first_name, churn_reason, churn_date
FROM customers JOIN churn USING (customer_id) LEFT JOIN retention_offers USING (customer_id)
WHERE offer_id IS NULL ORDER BY churn_date LIMIT 10;

-- ------------------------------------------------------------
-- Query 6: Which active customers have escalated support tickets?
-- ------------------------------------------------------------
SELECT customer_id, first_name, last_name, COUNT(*) AS escalated_tickets
FROM customers JOIN support_tickets USING (customer_id)
WHERE account_status = 'Active' AND resolution_status = 'Escalated'
GROUP BY customer_id, first_name, last_name ORDER BY escalated_tickets DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 7: Which states bring the most revenue from successful payments?
-- ------------------------------------------------------------
SELECT state, SUM(amount) AS revenue
FROM customers JOIN subscriptions USING (customer_id) JOIN payments USING (subscription_id)
WHERE payment_status = 'Success'
GROUP BY state ORDER BY revenue DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 8: Which customers spend more than the average customer?
-- ------------------------------------------------------------
WITH t AS (SELECT customer_id, SUM(amount) AS spend
           FROM subscriptions JOIN payments USING (subscription_id)
           WHERE payment_status = 'Success' GROUP BY customer_id)
SELECT * FROM t WHERE spend > (SELECT AVG(spend) FROM t) ORDER BY spend DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 9: What is each customer's lifetime revenue and tenure?
-- Note: Tenure is calculated up to 29 Nov 2026, the day the query was run.
-- ------------------------------------------------------------
SELECT customer_id, first_name, SUM(amount) AS lifetime_revenue,
       TIMESTAMPDIFF(MONTH, signup_date, CURDATE()) AS tenure_months
FROM customers JOIN subscriptions USING (customer_id) JOIN payments USING (subscription_id)
WHERE payment_status = 'Success'
GROUP BY customer_id, first_name, signup_date ORDER BY lifetime_revenue DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 10: Which pending payments are overdue, and by how many days?
-- Note: Days overdue are counted up to 29 Nov 2026, the day the query was run.
-- ------------------------------------------------------------
SELECT customer_id, amount, due_date, DATEDIFF(CURDATE(), due_date) AS days_overdue
FROM subscriptions JOIN payments USING (subscription_id)
WHERE payment_status = 'Pending' AND due_date < CURDATE()
ORDER BY days_overdue DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 11: How much was paid successfully and how much failed for each subscription?
-- ------------------------------------------------------------
SELECT subscription_id,
       SUM(amount * (payment_status = 'Success')) AS success_amt,
       SUM(amount * (payment_status = 'Failed'))  AS failed_amt
FROM payments GROUP BY subscription_id ORDER BY failed_amt DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 12: How does each bill compare with the previous bill?
-- ------------------------------------------------------------
SELECT subscription_id, payment_date, amount AS current_bill,
       LAG(amount) OVER (PARTITION BY subscription_id ORDER BY payment_date) AS previous_bill
FROM payments ORDER BY subscription_id, payment_date LIMIT 10;

-- ------------------------------------------------------------
-- Query 13: What is the cumulative revenue over time?
-- ------------------------------------------------------------
SELECT payment_id, payment_date, amount,
       SUM(amount) OVER (ORDER BY payment_date, payment_id) AS cumulative_revenue
FROM payments WHERE payment_status = 'Success'
ORDER BY payment_date, payment_id LIMIT 10;

-- ------------------------------------------------------------
-- Query 14: Who is the top revenue customer in each state?
-- ------------------------------------------------------------
SELECT * FROM (
  SELECT state, customer_id, SUM(amount) AS revenue,
         RANK() OVER (PARTITION BY state ORDER BY SUM(amount) DESC) AS rnk
  FROM customers JOIN subscriptions USING (customer_id) JOIN payments USING (subscription_id)
  WHERE payment_status = 'Success' GROUP BY state, customer_id) x
WHERE rnk = 1 ORDER BY revenue DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 15: How many plan upgrades and downgrades happened?
-- ------------------------------------------------------------
SELECT subscription_status AS plan_change, COUNT(*) AS changes,
       COUNT(DISTINCT customer_id) AS customers
FROM subscriptions WHERE subscription_status IN ('Upgraded', 'Downgraded')
GROUP BY subscription_status;

-- ------------------------------------------------------------
-- Query 16: Which plans have the most cancelled subscriptions?
-- ------------------------------------------------------------
SELECT plan_name, COUNT(*) AS cancelled
FROM plans JOIN subscriptions USING (plan_id)
WHERE subscription_status = 'Cancelled' GROUP BY plan_name ORDER BY cancelled DESC;

-- ------------------------------------------------------------
-- Query 17: Which customers use less data than the average?
-- ------------------------------------------------------------
SELECT customer_id, ROUND(AVG(data_used_gb), 2) AS avg_gb
FROM subscriptions JOIN usage_records USING (subscription_id)
GROUP BY customer_id HAVING avg_gb < (SELECT AVG(data_used_gb) FROM usage_records)
ORDER BY avg_gb LIMIT 10;

-- ------------------------------------------------------------
-- Query 18: How many subscriptions are high risk because of low data usage?
-- Note: High Risk means an average recorded data use below 20 GB.
-- ------------------------------------------------------------
WITH usage_avg AS (
  SELECT subscription_id, AVG(data_used_gb) AS avg_gb
  FROM usage_records GROUP BY subscription_id)
SELECT CASE WHEN avg_gb < 20 THEN 'High Risk' ELSE 'Normal' END AS usage_profile,
       COUNT(*) AS subscriptions
FROM usage_avg GROUP BY usage_profile ORDER BY subscriptions DESC;

-- ------------------------------------------------------------
-- Query 19: What is the rolling 3-month data usage for each subscription?
-- ------------------------------------------------------------
SELECT subscription_id, usage_date, data_used_gb,
       ROUND(AVG(data_used_gb) OVER (PARTITION BY subscription_id
             ORDER BY usage_date ROWS 2 PRECEDING), 2) AS rolling_3m_avg
FROM usage_records ORDER BY subscription_id, usage_date LIMIT 10;

-- ------------------------------------------------------------
-- Query 20: What is the average time to resolve a support ticket?
-- ------------------------------------------------------------
SELECT ROUND(AVG(DATEDIFF(resolution_date, ticket_date)), 2) AS avg_days_to_resolve
FROM support_tickets WHERE resolution_status = 'Resolved';

-- ------------------------------------------------------------
-- Query 21: Do retention offers work?
-- ------------------------------------------------------------
SELECT offer_type, COUNT(*) AS offers,
       ROUND(AVG(offer_accepted) * 100, 1) AS accepted_pct,
       ROUND(AVG(resulted_in_stay) * 100, 1) AS stayed_pct
FROM retention_offers GROUP BY offer_type ORDER BY stayed_pct DESC;

-- ------------------------------------------------------------
-- Query 22: Which active customers are high risk because of failed payments or unresolved tickets?
-- ------------------------------------------------------------
SELECT customer_id, first_name,
  (SELECT COUNT(*) FROM subscriptions JOIN payments USING (subscription_id)
   WHERE customer_id = c.customer_id AND payment_status = 'Failed') AS failed_payments,
  (SELECT COUNT(*) FROM support_tickets
   WHERE customer_id = c.customer_id AND resolution_status <> 'Resolved') AS unresolved_tickets
FROM customers c WHERE account_status = 'Active'
ORDER BY failed_payments DESC, unresolved_tickets DESC LIMIT 10;

-- ------------------------------------------------------------
-- Query 23: Does churn change with how long customers have been with the company?
-- Note: Quartile 1 = earliest signups (longest tenure). Quartile 4 = newest signups.
-- ------------------------------------------------------------
WITH tenure AS (
  SELECT account_status,
         NTILE(4) OVER (ORDER BY signup_date, customer_id) AS q FROM customers)
SELECT q AS tenure_quartile, COUNT(*) AS customers,
       ROUND(AVG(account_status = 'Churned') * 100, 1) AS churn_pct
FROM tenure GROUP BY q ORDER BY q;

-- ------------------------------------------------------------
-- Query 24: Why do customers leave?
-- ------------------------------------------------------------
SELECT churn_reason, churn_type, COUNT(*) AS customers
FROM churn GROUP BY churn_reason, churn_type ORDER BY customers DESC;

-- ------------------------------------------------------------
-- Query 25: Do customers with failed payments churn more?
-- ------------------------------------------------------------
WITH failed AS (
  SELECT DISTINCT customer_id FROM subscriptions JOIN payments USING (subscription_id)
  WHERE payment_status = 'Failed')
SELECT CASE WHEN f.customer_id IS NULL THEN 'No' ELSE 'Yes' END AS had_failed_payment,
       COUNT(*) AS customers, ROUND(AVG(c.account_status = 'Churned') * 100, 1) AS churn_pct
FROM customers c LEFT JOIN failed f USING (customer_id)
GROUP BY had_failed_payment ORDER BY had_failed_payment;
