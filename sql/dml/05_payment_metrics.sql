-- 05_payment_metrics.sql

SELECT
    payment_count,
    COUNT(*) AS total_rows
FROM warehouse.fact_sales_enriched
GROUP BY payment_count
ORDER BY payment_count;

SELECT
    max_installments,
    COUNT(*) AS total_rows
FROM warehouse.fact_sales_enriched
GROUP BY max_installments
ORDER BY max_installments;

SELECT
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales
FROM warehouse.fact_sales_enriched;

SELECT
    ROUND(AVG(avg_payment_value)::numeric, 2) AS avg_payment_value
FROM warehouse.fact_sales_enriched;
