-- FOOD RETAIL SALES ANALYSIS (MySQL 8)
-- How to run:
--   1. Run PART 1.
--   2. If grocery_raw is empty, import your CSV: right-click grocery_raw
--      in the left panel > Table Data Import Wizard.
--   3. Run PART 2 onwards.
-- The raw table is never changed or deleted.

-- =========================================================
-- PART 1: DATABASE AND RAW TABLE
-- =========================================================
CREATE DATABASE IF NOT EXISTS food_retail;
USE food_retail;

CREATE TABLE IF NOT EXISTS grocery_raw (
    transaction_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_id      INT,
    store_name       VARCHAR(50),
    transaction_date DATE,
    aisle            VARCHAR(50),
    product_name     VARCHAR(50),
    quantity         DECIMAL(4,1),
    unit_price       DECIMAL(8,2),
    total_amount     DECIMAL(10,2),
    discount_amount  DECIMAL(10,2),
    final_amount     DECIMAL(10,2),
    loyalty_points   INT
);

-- =========================================================
-- PART 2: CHECK THE RAW DATA
-- =========================================================
SELECT COUNT(*) AS total_rows FROM grocery_raw;          -- expect 1980

SELECT COUNT(*) AS blank_stores                          -- expect 25
FROM grocery_raw
WHERE store_name IS NULL OR TRIM(store_name) = '';

SELECT MIN(transaction_date) AS first_date,
       MAX(transaction_date) AS last_date
FROM grocery_raw;

-- A product listed in many aisles means the aisle labels are unreliable
SELECT product_name, COUNT(DISTINCT aisle) AS aisles_used
FROM grocery_raw
GROUP BY product_name
ORDER BY product_name;

-- Possible duplicate purchases
SELECT customer_id, store_name, transaction_date, product_name,
       quantity, unit_price, COUNT(*) AS times
FROM grocery_raw
GROUP BY customer_id, store_name, transaction_date, product_name,
         quantity, unit_price
HAVING COUNT(*) > 1;

-- =========================================================
-- PART 3: CLEAN AND BUILD THE STAR SCHEMA
-- =========================================================
-- Remove earlier copies so the script can be run again
DROP VIEW  IF EXISTS vw_sales_detail;
DROP TABLE IF EXISTS fact_sales, dim_store, dim_product, dim_aisle, grocery_clean;

-- Label missing stores and flag discounts bigger than the sale
CREATE TABLE grocery_clean AS
SELECT transaction_id, customer_id,
       COALESCE(NULLIF(TRIM(store_name), ''), 'unknown') AS store_name,
       transaction_date, aisle, product_name,
       CAST(quantity AS UNSIGNED) AS quantity,
       unit_price, total_amount, discount_amount, final_amount, loyalty_points,
       CASE WHEN discount_amount > total_amount THEN 1 ELSE 0 END AS discount_error_flag
FROM grocery_raw;

ALTER TABLE grocery_clean ADD PRIMARY KEY (transaction_id);

-- Lookup (dimension) tables: one row per store, product and aisle
CREATE TABLE dim_store (
    store_id INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(50) NOT NULL
);
INSERT INTO dim_store (store_name)
SELECT DISTINCT store_name FROM grocery_clean ORDER BY store_name;

CREATE TABLE dim_product (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL
);
INSERT INTO dim_product (product_name)
SELECT DISTINCT product_name FROM grocery_clean ORDER BY product_name;

CREATE TABLE dim_aisle (
    aisle_id INT AUTO_INCREMENT PRIMARY KEY,
    aisle_name VARCHAR(50) NOT NULL
);
INSERT INTO dim_aisle (aisle_name)
SELECT DISTINCT aisle FROM grocery_clean ORDER BY aisle;

-- Sales (fact) table: names are replaced by ID numbers
CREATE TABLE fact_sales AS
SELECT g.transaction_id, g.customer_id, s.store_id, p.product_id, a.aisle_id,
       g.transaction_date, g.quantity, g.unit_price, g.total_amount,
       g.discount_amount, g.final_amount, g.loyalty_points, g.discount_error_flag
FROM grocery_clean g
JOIN dim_store   s ON g.store_name   = s.store_name
JOIN dim_product p ON g.product_name = p.product_name
JOIN dim_aisle   a ON g.aisle        = a.aisle_name;

ALTER TABLE fact_sales ADD PRIMARY KEY (transaction_id);

-- A view that puts the names back, to make the questions easy to query
CREATE VIEW vw_sales_detail AS
SELECT f.transaction_id, f.customer_id, s.store_name, p.product_name, a.aisle_name,
       f.transaction_date, f.quantity, f.unit_price, f.total_amount,
       f.discount_amount, f.final_amount, f.loyalty_points, f.discount_error_flag
FROM fact_sales f
JOIN dim_store   s ON f.store_id   = s.store_id
JOIN dim_product p ON f.product_id = p.product_id
JOIN dim_aisle   a ON f.aisle_id   = a.aisle_id;

