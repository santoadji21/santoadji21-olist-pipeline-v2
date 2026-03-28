-- Average Product Dimensions by Category
SELECT
    product_category_name,
    ROUND(AVG(product_weight_g)::numeric, 2) AS avg_weight_g,
    ROUND(AVG(product_length_cm * product_height_cm * product_width_cm)::numeric, 2) AS avg_volume_cm3
FROM warehouse.dim_product
WHERE product_category_name IS NOT NULL
GROUP BY product_category_name
ORDER BY avg_weight_g DESC;
