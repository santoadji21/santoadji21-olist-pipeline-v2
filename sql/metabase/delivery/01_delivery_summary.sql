-- Delivery Summary
SELECT
    order_status,
    total_items,
    avg_delivery_days,
    avg_estimated_delivery_days,
    delayed_items
FROM analytics.vw_delivery_summary
ORDER BY total_items DESC;
