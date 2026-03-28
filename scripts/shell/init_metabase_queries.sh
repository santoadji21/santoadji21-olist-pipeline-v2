#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

mkdir -p \
  sql/metabase/sales \
  sql/metabase/products \
  sql/metabase/sellers \
  sql/metabase/payments \
  sql/metabase/customers \
  sql/metabase/delivery \
  sql/metabase/geospatial

# ---------------------------
# SALES
# ---------------------------
cat > sql/metabase/sales/01_sales_daily_overview.sql <<'SQL'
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
SQL

cat > sql/metabase/sales/02_sales_kpi_total_revenue.sql <<'SQL'
-- KPI: Total Revenue
SELECT
    ROUND(SUM(total_gross_sales)::numeric, 2) AS total_revenue
FROM analytics.vw_sales_daily;
SQL

cat > sql/metabase/sales/03_sales_kpi_total_orders.sql <<'SQL'
-- KPI: Total Orders
SELECT
    SUM(total_orders) AS total_orders
FROM analytics.vw_sales_daily;
SQL

cat > sql/metabase/sales/04_sales_monthly_trend.sql <<'SQL'
-- Monthly Sales Trend
SELECT
    DATE_TRUNC('month', order_date) AS month,
    SUM(total_gross_sales) AS total_revenue,
    SUM(total_orders) AS total_orders
FROM analytics.vw_sales_daily
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY month;
SQL

cat > sql/metabase/sales/05_sales_dow_analysis.sql <<'SQL'
-- Sales by Day of Week
SELECT
    EXTRACT(DOW FROM order_purchase_timestamp) AS day_of_week,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY EXTRACT(DOW FROM order_purchase_timestamp)
ORDER BY day_of_week;
SQL

cat > sql/metabase/sales/06_sales_hour_analysis.sql <<'SQL'
-- Sales by Hour of Day
SELECT
    EXTRACT(HOUR FROM order_purchase_timestamp) AS hour_of_day,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY EXTRACT(HOUR FROM order_purchase_timestamp)
ORDER BY hour_of_day;
SQL

# ---------------------------
# PRODUCTS
# ---------------------------
cat > sql/metabase/products/01_top_products_base.sql <<'SQL'
-- Top Products Base
SELECT
    product_id,
    total_items_sold,
    total_orders,
    total_revenue,
    avg_revenue_per_item
FROM analytics.vw_top_products
ORDER BY total_revenue DESC;
SQL

cat > sql/metabase/products/02_top_products_revenue.sql <<'SQL'
-- Top 10 Products by Revenue
SELECT
    product_id,
    total_revenue
FROM analytics.vw_top_products
ORDER BY total_revenue DESC
LIMIT 10;
SQL

cat > sql/metabase/products/03_top_products_volume.sql <<'SQL'
-- Top 10 Products by Units Sold
SELECT
    product_id,
    total_items_sold
FROM analytics.vw_top_products
ORDER BY total_items_sold DESC
LIMIT 10;
SQL

cat > sql/metabase/products/04_products_scatter.sql <<'SQL'
-- Revenue vs Units Sold
SELECT
    product_id,
    total_items_sold,
    total_revenue,
    total_orders
FROM analytics.vw_top_products
WHERE total_items_sold IS NOT NULL
  AND total_revenue IS NOT NULL;
SQL

cat > sql/metabase/products/05_top_products_table.sql <<'SQL'
-- Top Product Detail Table
SELECT
    product_id,
    total_items_sold,
    total_orders,
    total_revenue,
    avg_revenue_per_item
FROM analytics.vw_top_products
ORDER BY total_revenue DESC
LIMIT 25;
SQL

