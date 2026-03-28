-- 05_customer_summary.sql
CREATE OR REPLACE VIEW analytics.vw_customer_summary AS
SELECT
    customer_id,
    customer_key,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_spent,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_spent
FROM warehouse.fact_sales_enriched
GROUP BY customer_id, customer_key
ORDER BY total_spent DESC;
