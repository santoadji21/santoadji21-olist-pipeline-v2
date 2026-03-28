-- Seller Delay Rate
SELECT
    seller_id,
    total_orders,
    delayed_items,
    ROUND((delayed_items::numeric / NULLIF(total_items_sold, 0)) * 100, 2) AS delay_percentage
FROM analytics.vw_seller_performance
WHERE total_orders > 50  -- Filter for sellers with significant volume
ORDER BY delay_percentage DESC
LIMIT 50;
