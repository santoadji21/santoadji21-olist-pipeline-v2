-- Top 10 Sellers by Revenue
SELECT
    seller_id,
    total_revenue
FROM analytics.vw_seller_performance
ORDER BY total_revenue DESC
LIMIT 10;
