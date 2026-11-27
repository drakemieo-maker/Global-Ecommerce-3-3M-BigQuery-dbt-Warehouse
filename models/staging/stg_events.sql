WITH source AS (
    SELECT * FROM {{ source('thelook_ecommerce', 'events') }}
)
SELECT
    id AS event_id,
    session_id,
    user_id,
    LOWER(TRIM(event_type)) AS event_type,
    TRIM(traffic_source) AS traffic_source,
    created_at AS event_timestamp
FROM source
WHERE session_id IS NOT NULL
  AND traffic_source IS NOT NULL
