# QuickBite — Food Delivery Operations SQL Analysis

**Portfolio Project | MySQL | Business Analysis & Data Anomaly Detection**

## Project Overview

QuickBite is a fictional food-delivery platform operating across major Indian metropolitan cities. Its Operations & Strategy team is preparing for a quarterly business review and needs analysis of its order history to support decisions involving city performance, restaurant partnerships, customer behaviour, and delivery operations.

This project uses SQL to explore the QuickBite Analytics database and address **21 stakeholder questions**: 15 business analysis questions and 6 data-anomaly detection questions.

## Business Problem

QuickBite leadership needs a clearer view of performance across four areas:

- **Geographic & Revenue Performance:** Identify cities driving orders and revenue and potential growth areas.
- **Restaurant & Cuisine Intelligence:** Compare restaurants and cuisines by revenue, order volume, ratings and performance.
- **Customer Behaviour:** Identify high-spend and active customers, loyalty signals and year-on-year trends.
- **Delivery Operations & Fleet Management:** Review delivery-agent performance, delivery times, SLA breaches and city-level capacity.

In addition, the database intentionally contains data anomalies. SQL checks are required to detect suspicious activity, duplicate customer records, extreme order amounts, delivery delays and data consistency issues.

## Database Schema

The case study describes a star-schema-style database with one central orders table and three supporting dimension tables.

| Table | Description |
|---|---|
| `Orders` / `FACT_ORDERS` | Order transactions, customer/restaurant/agent IDs, dates, amount, delivery time, rating and payment mode |
| `Customers` / `DIM_CUSTOMER` | Customer profiles, city, contact details and registration date |
| `Restaurant` / `DIM_RESTAURANT` | Restaurant name, city, cuisine, rating and establishment year |
| `Delivery_Agent` / `DIM_DELIVERY_AGENT` | Delivery-agent details, assigned city, vehicle and rating |

## Business Questions

### Q1–Q15: Business Analysis

| # | Business question / analysis objective |
|---|---|
| Q1 | Cities with orders in 2022, including order counts and revenue — identify demand hotspots and support geographic planning. |
| Q2 | Cuisine types by total revenue and order volume — support cuisine and restaurant partnership priorities. |
| Q3 | Restaurant order count, revenue and average order value, ranked by revenue — develop a restaurant performance league table. |
| Q4 | Highest individual order amount recorded per restaurant, with restaurant and cuisine details — benchmark peak spending. |
| Q5 | Top 10 customers by lifetime spend, including city, orders and spending — identify potential loyalty and CRM targets. |
| Q6 | Delivery-agent delivery counts and average delivery time, ranked by deliveries — review performance and workload. |
| Q7 | Average delivery time by city, fastest to slowest — assess SLA performance and resource needs. |
| Q8 | Restaurants that received orders in 2023 but had none in 2022 — track new or reactivated partners. |
| Q9 | Customers with more than 5 orders and average order value above ₹600 — identify engaged, high-value customers. |
| Q10 | Annual revenue, order count and average order value from 2020–2023 — review year-over-year business performance. |
| Q11 | Highest-rated restaurant within each cuisine and its order count — identify restaurants for promotion or recognition. |
| Q12 | Transaction count, revenue and revenue share by payment mode — understand payment mix. |
| Q13 | Restaurant revenue growth from 2022 to 2023 — identify high-growth partners. |
| Q14 | Orders and revenue by year (2020–2023) for the five most active customers — assess customer engagement trends. |
| Q15 | Delivery agents assigned by city, delivered orders and average orders per agent — review fleet capacity. |

### Q16–Q21: Data Anomaly Detection

| # | Anomaly / quality check |
|---|---|
| Q16 | Customers sharing the same name and email but assigned different CustomerIDs. |
| Q17 | Delivery agents completing more than 50 orders on one calendar day. |
| Q18 | Orders exceeding three times the platform-wide average order amount. |
| Q19 | Orders with delivery times above 180 minutes, including restaurant, agent, city and time. |
| Q20 | Orders placed before the customer's registration (`Member_Since`) date. |
| Q21 | Orders associated with duplicate CustomerIDs, showing the original and duplicate IDs and order details. |

## Embedded Anomalies Provided in the Case Study

The case study identifies these anomalies for validation:

| Reference | Anomaly | Details provided |
|---|---|---|
| A1 | Duplicate customer records | 5 duplicated customers with matching names and emails, IDs 501–505 |
| A2 | Abnormal agent activity | Agent 7 recorded 85 orders on 2023-03-15 |
| A3 | Outlier order amounts | 20 orders between ₹9,500 and ₹18,000, approximately 6–8× average |
| A4 | Severe delivery delays | 30 orders with delivery times of 181–360 minutes |
| A5 | Registration-date inconsistency | 15 orders dated before the customer's registration |
| A6 | Transactions linked to duplicate accounts | 15 orders linked to duplicate CustomerIDs 501–505 |

## SQL Techniques Used / Practiced

- `JOIN` and `LEFT JOIN`
- Aggregations: `COUNT`, `SUM`, `AVG`, `MAX`
- `GROUP BY` and `HAVING`
- Filtering with `WHERE`
- Date filtering and `YEAR()`
- CTEs (`WITH`)
- Window functions: `RANK()` and `DENSE_RANK()`
- Conditional aggregation with `CASE`
- Subqueries
- Revenue growth and percentage calculations
- Data quality and anomaly-detection logic

## Project Files

- **`Case_Study/`** — Original case-study PDF and stakeholder requirements.
- **`Dataset/`** — Source CSV files used for the analysis.
- **`SQL/QuickBite.sql`** — Recreated SQL script organized into all 21 case-study questions (Q1–Q15 business analysis and Q16–Q21 anomaly checks).
- **`Results/`** — Query outputs, if included in the repository.

## Repository Structure

```text
quickbite-sql-analysis/
├── README.md
├── Case_Study/
│   └── QuickBite_Project.pdf
├── Dataset/
│   ├── customers.csv
│   ├── restaurant.csv
│   ├── delivery_agent.csv
│   └── orders.csv
└── SQL/
    └── QuickBite.sql
```

## Scope and Review Note

The recreated SQL script includes query drafts for all 21 questions and is organized for readability and portfolio presentation. Verify table and column names against the actual database schema and execute each query before treating results as validated. Some query logic may require adaptation to the dataset—for example, the delivered-order status used in Q15 and duplicate-account handling in Q21. Do not publish numerical findings until they have been checked against actual query output.

## Conclusion

The QuickBite project is a SQL-based business analysis exercise focused on revenue, restaurant performance, customer behaviour, delivery operations and data quality. It demonstrates the use of SQL to turn transaction-level data and anomaly signals into information that can support operational and strategic decisions.
