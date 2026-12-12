USE SalesDW;
GO

-- 1. Headline KPIs
SELECT
    SUM(gross_sales)                                    AS gross_sales,
    SUM(net_sales)                                      AS net_sales,
    SUM(net_profit)                                     AS net_profit,
    CAST(100.0 * SUM(net_profit) / NULLIF(SUM(net_sales),0) AS DECIMAL(5,2)) AS net_margin_pct,
    COUNT(DISTINCT order_id)                            AS orders,
    COUNT(DISTINCT customer_id)                         AS active_customers,
    CAST(100.0 * SUM(CAST(is_returned AS INT)) / COUNT(*) AS DECIMAL(5,2)) AS return_rate_pct
FROM vw_sales_clean;

-- 2. Yearly trend with YoY growth
WITH yearly AS (
    SELECT year, 
        SUM(net_sales) AS net_sales, 
        SUM(net_profit) AS net_profit
    FROM vw_sales_clean GROUP BY year
)
SELECT year, net_sales, net_profit,
       CAST(100.0 * (net_sales - LAG(net_sales) OVER (ORDER BY year))
            / NULLIF(LAG(net_sales) OVER (ORDER BY year),0) AS DECIMAL(6,2)) AS yoy_growth_pct
FROM yearly ORDER BY year;

-- 3. Regional performance
SELECT region,
       SUM(net_sales)  AS net_sales,
       SUM(net_profit) AS net_profit,
       CAST(100.0 * SUM(net_profit) / NULLIF(SUM(net_sales),0) AS DECIMAL(5,2)) AS margin_pct
FROM vw_sales_clean GROUP BY region ORDER BY net_sales DESC;

-- 4. Actual vs target by region and year
WITH actual AS (
    SELECT region, year, SUM(net_sales) AS net_sales
    FROM vw_sales_clean GROUP BY region, year
), target AS (
    SELECT region, year, SUM(target_sales) AS target_sales
    FROM sales_targets GROUP BY region, year
)
SELECT t.region, t.year, a.net_sales, t.target_sales,
       CAST(100.0 * a.net_sales / NULLIF(t.target_sales,0) AS DECIMAL(6,2)) AS attainment_pct
FROM target t JOIN actual a ON a.region = t.region AND a.year = t.year
ORDER BY t.region, t.year;

-- 5. Why lines lose money: profitability by discount band
SELECT
    CASE WHEN discount = 0 THEN '0%'
         WHEN discount <= 0.10 THEN '1-10%'
         WHEN discount <= 0.20 THEN '11-20%'
         WHEN discount <= 0.30 THEN '21-30%'
         ELSE '30%+' END AS discount_band,
    COUNT(*) AS lines,
    SUM(CASE WHEN gross_profit < 0 THEN 1 ELSE 0 END) AS loss_lines,
    SUM(gross_sales)  AS sales,
    SUM(gross_profit) AS profit
FROM vw_sales_clean
GROUP BY CASE WHEN discount = 0 THEN '0%'
              WHEN discount <= 0.10 THEN '1-10%'
              WHEN discount <= 0.20 THEN '11-20%'
              WHEN discount <= 0.30 THEN '21-30%'
              ELSE '30%+' END
ORDER BY MIN(discount);

-- 6. Category and subcategory
SELECT category, subcategory,
       SUM(net_sales) AS net_sales, SUM(net_profit) AS net_profit,
       CAST(100.0 * SUM(net_profit) / NULLIF(SUM(net_sales),0) AS DECIMAL(5,2)) AS margin_pct
FROM vw_sales_clean GROUP BY category, subcategory
ORDER BY net_profit DESC;

-- 7. Customer segments
SELECT segment,
       COUNT(DISTINCT customer_id) AS customers,
       SUM(net_sales) AS net_sales,
       CAST(SUM(net_sales) / NULLIF(COUNT(DISTINCT customer_id),0) AS DECIMAL(12,2)) AS sales_per_customer
FROM vw_sales_clean GROUP BY segment ORDER BY net_sales DESC;