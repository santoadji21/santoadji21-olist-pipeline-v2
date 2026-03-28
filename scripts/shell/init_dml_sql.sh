#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
cd "${REPO_ROOT}"

mkdir -p sql/dml

cat > sql/dml/01_kpi_summary.sql <<'SQL'
-- 01_kpi_summary.sql

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS total_order_items
FROM warehouse.fact_sales_enriched;

SELECT ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales
FROM warehouse.fact_sales_enriched;

SELECT ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value
FROM warehouse.fact_sales_enriched;

SELECT ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_order_item_value
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS delayed_order_items
FROM warehouse.fact_sales_enriched
WHERE is_delayed = 1;
SQL

cat > sql/dml/02_sales_by_product.sql <<'SQL'
-- 02_sales_by_product.sql

SELECT
    product_id,
    COUNT(*) AS items_sold,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;

SELECT
    product_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY total_revenue DESC;

SELECT
    product_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_revenue_per_item
FROM warehouse.fact_sales_enriched
GROUP BY product_id
ORDER BY avg_revenue_per_item DESC;
SQL

cat > sql/dml/03_sales_by_seller.sql <<'SQL'
-- 03_sales_by_seller.sql

SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_revenue
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY total_revenue DESC;

SELECT
    seller_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_item_value
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY avg_item_value DESC;

SELECT
    seller_id,
    SUM(CASE WHEN is_delayed = 1 THEN 1 ELSE 0 END) AS delayed_items
FROM warehouse.fact_sales_enriched
GROUP BY seller_id
ORDER BY delayed_items DESC;
SQL

cat > sql/dml/04_customer_metrics.sql <<'SQL'
-- 04_customer_metrics.sql

SELECT
    customer_id,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_spent
FROM warehouse.fact_sales_enriched
GROUP BY customer_id
ORDER BY total_spent DESC;

SELECT
    customer_key,
    COUNT(DISTINCT order_id) AS total_orders
FROM warehouse.fact_sales_enriched
GROUP BY customer_key
ORDER BY total_orders DESC;

SELECT
    customer_id,
    ROUND(AVG(gross_sales_value)::numeric, 2) AS avg_spent_per_item
FROM warehouse.fact_sales_enriched
GROUP BY customer_id
ORDER BY avg_spent_per_item DESC;
SQL

cat > sql/dml/05_payment_metrics.sql <<'SQL'
-- 05_payment_metrics.sql

SELECT
    payment_count,
    COUNT(*) AS total_rows
FROM warehouse.fact_sales_enriched
GROUP BY payment_count
ORDER BY payment_count;

SELECT
    max_installments,
    COUNT(*) AS total_rows
FROM warehouse.fact_sales_enriched
GROUP BY max_installments
ORDER BY max_installments;

SELECT
    ROUND(SUM(total_payment_value)::numeric, 2) AS total_payment_value,
    ROUND(SUM(gross_sales_value)::numeric, 2) AS total_gross_sales
FROM warehouse.fact_sales_enriched;

SELECT
    ROUND(AVG(avg_payment_value)::numeric, 2) AS avg_payment_value
FROM warehouse.fact_sales_enriched;
SQL

cat > sql/dml/06_data_quality_checks.sql <<'SQL'
-- 06_data_quality_checks.sql

SELECT COUNT(*) AS null_customer_key_count
FROM warehouse.fact_sales_enriched
WHERE customer_key IS NULL;

SELECT COUNT(*) AS null_product_key_count
FROM warehouse.fact_sales_enriched
WHERE product_key IS NULL;

SELECT COUNT(*) AS null_seller_key_count
FROM warehouse.fact_sales_enriched
WHERE seller_key IS NULL;

SELECT
    COUNT(*) - COUNT(DISTINCT (order_id, order_item_id)) AS duplicate_order_item_rows
FROM warehouse.fact_sales_enriched;

SELECT COUNT(*) AS null_order_id_count
FROM warehouse.fact_sales_enriched
WHERE order_id IS NULL;

SELECT COUNT(*) AS negative_gross_sales_rows
FROM warehouse.fact_sales_enriched
WHERE gross_sales_value < 0;

SELECT COUNT(*) AS negative_payment_rows
FROM warehouse.fact_sales_enriched
WHERE total_payment_value < 0;
SQL

echo "DML SQL files created successfully in sql/dml"
ls -1 sql/dml
