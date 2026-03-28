-- Sales by Customer State
SELECT
    dc.customer_state,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(f.delivery_days)::numeric, 2) AS avg_delivery_days
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_customer dc ON f.customer_key = dc.customer_key
GROUP BY dc.customer_state
ORDER BY total_revenue DESC;
