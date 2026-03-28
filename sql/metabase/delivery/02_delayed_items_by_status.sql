-- Delayed Items by Status
SELECT
    order_status,
    delayed_items
FROM analytics.vw_delivery_summary
ORDER BY delayed_items DESC;
