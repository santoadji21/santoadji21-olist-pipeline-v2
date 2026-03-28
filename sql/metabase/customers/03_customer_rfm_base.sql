-- Customer RFM Base Data
SELECT
    customer_id,
    MAX(order_purchase_timestamp) AS last_purchase_date,
    COUNT(DISTINCT order_id) AS frequency,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS monetary_value
FROM warehouse.fact_sales_enriched
GROUP BY customer_id;
