-- Customer Summary
SELECT
    customer_id,
    customer_key,
    total_orders,
    total_items,
    total_spent,
    avg_item_spent
FROM analytics.vw_customer_summary
ORDER BY total_spent DESC;
