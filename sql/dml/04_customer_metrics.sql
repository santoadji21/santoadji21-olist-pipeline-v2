-- 04_customer_metrics.sql

SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_spent
FROM warehouse.fact_sales_enriched
GROUP BY customer_id
ORDER BY total_spent DESC;

SELECT
    customer_key,
    COUNT(DISTINCT order_id) AS total_orders
FROM warehouse.fact_sales_enriched
GROUP BY customer_key
ORDER BY total_orders DESC;

SELECT
    customer_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_spent_per_item
FROM warehouse.fact_sales_enriched
GROUP BY customer_id
ORDER BY avg_spent_per_item DESC;
