-- Installment Distribution
SELECT
    max_installments,
    SUM(total_rows) AS total_records
FROM analytics.vw_payment_summary
GROUP BY max_installments
ORDER BY max_installments;