SELECT COUNT(*) AS rows_after_joins FROM vw_sales_detail;  -- expect 1980

-- =========================================================
-- PART 4: BUSINESS QUESTIONS
-- discount_error_flag = 0 keeps only valid transactions
-- =========================================================

-- 1. What are the headline numbers?
SELECT COUNT(*) AS transactions,
       COUNT(DISTINCT customer_id) AS customers,
       ROUND(SUM(final_amount), 2) AS revenue,
       ROUND(AVG(final_amount), 2) AS avg_transaction_value,
       ROUND(SUM(discount_amount), 2) AS total_discounts,
       SUM(loyalty_points) AS total_loyalty_points
FROM vw_sales_detail
WHERE discount_error_flag = 0;

-- 2. Which stores earn the most?
SELECT store_name, COUNT(*) AS transactions,
       ROUND(SUM(final_amount), 2) AS revenue,
       ROUND(AVG(final_amount), 2) AS avg_transaction_value
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY store_name
ORDER BY revenue DESC;

-- 3. Which products earn the most and sell the most units?
SELECT product_name, SUM(quantity) AS units_sold,
       ROUND(SUM(final_amount), 2) AS revenue
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY product_name
ORDER BY revenue DESC;

-- 4. Which aisles earn the most? (aisle labels are unreliable)
SELECT aisle_name, ROUND(SUM(final_amount), 2) AS revenue, COUNT(*) AS transactions
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY aisle_name
ORDER BY revenue DESC;

-- 5. How does revenue change by month? (first and last months are partial)
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month,
       ROUND(SUM(final_amount), 2) AS revenue, COUNT(*) AS transactions
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY month
ORDER BY month;

-- 6. Which stores have the highest discount rate?
SELECT store_name,
       ROUND(SUM(discount_amount), 2) AS discount_given,
       ROUND(SUM(discount_amount) / SUM(total_amount) * 100, 2) AS discount_rate_pct
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY store_name
ORDER BY discount_rate_pct DESC;

-- 7. Which day of the week is busiest?
SELECT DAYNAME(transaction_date) AS weekday, COUNT(*) AS transactions,
       ROUND(SUM(final_amount), 2) AS revenue
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY weekday, DAYOFWEEK(transaction_date)
ORDER BY DAYOFWEEK(transaction_date);

-- 8. How does transaction size differ by discount level?
SELECT CASE
         WHEN discount_amount = 0 THEN '1. No discount'
         WHEN discount_amount / total_amount < 0.10 THEN '2. Under 10%'
         WHEN discount_amount / total_amount < 0.25 THEN '3. 10% to under 25%'
         ELSE '4. 25% or more'
       END AS discount_band,
       COUNT(*) AS transactions,
       ROUND(AVG(total_amount), 2) AS avg_basket_before_discount
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY discount_band
ORDER BY discount_band;

-- 9. Who are the top 10 customers by spend?
SELECT customer_id, COUNT(*) AS visits,
       ROUND(SUM(final_amount), 2) AS total_spent,
       SUM(loyalty_points) AS loyalty_points
FROM vw_sales_detail
WHERE discount_error_flag = 0
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

-- 10. How many customers are one-time and how many are repeat?
SELECT CASE WHEN visits = 1 THEN 'one-time' ELSE 'repeat' END AS customer_type,
       COUNT(*) AS customers
FROM (SELECT customer_id, COUNT(*) AS visits
      FROM vw_sales_detail
      WHERE discount_error_flag = 0
      GROUP BY customer_id) AS t
GROUP BY customer_type;

-- 11. What is the month-on-month revenue growth?
WITH monthly AS (
    SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month,
           SUM(final_amount) AS revenue
    FROM vw_sales_detail
    WHERE discount_error_flag = 0
    GROUP BY month
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS previous_month,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month) * 100, 1) AS growth_pct
FROM monthly
ORDER BY month;

-- 12. What are the top 3 products in each store?
WITH ranked AS (
    SELECT store_name, product_name,
           ROUND(SUM(final_amount), 2) AS revenue,
           RANK() OVER (PARTITION BY store_name ORDER BY SUM(final_amount) DESC) AS rnk
    FROM vw_sales_detail
    WHERE discount_error_flag = 0
    GROUP BY store_name, product_name
)
SELECT store_name, product_name, revenue, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY store_name, rnk;

-- 13. What is the running (cumulative) revenue by month?
WITH monthly AS (
    SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS month,
           SUM(final_amount) AS revenue
    FROM vw_sales_detail
    WHERE discount_error_flag = 0
    GROUP BY month
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly
ORDER BY month;

-- 14. How much do the flagged rows affect the picture?
SELECT discount_error_flag, COUNT(*) AS rows_count,
       ROUND(SUM(final_amount), 2) AS final_amount_sum
FROM vw_sales_detail
GROUP BY discount_error_flag;
