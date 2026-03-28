-- Top Product Detail Table
SELECT
    product_id,
    total_items_sold,
    total_orders,
    total_revenue,
    avg_revenue_per_item
FROM analytics.vw_top_products
ORDER BY total_revenue DESC
LIMIT 25;
