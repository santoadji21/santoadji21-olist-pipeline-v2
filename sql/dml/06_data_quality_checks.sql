-- 06_data_quality_checks.sql

SELECT COUNT(*) AS null_customer_key_count
FROM warehouse.fact_sales_enriched
WHERE customer_key IS NULL;

SELECT COUNT(*) AS null_product_key_count
FROM warehouse.fact_sales_enriched
WHERE product_key IS NULL;

SELECT COUNT(*) AS null_seller_key_count
FROM warehouse.fact_sales_enriched
WHERE seller_key IS NULL;

SELECT
    COUNT(*) - COUNT(DISTINCT (order_id, order_item_id)) AS duplicate_order_item_rows
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS null_order_id_count
FROM warehouse.fact_sales_enriched
WHERE order_id IS NULL;

SELECT COUNT(*) AS negative_gross_sales_rows
FROM warehouse.fact_sales_enriched
WHERE gross_sales_value < 0;

SELECT COUNT(*) AS negative_payment_rows
FROM warehouse.fact_sales_enriched
WHERE total_payment_value < 0;
