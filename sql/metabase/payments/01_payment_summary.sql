-- Payment Summary
SELECT
    payment_count,
    max_installments,
    total_rows,
    total_payment_value,
    avg_payment_value
FROM analytics.vw_payment_summary
ORDER BY payment_count, max_installments;
