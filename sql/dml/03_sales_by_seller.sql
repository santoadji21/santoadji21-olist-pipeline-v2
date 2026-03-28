-- 03_sales_by_seller.sql

SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY total_revenue DESC;

SELECT
    seller_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_value
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY avg_item_value DESC;

SELECT
    seller_id,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY delayed_items DESC;
