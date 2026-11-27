WITH source AS (
    SELECT * FROM {{ source('thelook_ecommerce', 'products') }}
)
SELECT
    id AS product_id,
    TRIM(category) AS product_category,
    TRIM(brand) AS brand,
    ROUND(CAST(cost AS NUMERIC), 2) AS cost_usd,
    ROUND(CAST(retail_price AS NUMERIC), 2) AS retail_price_usd
FROM source
WHERE id IS NOT NULL
