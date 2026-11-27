WITH country_sales AS (
    SELECT
        u.country,
        COUNT(DISTINCT oi.order_id) AS completed_orders,
        COUNT(DISTINCT oi.user_id) AS unique_buyers,
        ROUND(SUM(oi.revenue_usd), 2) AS total_revenue_usd,
        ROUND(SUM(oi.revenue_usd - p.cost_usd), 2) AS total_gross_profit_usd
    FROM {{ ref('stg_order_items') }} oi
    INNER JOIN {{ ref('stg_products') }} p ON oi.product_id = p.product_id
    INNER JOIN {{ ref('stg_users') }} u ON oi.user_id = u.user_id
    WHERE oi.status = 'Complete'
    GROUP BY u.country
)
SELECT
    country,
    completed_orders,
    unique_buyers,
    total_revenue_usd,
    total_gross_profit_usd,
    ROUND(total_revenue_usd / NULLIF(completed_orders, 0), 2) AS avg_order_value_usd,
    ROUND(total_gross_profit_usd * 100.0 / NULLIF(total_revenue_usd, 0), 2) AS gross_margin_pct,
    ROUND(total_revenue_usd * 100.0 / SUM(total_revenue_usd) OVER(), 2) AS global_revenue_share_pct
FROM country_sales
ORDER BY total_revenue_usd DESC
