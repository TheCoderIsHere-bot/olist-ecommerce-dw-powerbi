-- Clean Orders
DROP TABLE IF EXISTS silver.orders;
CREATE TABLE silver.orders AS
SELECT DISTINCT
    order_id,
    customer_id,
    order_status,
    NULLIF(order_purchase_timestamp, '')::TIMESTAMP AS order_purchase_ts,
    NULLIF(order_approved_at, '')::TIMESTAMP AS order_approved_ts,
    NULLIF(order_delivered_customer_date, '')::TIMESTAMP AS order_delivered_ts,
    NULLIF(order_estimated_delivery_date, '')::TIMESTAMP AS order_estimated_delivery_ts
FROM bronze.orders
WHERE order_id IS NOT NULL;

-- Clean Order Items
DROP TABLE IF EXISTS silver.order_items;
CREATE TABLE silver.order_items AS
SELECT DISTINCT
    order_id,
    order_item_id,
    product_id,
    seller_id,
    price,
    freight_value,
    (price + freight_value) AS total_amount
FROM bronze.order_items
WHERE price > 0;

-- Clean Products with English Category Names
DROP TABLE IF EXISTS silver.products;
CREATE TABLE silver.products AS
SELECT DISTINCT
    p.product_id,
    COALESCE(t.product_category_name_english, 'unknown') AS category_english,
    COALESCE(p.product_weight_g, 0) AS product_weight_g,
    COALESCE(p.product_length_cm, 0) AS product_length_cm,
    COALESCE(p.product_height_cm, 0) AS product_height_cm,
    COALESCE(p.product_width_cm, 0) AS product_width_cm
FROM bronze.products p
LEFT JOIN bronze.category_translation t
    ON p.product_category_name = t.product_category_name;

-- Clean Customers
DROP TABLE IF EXISTS silver.customers;
CREATE TABLE silver.customers AS
SELECT DISTINCT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix AS zip_code,
    INITCAP(customer_city) AS city,
    UPPER(customer_state) AS state
FROM bronze.customers
WHERE customer_id IS NOT NULL;