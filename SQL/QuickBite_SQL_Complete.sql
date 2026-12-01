-- QuickBite | Food Delivery Operations Database
-- SQL Portfolio Analysis: 15 Business Questions + 6 Data Anomaly Checks
-- Database: MySQL
-- Tables used: customers, restaurant, delivery_agent, orders
--
-- NOTE: Confirm column/table names against your actual schema before execution.
-- Case-study schema maps these to DIM_CUSTOMER, DIM_RESTAURANT,
-- DIM_DELIVERY_AGENT and FACT_ORDERS in its conceptual model.

CREATE DATABASE IF NOT EXISTS QuickBite;
USE QuickBite;

-- Optional: inspect the tables before running analysis
-- SELECT * FROM customers;
-- SELECT * FROM restaurant;
-- SELECT * FROM delivery_agent;
-- SELECT * FROM orders;


-- ============================================================
-- Q1. Cities with orders in 2022: order count and total revenue
-- ============================================================
SELECT
    c.city,
    COUNT(o.orderid) AS total_orders,
    ROUND(SUM(o.order_amount), 2) AS total_revenue
FROM customers c
JOIN orders o ON o.customerid = c.customerid
WHERE o.order_date >= '2022-01-01'
  AND o.order_date < '2023-01-01'
GROUP BY c.city
ORDER BY total_revenue DESC;


-- ============================================================
-- Q2. Cuisine with highest revenue and order volume
-- ============================================================
SELECT
    r.cuisine_type,
    COUNT(o.orderid) AS total_orders,
    ROUND(SUM(o.order_amount), 2) AS total_revenue
FROM restaurant r
JOIN orders o ON o.restaurantid = r.restaurantid
GROUP BY r.cuisine_type
ORDER BY total_revenue DESC, total_orders DESC;


-- ============================================================
-- Q3. Restaurant performance: orders, revenue, average order value
--     ranked by revenue
-- ============================================================
WITH restaurant_totals AS (
    SELECT
        r.restaurantid,
        r.restaurant_name,
        COUNT(o.orderid) AS total_orders,
        ROUND(SUM(o.order_amount), 2) AS total_revenue,
        ROUND(AVG(o.order_amount), 2) AS average_order_value
    FROM restaurant r
    JOIN orders o ON o.restaurantid = r.restaurantid
    GROUP BY r.restaurantid, r.restaurant_name
)
SELECT
    *,
    DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM restaurant_totals
ORDER BY revenue_rank;


-- ============================================================
-- Q4. Highest single order amount per restaurant, with cuisine
-- ============================================================
SELECT
    r.restaurant_name,
    r.cuisine_type,
    MAX(o.order_amount) AS highest_single_order
FROM restaurant r
JOIN orders o ON o.restaurantid = r.restaurantid
GROUP BY r.restaurantid, r.restaurant_name, r.cuisine_type
ORDER BY highest_single_order DESC;


-- ============================================================
-- Q5. Top 10 customers by lifetime spend
-- ============================================================
SELECT
    c.customerid,
    c.customer_name,
    c.city,
    COUNT(o.orderid) AS total_orders,
    ROUND(SUM(o.order_amount), 2) AS total_spend
FROM customers c
JOIN orders o ON o.customerid = c.customerid
GROUP BY c.customerid, c.customer_name, c.city
ORDER BY total_spend DESC
LIMIT 10;


-- ============================================================
-- Q6. Delivery-agent performance: deliveries and average delivery
--     time, ranked by total deliveries
-- ============================================================
WITH agent_performance AS (
    SELECT
        d.agentid,
        d.agent_name,
        COUNT(o.orderid) AS total_deliveries,
        ROUND(AVG(o.delivery_minutes), 2) AS average_delivery_minutes
    FROM delivery_agent d
    JOIN orders o ON o.agentid = d.agentid
    GROUP BY d.agentid, d.agent_name
)
SELECT
    *,
    DENSE_RANK() OVER (ORDER BY total_deliveries DESC) AS delivery_rank
FROM agent_performance
ORDER BY delivery_rank;


-- ============================================================
-- Q7. Average delivery time by city, fastest to slowest
--     City is taken from the delivery-agent assignment dimension.
-- ============================================================
SELECT
    d.city,
    ROUND(AVG(o.delivery_minutes), 2) AS average_delivery_minutes
FROM delivery_agent d
JOIN orders o ON o.agentid = d.agentid
GROUP BY d.city
ORDER BY average_delivery_minutes ASC;


-- ============================================================
-- Q8. Restaurants with orders in 2023 but none in 2022
-- ============================================================
SELECT
    r.restaurantid,
    r.restaurant_name,
    r.cuisine_type
