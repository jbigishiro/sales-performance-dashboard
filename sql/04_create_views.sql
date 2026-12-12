USE SalesDW;
GO

CREATE OR ALTER VIEW vw_sales_clean AS
SELECT
    f.sales_line_id,
    f.order_id,
    f.line_number,
    f.order_date,
    f.ship_date,
    DATEDIFF(DAY, f.order_date, f.ship_date)      AS days_to_ship,
    f.ship_mode,

    -- customer
    f.customer_id,
    c.customer_name,
    c.segment,
    c.region,
    c.state,
    c.city,

    -- product
    f.product_id,
    p.product_name,
    p.category,
    p.subcategory,

    -- date attributes
    d.year,
    d.quarter,
    d.month,
    d.month_name,
    d.year_month,
    d.is_weekend,

    -- measures (gross = all lines)
    f.quantity,
    f.unit_price,
    f.discount,
    f.sales        AS gross_sales,
    f.cost,
    f.profit       AS gross_profit,
    f.is_returned,

    -- measures (net = excluding returned lines)
    CASE WHEN f.is_returned = 0 THEN f.sales  ELSE 0 END AS net_sales,
    CASE WHEN f.is_returned = 0 THEN f.profit ELSE 0 END AS net_profit
FROM fact_sales f
JOIN dim_customer c ON f.customer_id = c.customer_id
JOIN dim_product  p ON f.product_id  = p.product_id
JOIN dim_date     d ON f.order_date  = d.[date];
GO

-- Validation: view must keep every fact row (expect 30827)
SELECT COUNT(*) AS view_rows FROM vw_sales_clean;