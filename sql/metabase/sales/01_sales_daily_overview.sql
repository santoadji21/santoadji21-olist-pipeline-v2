-- Sales Daily Overview
SELECT
    order_date,
    total_orders,
    total_order_items,
    total_gross_sales,
    total_payment_value,
    avg_order_item_value,
    delayed_items
FROM analytics.vw_sales_daily
ORDER BY order_date;
