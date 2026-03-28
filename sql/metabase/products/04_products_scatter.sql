-- Revenue vs Units Sold
SELECT
    product_id,
    total_items_sold,
    total_revenue,
    total_orders
FROM analytics.vw_top_products
WHERE total_items_sold IS NOT NULL
  AND total_revenue IS NOT NULL;