FROM restaurant r
WHERE EXISTS (
    SELECT 1
    FROM orders o23
    WHERE o23.restaurantid = r.restaurantid
      AND o23.order_date >= '2023-01-01'
      AND o23.order_date < '2024-01-01'
)
AND NOT EXISTS (
    SELECT 1
    FROM orders o22
    WHERE o22.restaurantid = r.restaurantid
      AND o22.order_date >= '2022-01-01'
      AND o22.order_date < '2023-01-01'
)
ORDER BY r.restaurantid;


-- ============================================================
-- Q9. Customers with more than 5 orders and average order value > ₹600
-- ============================================================
SELECT
    c.customerid,
    c.customer_name,
    COUNT(o.orderid) AS order_count,
    ROUND(AVG(o.order_amount), 2) AS average_order_value
FROM customers c
JOIN orders o ON o.customerid = c.customerid
GROUP BY c.customerid, c.customer_name
HAVING COUNT(o.orderid) > 5
   AND AVG(o.order_amount) > 600
ORDER BY average_order_value DESC;


-- ============================================================
-- Q10. Revenue, orders and average order value by year (2020–2023)
-- ============================================================
SELECT
    YEAR(order_date) AS order_year,
    COUNT(orderid) AS total_orders,
    ROUND(SUM(order_amount), 2) AS total_revenue,
    ROUND(AVG(order_amount), 2) AS average_order_value
FROM orders
WHERE order_date >= '2020-01-01'
  AND order_date < '2024-01-01'
GROUP BY YEAR(order_date)
ORDER BY order_year;


-- ============================================================
-- Q11. Highest average-rated restaurant in each cuisine, with orders
-- ============================================================
WITH restaurant_ratings AS (
    SELECT
        r.restaurantid,
        r.restaurant_name,
        r.cuisine_type,
        COUNT(o.orderid) AS total_orders,
        ROUND(AVG(o.rating), 2) AS average_order_rating,
        RANK() OVER (
            PARTITION BY r.cuisine_type
            ORDER BY AVG(o.rating) DESC
        ) AS cuisine_rating_rank
    FROM restaurant r
    JOIN orders o ON o.restaurantid = r.restaurantid
    GROUP BY r.restaurantid, r.restaurant_name, r.cuisine_type
)
SELECT
    restaurantid,
    restaurant_name,
    cuisine_type,
    total_orders,
    average_order_rating
FROM restaurant_ratings
WHERE cuisine_rating_rank = 1
ORDER BY cuisine_type;


-- ============================================================
-- Q12. Payment mode: transaction count, revenue and revenue share
-- ============================================================
SELECT
    payment_mode,
    COUNT(orderid) AS transaction_count,
    ROUND(SUM(order_amount), 2) AS total_revenue,
    ROUND(
        100.0 * SUM(order_amount) / NULLIF((SELECT SUM(order_amount) FROM orders), 0),
        2
    ) AS revenue_share_percentage
FROM orders
GROUP BY payment_mode
ORDER BY total_revenue DESC;


-- ============================================================
-- Q13. Restaurant with highest percentage revenue growth, 2022 to 2023
--     Only restaurants with positive 2022 revenue are included.
-- ============================================================
WITH yearly_revenue AS (
    SELECT
        r.restaurantid,
        r.restaurant_name,
        SUM(CASE
            WHEN o.order_date >= '2022-01-01' AND o.order_date < '2023-01-01'
            THEN o.order_amount ELSE 0
        END) AS revenue_2022,
        SUM(CASE
            WHEN o.order_date >= '2023-01-01' AND o.order_date < '2024-01-01'
            THEN o.order_amount ELSE 0
        END) AS revenue_2023
    FROM restaurant r
    JOIN orders o ON o.restaurantid = r.restaurantid
    WHERE o.order_date >= '2022-01-01'
      AND o.order_date < '2024-01-01'
    GROUP BY r.restaurantid, r.restaurant_name
)
SELECT
    restaurantid,
    restaurant_name,
    ROUND(revenue_2022, 2) AS revenue_2022,
    ROUND(revenue_2023, 2) AS revenue_2023,
    ROUND(100.0 * (revenue_2023 - revenue_2022) / NULLIF(revenue_2022, 0), 2)
        AS revenue_growth_percentage
FROM yearly_revenue
WHERE revenue_2022 > 0
ORDER BY revenue_growth_percentage DESC
LIMIT 1;


-- ============================================================
-- Q14. Orders and revenue by year for the 5 most active customers
--     (2020–2023)
-- ============================================================
WITH customer_activity AS (
    SELECT
        c.customerid,
        c.customer_name,
        COUNT(o.orderid) AS total_orders
    FROM customers c
    JOIN orders o ON o.customerid = c.customerid
    WHERE o.order_date >= '2020-01-01'
      AND o.order_date < '2024-01-01'
    GROUP BY c.customerid, c.customer_name
    ORDER BY total_orders DESC
    LIMIT 5
)
SELECT
    ca.customerid,
    ca.customer_name,
    YEAR(o.order_date) AS order_year,
    COUNT(o.orderid) AS yearly_orders,
    ROUND(SUM(o.order_amount), 2) AS yearly_revenue
