-- Delivery Time Monthly Trend
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(estimated_delivery_days)::numeric, 2) AS avg_estimated_delivery_days
FROM warehouse.fact_sales_enriched
WHERE delivery_days IS NOT NULL
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;
