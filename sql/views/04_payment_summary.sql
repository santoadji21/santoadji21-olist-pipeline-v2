-- 04_payment_summary.sql
CREATE OR REPLACE VIEW analytics.vw_payment_summary AS
SELECT
    payment_count,
    max_installments,
    COUNT(*) AS total_rows,
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(AVG(avg_payment_value)::numeric, 2) AS avg_payment_value
FROM warehouse.fact_sales_enriched
GROUP BY payment_count, max_installments
ORDER BY payment_count, max_installments;
