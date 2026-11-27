WITH funnel_sessions AS (
    SELECT
        traffic_source,
        COUNT(DISTINCT session_id) AS total_sessions,
        COUNT(DISTINCT CASE WHEN event_type = 'product' THEN session_id END) AS product_view_sessions,
        COUNT(DISTINCT CASE WHEN event_type = 'cart' THEN session_id END) AS add_to_cart_sessions,
        COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN session_id END) AS purchase_sessions
    FROM {{ ref('stg_events') }}
    GROUP BY traffic_source
)
SELECT
    traffic_source,
    total_sessions,
    product_view_sessions,
    add_to_cart_sessions,
    purchase_sessions,
    ROUND(add_to_cart_sessions * 100.0 / NULLIF(product_view_sessions, 0), 2) AS view_to_cart_pct,
    ROUND(purchase_sessions * 100.0 / NULLIF(add_to_cart_sessions, 0), 2) AS cart_to_purchase_pct,
    ROUND(purchase_sessions * 100.0 / NULLIF(total_sessions, 0), 2) AS overall_conversion_rate_pct
FROM funnel_sessions
ORDER BY total_sessions DESC
