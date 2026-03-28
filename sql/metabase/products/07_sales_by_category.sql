-- Sales by Product Category
SELECT
    dp.product_category_name AS category,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_product dp
    ON f.product_key = dp.product_key
WHERE dp.product_category_name IS NOT NULL
GROUP BY dp.product_category_name
ORDER BY total_revenue DESC;
