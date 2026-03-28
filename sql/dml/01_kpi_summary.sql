-- 01_kpi_summary.sql

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS total_order_items
FROM warehouse.fact_sales_enriched;

SELECT ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales
FROM warehouse.fact_sales_enriched;

SELECT ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value
FROM warehouse.fact_sales_enriched;

SELECT ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_order_item_value
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS delayed_order_items
FROM warehouse.fact_sales_enriched
WHERE is_delayed = 1;
