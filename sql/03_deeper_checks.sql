USE SalesDW;
GO

-- 1. Data types (dates stored as text is a common import problem)
SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN ('fact_sales','dim_date','sales_targets','dim_customer')
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- 2. dim_date range vs fact range
SELECT MIN(date) AS first_date, MAX(date) AS last_date FROM dim_date;

-- 3. Target grain: should be exactly 1 row per region/year/month
SELECT region, year, month, COUNT(*) AS n
FROM sales_targets GROUP BY region, year, month HAVING COUNT(*) > 1;

SELECT region, year, COUNT(*) AS months
FROM sales_targets GROUP BY region, year ORDER BY region, year;

-- 4. How is_returned is encoded
SELECT is_returned, COUNT(*) AS n,
       SUM(sales) AS sales, SUM(profit) AS profit
FROM fact_sales GROUP BY is_returned;

-- 5. Suspicious values
SELECT
  SUM(CASE WHEN quantity <= 0 THEN 1 ELSE 0 END)   AS bad_qty,
  SUM(CASE WHEN sales < 0 THEN 1 ELSE 0 END)       AS neg_sales,
  SUM(CASE WHEN profit < 0 THEN 1 ELSE 0 END)      AS loss_lines,
  SUM(CASE WHEN discount < 0 OR discount > 1 THEN 1 ELSE 0 END) AS bad_discount
FROM fact_sales;

-- 6. Orders before the customer signed up
SELECT COUNT(*) AS order_before_signup
FROM fact_sales f JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE f.order_date < c.signup_date;

-- 7. Region/state mismatch between dim_customer and dim_city
SELECT COUNT(*) AS mismatches
FROM dim_customer c JOIN dim_city d ON c.city_id = d.city_id
WHERE c.region <> d.region OR c.state <> d.state OR c.city <> d.city;

-- 8. Unused dimension rows
SELECT COUNT(*) AS customers_no_sales FROM dim_customer c
WHERE NOT EXISTS (SELECT 1 FROM fact_sales f WHERE f.customer_id = c.customer_id);

SELECT COUNT(*) AS products_no_sales FROM dim_product p
WHERE NOT EXISTS (SELECT 1 FROM fact_sales f WHERE f.product_id = p.product_id);

-- 9. Duplicate order lines
SELECT order_id, line_number, COUNT(*) AS n
FROM fact_sales GROUP BY order_id, line_number HAVING COUNT(*) > 1;