WITH source AS (
    SELECT * FROM {{ source('thelook_ecommerce', 'users') }}
)
SELECT
    id AS user_id,
    TRIM(country) AS country,
    TRIM(traffic_source) AS traffic_source,
    DATE(created_at) AS signup_date
FROM source
WHERE id IS NOT NULL
