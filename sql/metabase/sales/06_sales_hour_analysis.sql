-- Sales by Hour of Day
SELECT
    EXTRACT(HOUR FROM order_purchase_timestamp) AS hour_of_day,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY EXTRACT(HOUR FROM order_purchase_timestamp)
ORDER BY hour_of_day;
