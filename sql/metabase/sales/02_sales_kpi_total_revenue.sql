-- KPI: Total Revenue
SELECT
    ROUND(SUM(total_gross_sales)::numeric, 2) AS total_revenue
FROM analytics.vw_sales_daily;
