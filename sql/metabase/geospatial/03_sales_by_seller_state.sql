-- Sales by Seller State
SELECT
    ds.seller_state,
    COUNT(DISTINCT ds.seller_id) AS unique_sellers,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_seller ds ON f.seller_key = ds.seller_key
GROUP BY ds.seller_state
ORDER BY total_revenue DESC;
