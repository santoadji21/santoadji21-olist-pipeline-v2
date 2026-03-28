#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

mkdir -p sql/views

cat > sql/views/01_sales_daily.sql <<'SQL'
-- 01_sales_daily.sql
CREATE OR REPLACE VIEW analytics.vw_sales_daily AS
SELECT
    DATE(order_purchase_timestamp) AS order_date,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_order_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales,
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_order_item_value,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY DATE(order_purchase_timestamp);
SQL

cat > sql/views/02_top_products.sql <<'SQL'
-- 02_top_products.sql
CREATE OR REPLACE VIEW analytics.vw_top_products AS
SELECT
    product_id,
    COUNT(*) AS total_items_sold,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;
SQL

cat > sql/views/03_seller_performance.sql <<'SQL'
-- 03_seller_performance.sql
CREATE OR REPLACE VIEW analytics.vw_seller_performance AS
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items_sold,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_value,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY total_revenue DESC;
SQL

cat > sql/views/04_payment_summary.sql <<'SQL'
-- 04_payment_summary.sql
CREATE OR REPLACE VIEW analytics.vw_payment_summary AS
SELECT
    payment_count,
    max_installments,
    COUNT(*) AS total_rows,
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(AVG(avg_payment_value)::numeric, 2) AS avg_payment_value
FROM warehouse.fact_sales_enriched
GROUP BY payment_count, max_installments
ORDER BY payment_count, max_installments;
SQL

cat > sql/views/05_customer_summary.sql <<'SQL'
-- 05_customer_summary.sql
CREATE OR REPLACE VIEW analytics.vw_customer_summary AS
SELECT
    customer_id,
    customer_key,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_spent,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_spent
FROM warehouse.fact_sales_enriched
GROUP BY customer_id, customer_key
ORDER BY total_spent DESC;
SQL

cat > sql/views/06_delivery_summary.sql <<'SQL'
-- 06_delivery_summary.sql
CREATE OR REPLACE VIEW analytics.vw_delivery_summary AS
SELECT
    order_status,
    COUNT(*) AS total_items,
    ROUND(AVG(delivery_days)::numeric, 2) AS avg_delivery_days,
    ROUND(AVG(estimated_delivery_days)::numeric, 2) AS avg_estimated_delivery_days,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY order_status
ORDER BY total_items DESC;
SQL

echo "Analytics view SQL files created successfully in sql/views"
ls -1 sql/views
