-- 02_top_products.sql
CREATE OR REPLACE VIEW analytics.vw_top_products AS
SELECT
    product_id,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;
