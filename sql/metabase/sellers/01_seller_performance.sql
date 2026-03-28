-- Seller Performance
SELECT
    seller_id,
    total_orders,
    total_items_sold,
    total_revenue,
    avg_item_value,
    delayed_items
FROM analytics.vw_seller_performance
ORDER BY total_revenue DESC;
