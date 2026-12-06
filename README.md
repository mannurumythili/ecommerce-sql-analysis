# E-Commerce Sales & Customer Analytics (SQL)

An end-to-end SQL project on a real e-commerce dataset. I designed a relational database in MySQL, loaded and cleaned about 100,000 orders, and wrote analytical queries to answer business questions about sales, products, delivery performance and customer satisfaction.

## Dataset
- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)
- **Size:** 99,441 orders across 8 related tables
- **Period covered:** September 2016 to October 2018 (first order 2016-09-04, last order 2018-10-17)
- Revenue is measured as the sum of item prices (freight excluded) for **delivered** orders only.

## Tools
- MySQL 8, MySQL Workbench
- SQL: joins, aggregation, CASE, CTEs, window functions, views, indexes

## Database Design
![ER diagram](er_diagram.png)

| Table | What it holds |
|---|---|
| `customers` | customer location (one `customer_id` per order; `customer_unique_id` identifies the real person) |
| `orders` | order status and timestamps |
| `order_items` | products, sellers and prices in each order |
| `order_payments` | payment type and value |
| `order_reviews` | review score and comments |
| `products` | product attributes and Portuguese category |
| `sellers` | seller location |
| `category_translation` | Portuguese to English category names |

**Design notes**
- `order_items` and `order_payments` use **composite primary keys**, because one order can have several items and several payments.
- `order_reviews` has no primary key, because `review_id` is repeated in the source data.
- `category_translation` is joined to `products` in queries but has **no foreign key**, because some product categories have no translation and the constraint would reject those rows.
- Money columns use `DECIMAL(10,2)` to avoid rounding errors.

## Data Cleaning
- Blank numeric and date cells in the CSV files were loaded as `NULL` using `NULLIF`, instead of being stored as `0` or invalid dates.
- Revenue analysis uses only orders with status `delivered`. Canceled and unavailable orders are excluded.
- 2016 contains very few orders, so month-over-month growth starts from January 2017.
- One review row was skipped during loading (99,223 loaded) because of messy comment text. [update or remove after checking]

## Key Findings
<!-- Replace the [ ] values with your own results -->
- **97% of orders were delivered** (96,478 of 99,441). Canceled and unavailable orders together are about 1.2%.
- **Revenue peaked in 2017-11**, the Black Friday month.
- **`health_beauty` is the top category by revenue**, but it does not have the most orders. Another category sells more orders at a lower average price, so "most popular" and "most profitable" are different questions.
- **Late delivery hurts satisfaction:** orders delivered after the estimated date averaged a review score of **2.57**, compared with **4.29** for on-time orders.
- Average delivery time is **12.5 days**, and **8.11%** of delivered orders arrived after the estimated date.
- The top state by revenue is **SP (São Paulo)** with about 5.07M in revenue from 40,501 orders, followed by **RJ** (about 1.76M) and **MG** (about 1.55M). The top 3 states account for **[X]%** of revenue.
- The highest month-over-month growth was in **2017-02** (**[X]%**). This is partly because January 2017 was a very small base, so the Black Friday spike in 2017-11 is the more meaningful growth signal.

## Queries
All queries are in [`analysis.sql`](analysis.sql), numbered Q0 to Q13 with tags for searching.

| # | Question | SQL skills |
|---|---|---|
| Q1 to Q4 | Orders by status, year, date range and month | GROUP BY, YEAR, MONTH, MIN, MAX |
| Q5 | Monthly revenue | JOIN, DATE_FORMAT, SUM |
| Q6, Q7 | Top categories by revenue and by orders, average price | 4-table JOIN, AVG |
| Q8 | Delivery time and late percentage | DATEDIFF, conditional SUM |
| Q9 | Review score for late vs on-time orders | CASE WHEN, JOIN |
| Q10 | Revenue by state | 3-table JOIN |
| Q11 | Month-over-month revenue growth | CTE, LAG() |
| Q12 | Top 3 categories per year | CTEs, RANK() OVER (PARTITION BY) |
| V1, Q13 | Reusable view of delivered sales | CREATE VIEW |
| I1, I2 | Indexes on order date and status | CREATE INDEX, EXPLAIN |

## How to Run
1. Download the dataset from Kaggle and unzip it.
2. Create the database: `CREATE DATABASE ecommerce_analytics;`
3. Run `schema.sql` to create the tables.
4. Open `load_data.sql`, **change the file paths** to where you saved the CSV files, and run it. Enable `local_infile` first (`SET GLOBAL local_infile = 1;`, and add `OPT_LOCAL_INFILE=1` to the connection settings in Workbench).
5. Run the queries in `analysis.sql`.

## Repository Files
- `schema.sql`: table definitions
- `load_data.sql`: data loading statements
- `analysis.sql`: all analysis queries
- `er_diagram.png`: database diagram

## What I Learned
- Designing tables with primary keys, foreign keys and composite keys
- Handling missing values correctly when importing data
- Writing multi-table joins, CTEs and window functions to answer business questions
- Turning query results into findings, and being careful about the difference between association and cause
