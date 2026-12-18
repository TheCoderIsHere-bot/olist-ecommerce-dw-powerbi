-- 1. Top 3 selling product categories per state (DENSE_RANK)
WITH state_cat_sales AS (
    SELECT
        c.state,
        p.category_english,
        ROUND(SUM(f.total_amount), 2) AS total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY c.state
            ORDER BY SUM(f.total_amount) DESC
        ) AS rnk
    FROM gold.fact_sales f
    JOIN gold.dim_customer c ON f.customer_id = c.customer_id
    JOIN gold.dim_product p ON f.product_id = p.product_id
    WHERE f.order_status = 'delivered'
    GROUP BY c.state, p.category_english
)
SELECT state, category_english, total_revenue, rnk
FROM state_cat_sales
WHERE rnk <= 3
ORDER BY state, rnk;

-- 2. Month-over-Month (MoM) Revenue Growth (LAG)
WITH monthly_rev AS (
    SELECT
        d.year_month,
        ROUND(SUM(f.total_amount), 2) AS revenue
    FROM gold.fact_sales f
    JOIN gold.dim_date d ON f.order_date = d.date_key
    WHERE f.order_status = 'delivered'
    GROUP BY d.year_month
)
SELECT
    year_month,
    revenue,
    LAG(revenue) OVER (ORDER BY year_month) AS prev_month_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY year_month))
        / NULLIF(LAG(revenue) OVER (ORDER BY year_month), 0) * 100,
        2
    ) AS mom_growth_pct
FROM monthly_rev
ORDER BY year_month;

-- 3. Latest order per customer (ROW_NUMBER)
WITH ranked_orders AS (
    SELECT
        c.customer_unique_id,
        f.order_id,
        f.order_date,
        f.total_amount,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY f.order_date DESC, f.order_id DESC
        ) AS rn
    FROM gold.fact_sales f
    JOIN gold.dim_customer c ON f.customer_id = c.customer_id
)
SELECT customer_unique_id, order_id, order_date, total_amount
FROM ranked_orders
WHERE rn = 1
LIMIT 20;