-- Top Products with Category
SELECT
    f.product_id,
    dp.product_category_name,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(f.gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched f
LEFT JOIN warehouse.dim_product dp
    ON f.product_key = dp.product_key
GROUP BY f.product_id, dp.product_category_name
ORDER BY total_revenue DESC;
