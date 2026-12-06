-- =====================================================================
-- E-COMMERCE SALES & CUSTOMER ANALYTICS  (Olist dataset, MySQL)
-- File: analysis.sql
--
-- HOW TO SEARCH THIS FILE (Ctrl + F):
--   "Q5"            -> find a query by number
--   "revenue"       -> find every query about revenue
--   "tags:"         -> list all queries with their keywords
--   "SKILL:"        -> find queries by SQL skill (JOIN, CTE, window...)
--
-- NOTE: Revenue = SUM(price) from order_items for DELIVERED orders only
--       (freight excluded; canceled/unavailable orders excluded).
-- =====================================================================
USE ecommerce_analytics;


-- =====================================================================
-- SECTION A: DATA CHECKS
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q0 | Row count of every table (data load check)
-- tags: row count, validation, data quality, load check
-- SKILL: UNION ALL
-- ---------------------------------------------------------------------
SELECT 'customers' AS tbl, COUNT(*) AS total_rows FROM customers
UNION ALL SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'category_translation', COUNT(*) FROM category_translation
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews;


-- =====================================================================
-- SECTION B: ORDER OVERVIEW
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q1 | Number of orders in each order status
-- tags: orders, order status, delivered, canceled, distribution
-- SKILL: GROUP BY, ORDER BY, COUNT
-- Finding: ~97% of orders are 'delivered'.
-- ---------------------------------------------------------------------
select order_status,count(*)
from orders
group by order_status
order by count(*) desc;

-- ---------------------------------------------------------------------
-- Q2 | Number of orders placed in each year
-- tags: orders, yearly, trend, year
-- SKILL: GROUP BY, YEAR()
-- Finding: 2016 is a very small slice; 2018 is a partial year.
-- ---------------------------------------------------------------------
SELECT YEAR(order_purchase_timestamp) AS order_year,
       COUNT(*) AS total_orders
FROM orders
GROUP BY YEAR(order_purchase_timestamp)
ORDER BY order_year;

-- ---------------------------------------------------------------------
-- Q3 | Date range covered by the data (first and last order)
-- tags: date range, min, max, coverage
-- SKILL: MIN, MAX
-- ---------------------------------------------------------------------
SELECT MIN(order_purchase_timestamp) AS first_order,
       MAX(order_purchase_timestamp) AS last_order
FROM orders;

-- ---------------------------------------------------------------------
-- Q4 | Number of orders in each month of 2017
-- tags: orders, monthly, 2017, seasonality
-- SKILL: WHERE, GROUP BY, MONTH()
-- ---------------------------------------------------------------------
SELECT MONTH(order_purchase_timestamp) AS order_month,
       COUNT(*) AS total_orders
FROM orders
WHERE YEAR(order_purchase_timestamp) = 2017
GROUP BY MONTH(order_purchase_timestamp)
ORDER BY order_month;


-- =====================================================================
-- SECTION C: REVENUE AND PRODUCTS
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q5 | Monthly revenue and order count (delivered orders only)
-- tags: revenue, monthly, sales trend, black friday, orders
-- SKILL: JOIN (2 tables), DATE_FORMAT, SUM, COUNT DISTINCT
-- Finding: highest revenue in 2017-11 (Black Friday month).
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
       COUNT(DISTINCT o.order_id)                       AS total_orders,
       ROUND(SUM(oi.price), 2)                          AS revenue
FROM orders o
JOIN order_items oi
  ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- Q6 | Top 10 product categories by revenue
-- tags: revenue, product category, top 10, best sellers, english names
-- SKILL: JOIN (4 tables), GROUP BY, ORDER BY, LIMIT
-- Finding: health_beauty is #1 by revenue.
-- ---------------------------------------------------------------------
SELECT t.product_category_name_english AS category,
       COUNT(DISTINCT o.order_id)      AS total_orders,
       ROUND(SUM(oi.price), 2)         AS revenue
FROM orders o
JOIN order_items oi          ON o.order_id = oi.order_id
JOIN products p              ON oi.product_id = p.product_id
JOIN category_translation t  ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY t.product_category_name_english
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q7 | Top 10 categories by ORDER COUNT, with average item price
--      and revenue per order (popular vs profitable)
-- tags: product category, average price, revenue per order, popularity
-- SKILL: JOIN (4 tables), AVG, derived metric
-- Finding: most-ordered category is not the highest-revenue one,
--          because average item price differs.
-- ---------------------------------------------------------------------
SELECT t.product_category_name_english AS category,
       COUNT(DISTINCT o.order_id)      AS total_orders,
       ROUND(SUM(oi.price), 2)         AS revenue,
       ROUND(AVG(oi.price), 2)         AS avg_item_price,
       ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS revenue_per_order
FROM orders o
JOIN order_items oi  ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN category_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY t.product_category_name_english
ORDER BY total_orders DESC
LIMIT 10;


