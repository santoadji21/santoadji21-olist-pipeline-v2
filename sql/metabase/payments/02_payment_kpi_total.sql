-- KPI: Total Payment Value
SELECT
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value
FROM analytics.vw_payment_summary;
