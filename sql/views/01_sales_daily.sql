-- 01_sales_daily.sql
CREATE OR REPLACE VIEW analytics.vw_sales_daily AS
SELECT
    DATE(order_purchase_timestamp) AS order_date,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_order_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales,
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_order_item_value,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY DATE(order_purchase_timestamp);
