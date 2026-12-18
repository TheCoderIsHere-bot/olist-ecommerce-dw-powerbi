-- Dimension: Date
DROP TABLE IF EXISTS gold.dim_date;
CREATE TABLE gold.dim_date AS
SELECT
    d::DATE AS date_key,
    EXTRACT(YEAR FROM d)::INT AS year,
    EXTRACT(QUARTER FROM d)::INT AS quarter,
    EXTRACT(MONTH FROM d)::INT AS month_num,
    TO_CHAR(d, 'Mon') AS month_name,
    TO_CHAR(d, 'YYYY-MM') AS year_month,
    TO_CHAR(d, 'Dy') AS day_of_week
FROM generate_series('2016-01-01'::DATE, '2018-12-31'::DATE, '1 day'::INTERVAL) AS d;

ALTER TABLE gold.dim_date ADD PRIMARY KEY (date_key);

-- Dimension: Customer
DROP TABLE IF EXISTS gold.dim_customer;
CREATE TABLE gold.dim_customer AS
SELECT
    customer_id,
    customer_unique_id,
    zip_code,
    city,
    state
FROM silver.customers;

ALTER TABLE gold.dim_customer ADD PRIMARY KEY (customer_id);

-- Dimension: Product
DROP TABLE IF EXISTS gold.dim_product;
CREATE TABLE gold.dim_product AS
SELECT
    product_id,
    category_english,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM silver.products;

ALTER TABLE gold.dim_product ADD PRIMARY KEY (product_id);

-- Fact: Sales (Grain = 1 row per order line item)
DROP TABLE IF EXISTS gold.fact_sales;
CREATE TABLE gold.fact_sales AS
SELECT
    oi.order_id,
    oi.order_item_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    o.order_purchase_ts::DATE AS order_date,
    o.order_status,
    oi.price,
    oi.freight_value,
    oi.total_amount
FROM silver.order_items oi
INNER JOIN silver.orders o
    ON oi.order_id = o.order_id;

ALTER TABLE gold.fact_sales ADD PRIMARY KEY (order_id, order_item_id);