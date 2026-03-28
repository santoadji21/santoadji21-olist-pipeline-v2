-- KPI: Total Orders
SELECT
    SUM(total_orders) AS total_orders
FROM analytics.vw_sales_daily;