cat > sql/metabase/products/06_top_products_with_category.sql <<'SQL'
-- Top Products with Category
SELECT
    f.product_id,
    dp.product_category_name,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(f.gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched f
LEFT JOIN warehouse.dim_product dp
    ON f.product_key = dp.product_key
GROUP BY f.product_id, dp.product_category_name
ORDER BY total_revenue DESC;
SQL

cat > sql/metabase/products/07_sales_by_category.sql <<'SQL'
-- Sales by Product Category
SELECT
    dp.product_category_name AS category,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_product dp
    ON f.product_key = dp.product_key
WHERE dp.product_category_name IS NOT NULL
GROUP BY dp.product_category_name
ORDER BY total_revenue DESC;
SQL

cat > sql/metabase/products/08_product_dimensions.sql <<'SQL'
-- Average Product Dimensions by Category
SELECT
    product_category_name,
    ROUND(AVG(product_weight_g)::numeric, 2) AS avg_weight_g,
    ROUND(AVG(product_length_cm * product_height_cm * product_width_cm)::numeric, 2) AS avg_volume_cm3
FROM warehouse.dim_product
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY avg_weight_g DESC;
SQL

# ---------------------------
# SELLERS
# ---------------------------
cat > sql/metabase/sellers/01_seller_performance.sql <<'SQL'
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
SQL

cat > sql/metabase/sellers/02_top_sellers_revenue.sql <<'SQL'
-- Top 10 Sellers by Revenue
SELECT
    seller_id,
    total_revenue
FROM analytics.vw_seller_performance
ORDER BY total_revenue DESC
LIMIT 10;
SQL

cat > sql/metabase/sellers/03_seller_delay_rate.sql <<'SQL'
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
SQL

# ---------------------------
# PAYMENTS
# ---------------------------
cat > sql/metabase/payments/01_payment_summary.sql <<'SQL'
-- Payment Summary
SELECT
    payment_count,
    max_installments,
    total_rows,
    total_payment_value,
    avg_payment_value
FROM analytics.vw_payment_summary
ORDER BY payment_count, max_installments;
SQL

cat > sql/metabase/payments/02_payment_kpi_total.sql <<'SQL'
-- KPI: Total Payment Value
SELECT
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value
FROM analytics.vw_payment_summary;
SQL

cat > sql/metabase/payments/03_installment_distribution.sql <<'SQL'
-- Installment Distribution
SELECT
    max_installments,
    SUM(total_rows) AS total_records
FROM analytics.vw_payment_summary
GROUP BY max_installments
ORDER BY max_installments;
SQL

# ---------------------------
# CUSTOMERS
# ---------------------------
cat > sql/metabase/customers/01_customer_summary.sql <<'SQL'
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
SQL

cat > sql/metabase/customers/02_top_customers.sql <<'SQL'
-- Top 20 Customers by Spend
SELECT
    customer_id,
    total_spent,
    total_orders
FROM analytics.vw_customer_summary
ORDER BY total_spent DESC
LIMIT 20;
SQL

cat > sql/metabase/customers/03_customer_rfm_base.sql <<'SQL'
-- Customer RFM Base Data
SELECT
    customer_id,
    MAX(order_purchase_timestamp) AS last_purchase_date,
    COUNT(DISTINCT order_id) AS frequency,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS monetary_value
FROM warehouse.fact_sales_enriched
GROUP BY customer_id;
SQL

# ---------------------------
# DELIVERY
# ---------------------------
cat > sql/metabase/delivery/01_delivery_summary.sql <<'SQL'
-- Delivery Summary
SELECT
    order_status,
    total_items,
    avg_delivery_days,
    avg_estimated_delivery_days,
    delayed_items
FROM analytics.vw_delivery_summary
ORDER BY total_items DESC;
SQL

cat > sql/metabase/delivery/02_delayed_items_by_status.sql <<'SQL'
-- Delayed Items by Status
SELECT
    order_status,
    delayed_items
FROM analytics.vw_delivery_summary
ORDER BY delayed_items DESC;
SQL

cat > sql/metabase/delivery/03_delivery_time_trend.sql <<'SQL'
-- Delivery Time Monthly Trend
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(estimated_delivery_days)::numeric, 2) AS avg_estimated_delivery_days
FROM warehouse.fact_sales_enriched
WHERE delivery_days IS NOT NULL
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;
SQL

cat > sql/metabase/delivery/04_freight_value_analysis.sql <<'SQL'
-- Freight Value Analysis
SELECT
    DATE_TRUNC('month', order_purchase_timestamp) AS month,
    ROUND(AVG(freight_value)::numeric, 2) AS avg_freight_value,
    ROUND(SUM(freight_value)::numeric, 2) AS total_freight_value
FROM warehouse.fact_sales_enriched
GROUP BY DATE_TRUNC('month', order_purchase_timestamp)
ORDER BY month;
SQL

# ---------------------------
# GEOSPATIAL
# ---------------------------
cat > sql/metabase/geospatial/01_sales_by_customer_state.sql <<'SQL'
-- Sales by Customer State
SELECT
    dc.customer_state,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(f.delivery_days)::numeric, 2) AS avg_delivery_days
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_customer dc ON f.customer_key = dc.customer_key
GROUP BY dc.customer_state
ORDER BY total_revenue DESC;
SQL

cat > sql/metabase/geospatial/02_top_customer_cities.sql <<'SQL'
-- Top 20 Customer Cities by Revenue
SELECT
    dc.customer_city,
    dc.customer_state,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_customer dc ON f.customer_key = dc.customer_key
GROUP BY dc.customer_city, dc.customer_state
ORDER BY total_revenue DESC
LIMIT 20;
SQL

cat > sql/metabase/geospatial/03_sales_by_seller_state.sql <<'SQL'
-- Sales by Seller State
SELECT
    ds.seller_state,
    COUNT(DISTINCT ds.seller_id) AS unique_sellers,
    COUNT(DISTINCT f.order_id) AS total_orders,
    ROUND(SUM(f.gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched f
JOIN warehouse.dim_seller ds ON f.seller_key = ds.seller_key
GROUP BY ds.seller_state
ORDER BY total_revenue DESC;
SQL

echo "Metabase SQL folders and files created successfully."
find sql/metabase -maxdepth 2 -type f | sort
