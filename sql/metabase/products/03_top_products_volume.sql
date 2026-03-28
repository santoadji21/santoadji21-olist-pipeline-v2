-- Top 10 Products by Units Sold
SELECT
    product_id,
    total_items_sold
FROM analytics.vw_top_products
ORDER BY total_items_sold DESC
LIMIT 10;
