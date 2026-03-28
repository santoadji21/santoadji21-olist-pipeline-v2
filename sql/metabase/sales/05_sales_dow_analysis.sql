-- Sales by Day of Week
SELECT
    EXTRACT(DOW FROM order_purchase_timestamp) AS day_of_week,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY EXTRACT(DOW FROM order_purchase_timestamp)
ORDER BY day_of_week;
