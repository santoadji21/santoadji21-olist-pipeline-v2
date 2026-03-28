-- Freight Value Analysis
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    ROUND(AVG(freight_value)::numeric, 2) AS avg_freight_value,
    ROUND(SUM(freight_value)::numeric, 2) AS total_freight_value
FROM warehouse.fact_sales_enriched
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;