-- =====================================================================
-- SECTION D: DELIVERY AND CUSTOMER SATISFACTION
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q8 | Delivery performance: average delivery days and % late orders
-- tags: delivery, late delivery, delivery time, on time, logistics
-- SKILL: DATEDIFF, conditional SUM, IS NOT NULL
-- Note: 'late' = delivered after the estimated delivery date.
-- ---------------------------------------------------------------------
SELECT COUNT(*) AS delivered_orders,
ROUND(AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)), 1) AS avg_delivery_days,
SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_orders,
ROUND(100 * SUM(order_delivered_customer_date > order_estimated_delivery_date) / COUNT(*), 2) AS late_pct
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- ---------------------------------------------------------------------
-- Q9 | Do late deliveries get lower review scores?
-- tags: reviews, review score, late delivery, customer satisfaction
-- SKILL: CASE WHEN, JOIN, AVG, GROUP BY alias
-- Finding: late orders avg 2.57 vs on-time 4.29 (associated, not proof
--          of cause).
-- ---------------------------------------------------------------------
SELECT CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
THEN 'Late' ELSE 'On time' END AS delivery_status,
COUNT(*)   AS reviews,
ROUND(AVG(r.review_score), 2)   AS avg_review_score
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;


-- =====================================================================
-- SECTION E: CUSTOMERS AND GEOGRAPHY
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q10 | Top 10 customer states by revenue
-- tags: revenue, state, geography, customers, region
-- SKILL: JOIN (3 tables), GROUP BY, ORDER BY, LIMIT
-- ---------------------------------------------------------------------
SELECT c.customer_state,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.price), 2)    AS revenue
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;


-- =====================================================================
-- SECTION F: ADVANCED SQL (CTEs AND WINDOW FUNCTIONS)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q11 | Month-over-month revenue growth (from Jan 2017)
-- tags: revenue, growth, month over month, MoM, trend, LAG
-- SKILL: CTE (WITH), window function LAG() OVER
-- Note: starts at 2017 because 2016 data is too sparse for growth %.
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
           ROUND(SUM(oi.price), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT order_month,
       revenue,
       LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
                 / LAG(revenue) OVER (ORDER BY order_month), 1) AS growth_pct
FROM monthly
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- Q12 | Top 3 product categories by revenue in each year
-- tags: revenue, product category, ranking, top 3, per year, RANK
-- SKILL: multiple CTEs, window function RANK() OVER (PARTITION BY)
-- ---------------------------------------------------------------------
WITH cat_year AS (
    SELECT YEAR(o.order_purchase_timestamp)    AS yr,
           t.product_category_name_english     AS category,
           ROUND(SUM(oi.price), 2)             AS revenue
    FROM orders o
    JOIN order_items oi         ON o.order_id = oi.order_id
    JOIN products p             ON oi.product_id = p.product_id
    JOIN category_translation t ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY YEAR(o.order_purchase_timestamp), t.product_category_name_english
),
ranked AS (
    SELECT yr, category, revenue,
           RANK() OVER (PARTITION BY yr ORDER BY revenue DESC) AS rnk
    FROM cat_year
)
SELECT yr, category, revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY yr, rnk;


-- =====================================================================
-- SECTION G: VIEW AND INDEXES
-- NOTE: these statements CREATE objects. Running them a second time
--       gives "already exists" errors. That is normal; skip them.
-- =====================================================================

-- ---------------------------------------------------------------------
-- V1 | View: delivered order items (reusable sales dataset)
-- tags: view, delivered, reusable query, sales
-- SKILL: CREATE VIEW
-- ---------------------------------------------------------------------
CREATE VIEW vw_delivered_sales AS
SELECT o.order_id,
       o.customer_id,
       o.order_purchase_timestamp,
       oi.product_id,
       oi.seller_id,
       oi.price,
       oi.freight_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

-- ---------------------------------------------------------------------
-- Q13 | Monthly revenue using the view (same result as Q5, shorter)
-- tags: revenue, monthly, view
-- SKILL: querying a VIEW
-- ---------------------------------------------------------------------
SELECT DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
       ROUND(SUM(price), 2) AS revenue
FROM vw_delivered_sales
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- I1 | Indexes to speed up filtering on date and status
-- tags: index, performance, optimization
-- SKILL: CREATE INDEX
-- ---------------------------------------------------------------------
CREATE INDEX idx_orders_purchase_date ON orders(order_purchase_timestamp);
CREATE INDEX idx_orders_status ON orders(order_status);

-- ---------------------------------------------------------------------
-- I2 | Check that MySQL uses the index (look at the "key" column)
-- tags: explain, query plan, index, performance
-- SKILL: EXPLAIN
-- ---------------------------------------------------------------------
EXPLAIN SELECT * FROM orders WHERE order_status = 'delivered';