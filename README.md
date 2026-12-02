# Telecom Customer Churn & Retention Analytics (SQL)

## Business problem

A telecom company is losing 1 in 4 customers (25% churn). Keeping a customer costs less than winning a new one, so the business needs to know who is leaving, why they leave, and which retention actions work.

This project uses SQL on a synthetic database of 1,000 customers to answer four questions:

1. How big is the churn problem, and where is it highest?
2. Why do customers leave?
3. Which active customers are at risk of leaving next?
4. Do retention offers keep customers?

## Approach

1. **Built the database.** Loaded 8 linked tables covering customers, plans, subscriptions, usage, payments, support tickets, churn and retention offers.
2. **Sized the problem.** Measured overall churn and compared it by state, signup month and tenure (Queries 1, 2, 3 and 23).
3. **Found the causes.** Analysed churn reasons, failed payments, escalated support tickets and low data usage (Queries 4, 5, 18, 24 and 25).
4. **Spotted customers at risk.** Flagged active customers with failed payments or unresolved tickets (Queries 6 and 22).
5. **Tested the retention offers.** Compared acceptance and stay rates for each offer type (Query 21).
6. **Turned findings into actions.** Wrote recommendations the business could act on (see below).
  
## Key findings

| Question | Result |
|---|---|
| Overall churn | 25% churned, 70% active, 5% paused |
| Main reason customers leave | Non-payment: 107 of 250 churned customers (about 43%) |
| Top voluntary reasons | High Price (51), Poor Network (41), Bad Support Experience (30) |
| Failed payments | 40.1% of customers with a failed payment churned, against 18.2% of those without |
| Best retention offer | Surprise Gift: 54.3% of customers stayed |
| Most-used offer | Discount (137 offers): only 30.1% stayed |
| Plan changes | 304 downgrades against 234 upgrades |
| Support | 5.04 days on average to resolve a ticket |

Failed payments and churn are associated, not proven cause, because non-payment is itself a churn reason.

## Recommendations

Based on these findings, a telecom business could:

- **Act early on payment problems.** Non-payment is the biggest churn reason, and customers with a failed payment churn at more than twice the rate. Payment reminders or retry options could prevent lapses.
- **Rethink the offer mix.** Discount is the most-used offer but keeps fewer customers than Surprise Gift, Free Upgrade or Cashback. These are worth testing more widely.
- **Look into price and network complaints.** High Price and Poor Network are the biggest voluntary reasons for leaving.
- **Watch at-risk active customers.** Customers with repeated failed payments or unresolved tickets can be flagged early (Query 22).

These are suggestions from a synthetic dataset, not conclusions about a real company.

## Repository contents

| File | Description |
|---|---|
| [Telecom_Churn_Retention_Analytics.pdf](Telecom_Churn_Retention_Analytics.pdf) | Full report: abstract, ER diagram, 25 case studies with outputs, conclusion |
| [01_Database_Setup.sql](01_Database_Setup.sql) | Creates the 8 tables and loads all the data |
| [02_25_SQL_Queries.sql](02_25_SQL_Queries.sql) | The 25 business queries |

## Database

Synthetic dataset, 8 linked tables:

| Table | Rows | Contains |
|---|---|---|
| customers | 1,000 | Profile, segment, location, account status |
| plans | 10 | Prepaid, postpaid, family and business plans |
| subscriptions | 1,538 | Plan history for each customer |
| usage_records | 6,000 | Data, call and SMS usage per subscription |
| payments | 6,358 | Payments with method, status and due date |
| support_tickets | 1,012 | Tickets with channel, issue type and resolution |
| churn | 250 | Churn date, reason and type |
| retention_offers | 400 | Offers sent, accepted and whether the customer stayed |

## What the 25 queries cover

- **Churn and retention:** overall rates, churn by state, signups vs churn by month, churn by tenure, churn reasons
- **Revenue and payments:** revenue by state, above-average spenders, customer lifetime value, overdue payments, paid vs failed amounts, cumulative revenue, bill-to-bill changes
- **Plans and usage:** upgrades and downgrades, plan cancellations, low-usage and high-risk subscriptions, rolling data usage
- **Support and retention offers:** escalated tickets, resolution time, high-risk active customers, offer effectiveness, failed payments vs churn

## Tools and SQL skills

MySQL 8.0 and MySQL Workbench. Joins, subqueries, CTEs, CASE WHEN, window functions (LAG, RANK, NTILE, running totals, rolling averages), aggregation and conditional aggregation. Joins, subqueries, CTEs, window functions (LAG, RANK, NTILE, running totals, rolling averages), aggregation and conditional aggregation.

## How to run

1. Open MySQL Workbench (MySQL 8.0).
2. Run 01_Database_Setup.sql to create the database and load the data.
3. Run 02_25_SQL_Queries.sql one query at a time.

Queries 9 and 10 use the current date, so their results change over time.

## Author

**Navjyot Kaluram Masane** | Data Analyst | SQL Developer | Karjat, Maharashtra

[LinkedIn](https://www.linkedin.com/in/navjyotmasane/)
