USE SalesDW;
GO

-- 1. Row counts
SELECT 'fact_sales' AS tbl, COUNT(*) AS n FROM fact_sales
UNION ALL SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL SELECT 'dim_city', COUNT(*) FROM dim_city
UNION ALL SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL SELECT 'sales_targets', COUNT(*) FROM sales_targets;

-- 2. Duplicate primary keys
SELECT sales_line_id, COUNT(*) AS n FROM fact_sales
GROUP BY sales_line_id HAVING COUNT(*) > 1;

-- 3. Orphan foreign keys (expect 0 rows)
SELECT DISTINCT f.customer_id FROM fact_sales f
LEFT JOIN dim_customer c ON f.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT DISTINCT f.product_id FROM fact_sales f
LEFT JOIN dim_product p ON f.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 4. NULLs in key columns
SELECT
  SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
  SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END)      AS null_sales,
  SUM(CASE WHEN profit IS NULL THEN 1 ELSE 0 END)     AS null_profit
FROM fact_sales;

-- 5. Logic checks
SELECT COUNT(*) AS ship_before_order FROM fact_sales WHERE ship_date < order_date;
SELECT COUNT(*) AS profit_mismatch FROM fact_sales WHERE ABS(profit - (sales - cost)) > 0.01;
SELECT COUNT(*) AS sales_mismatch FROM fact_sales
WHERE ABS(sales - quantity * unit_price * (1 - discount)) > 0.01;

-- 6. Date range and target coverage
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order FROM fact_sales;
SELECT region, year, COUNT(*) AS months FROM sales_targets GROUP BY region, year ORDER BY region, year;