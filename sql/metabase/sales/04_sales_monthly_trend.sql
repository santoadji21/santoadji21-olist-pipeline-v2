-- Monthly Sales Trend
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(total_gross_sales) AS total_revenue,
    SUM(total_orders) AS total_orders
FROM analytics.vw_sales_daily
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
