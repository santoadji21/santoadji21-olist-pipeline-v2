-- 02_sales_by_product.sql

SELECT
    product_id,
    COUNT(*) AS items_sold,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;

SELECT
    product_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;

SELECT
    product_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY avg_revenue_per_item DESC;
