-- Top 10 Products by Revenue
SELECT
    product_id,
    total_revenue
FROM analytics.vw_top_products
ORDER BY total_revenue DESC
LIMIT 10;
