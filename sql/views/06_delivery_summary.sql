-- 06_delivery_summary.sql
CREATE OR REPLACE VIEW analytics.vw_delivery_summary AS
SELECT
    order_status,
    COUNT(*) AS total_items,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(estimated_delivery_days)::numeric, 2) AS avg_estimated_delivery_days,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY order_status
ORDER BY total_items DESC;
