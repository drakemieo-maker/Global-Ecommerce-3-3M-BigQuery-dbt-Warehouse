WITH source AS (
    SELECT * FROM {{ source('thelook_ecommerce', 'order_items') }}
)
SELECT
    id AS order_item_id,
    order_id,
    user_id,
    product_id,
    status,
    DATE(created_at) AS order_date,
    EXTRACT(YEAR FROM created_at) AS order_year,
    ROUND(CAST(sale_price AS NUMERIC), 2) AS revenue_usd
FROM source
WHERE sale_price IS NOT NULL AND sale_price >= 0
