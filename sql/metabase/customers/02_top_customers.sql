-- Top 20 Customers by Spend
SELECT
    customer_id,
    total_spent,
    total_orders
FROM analytics.vw_customer_summary
ORDER BY total_spent DESC
LIMIT 20;