FROM customer_activity ca
JOIN orders o ON o.customerid = ca.customerid
WHERE o.order_date >= '2020-01-01'
  AND o.order_date < '2024-01-01'
GROUP BY ca.customerid, ca.customer_name, YEAR(o.order_date)
ORDER BY ca.total_orders DESC, ca.customerid, order_year;


-- ============================================================
-- Q15. City-level fleet capacity: agents, delivered orders,
--      average orders per agent
-- ============================================================
SELECT
    da.city,
    COUNT(DISTINCT da.agentid) AS total_delivery_agents,
    COUNT(DISTINCT CASE
        WHEN o.order_status = 'Delivered' THEN o.orderid
    END) AS total_orders_delivered,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN o.order_status = 'Delivered' THEN o.orderid
        END) / NULLIF(COUNT(DISTINCT da.agentid), 0),
        2
    ) AS average_delivered_orders_per_agent
FROM delivery_agent da
LEFT JOIN orders o ON o.agentid = da.agentid
GROUP BY da.city
ORDER BY total_orders_delivered DESC;


-- ============================================================
-- Q16. Duplicate customer records: same name and email, different IDs
-- ============================================================
SELECT
    customer_name,
    email,
    COUNT(DISTINCT customerid) AS customer_id_count,
    GROUP_CONCAT(DISTINCT customerid ORDER BY customerid) AS customer_ids
FROM customers
GROUP BY customer_name, email
HAVING COUNT(DISTINCT customerid) > 1;


-- ============================================================
-- Q17. Agents with more than 50 orders in a single calendar day
-- ============================================================
SELECT
    o.agentid,
    DATE(o.order_date) AS order_day,
    COUNT(o.orderid) AS order_count
FROM orders o
GROUP BY o.agentid, DATE(o.order_date)
HAVING COUNT(o.orderid) > 50
ORDER BY order_count DESC, o.agentid;


-- ============================================================
-- Q18. Orders more than 3 times the platform-wide average order amount
-- ============================================================
SELECT
    orderid,
    customerid,
    restaurantid,
    agentid,
    order_date,
    order_amount,
    ROUND((SELECT AVG(order_amount) FROM orders), 2) AS platform_average
FROM orders
WHERE order_amount > 3 * (SELECT AVG(order_amount) FROM orders)
ORDER BY order_amount DESC;


-- ============================================================
-- Q19. Deliveries taking more than 180 minutes
--      Include restaurant, agent, city and delivery time.
-- ============================================================
SELECT
    o.orderid,
    r.restaurant_name,
    da.agent_name,
    da.city,
    o.delivery_minutes,
    o.order_date
FROM orders o
JOIN restaurant r ON r.restaurantid = o.restaurantid
JOIN delivery_agent da ON da.agentid = o.agentid
WHERE o.delivery_minutes > 180
ORDER BY o.delivery_minutes DESC;


-- ============================================================
-- Q20. Orders placed before the customer's Member_Since date
-- ============================================================
SELECT
    c.customerid,
    c.customer_name,
    c.member_since,
    o.orderid,
    o.order_date,
    o.order_amount
FROM customers c
JOIN orders o ON o.customerid = c.customerid
WHERE o.order_date < c.member_since
ORDER BY o.order_date;


-- ============================================================
-- Q21. Orders linked to duplicate customer IDs
--      Show paired original/duplicate IDs and order details.
--      Duplicate IDs are paired once using the lower ID as the
--      first ID in the pair; adjust if your audit convention differs.
-- ============================================================
WITH duplicate_customers AS (
    SELECT
        customer_name,
        email
    FROM customers
    GROUP BY customer_name, email
    HAVING COUNT(DISTINCT customerid) > 1
),
duplicate_pairs AS (
    SELECT
        dc.customer_name,
        dc.email,
        c1.customerid AS customer_id_1,
        c2.customerid AS customer_id_2
    FROM duplicate_customers dc
    JOIN customers c1
      ON c1.customer_name = dc.customer_name
     AND c1.email = dc.email
    JOIN customers c2
      ON c2.customer_name = c1.customer_name
     AND c2.email = c1.email
     AND c1.customerid < c2.customerid
)
SELECT
    dp.customer_name,
    dp.email,
    dp.customer_id_1,
    dp.customer_id_2,
    o.orderid,
    o.order_date,
    o.order_amount,
    o.customerid AS order_customer_id
FROM duplicate_pairs dp
JOIN orders o
  ON o.customerid = dp.customer_id_2
ORDER BY dp.customer_name, o.order_date;


-- ============================================================
-- End of QuickBite SQL analysis
-- ============================================================
