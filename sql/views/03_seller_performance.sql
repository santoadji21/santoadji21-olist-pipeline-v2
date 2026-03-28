-- 03_seller_performance.sql
CREATE OR REPLACE VIEW analytics.vw_seller_performance AS
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_value,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY total_revenue DESC;
