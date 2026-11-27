WITH item_economics AS (
    SELECT
        oi.order_id,
        oi.status,
        p.product_category,
        oi.revenue_usd,
        p.cost_usd,
        (oi.revenue_usd - p.cost_usd) AS gross_profit_usd
    FROM {{ ref('stg_order_items') }} oi
    INNER JOIN {{ ref('stg_products') }} p
        ON oi.product_id = p.product_id
)
SELECT
    product_category,
    COUNT(order_id) AS total_items_ordered,
    SUM(CASE WHEN status = 'Complete' THEN 1 ELSE 0 END) AS completed_orders,
    SUM(CASE WHEN status = 'Returned' THEN 1 ELSE 0 END) AS returned_orders,
    ROUND(SUM(CASE WHEN status = 'Returned' THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id), 2) AS return_rate_pct,
    ROUND(SUM(CASE WHEN status = 'Complete' THEN revenue_usd ELSE 0 END), 2) AS completed_revenue_usd,
    ROUND(SUM(CASE WHEN status = 'Complete' THEN gross_profit_usd ELSE 0 END), 2) AS completed_gross_profit_usd,
    ROUND(
        SUM(CASE WHEN status = 'Complete' THEN gross_profit_usd ELSE 0 END) * 100.0 /
        NULLIF(SUM(CASE WHEN status = 'Complete' THEN revenue_usd ELSE 0 END), 0),
    2) AS gross_margin_pct,
    RANK() OVER (ORDER BY SUM(CASE WHEN status = 'Complete' THEN gross_profit_usd ELSE 0 END) DESC) AS profit_rank
FROM item_economics
GROUP BY product_category
ORDER BY profit_rank ASC
