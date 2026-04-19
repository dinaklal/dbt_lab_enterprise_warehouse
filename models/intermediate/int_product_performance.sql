{{ config(
    materialized='view'
) }}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

returns AS (
    SELECT * FROM {{ ref('stg_returns') }}
),

product_orders AS (
    SELECT
        o.product_id,
        COUNT(*) AS total_orders,
        COUNT(CASE WHEN o.status = 'completed' THEN 1 END) AS completed_orders,
        SUM(CASE WHEN o.status = 'completed' THEN o.amount ELSE 0 END) AS total_revenue,
        AVG(CASE WHEN o.status = 'completed' THEN o.amount END) AS avg_order_value,
        COUNT(DISTINCT o.customer_id) AS unique_customers
    FROM orders o
    GROUP BY o.product_id
),

product_returns AS (
    SELECT
        o.product_id,
        COUNT(*) AS total_returns
    FROM returns r
    INNER JOIN orders o ON r.order_id = o.order_id
    GROUP BY o.product_id
),

final AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.price,
        p.is_active,
        COALESCE(po.total_orders, 0) AS total_orders,
        COALESCE(po.completed_orders, 0) AS completed_orders,
        COALESCE(po.total_revenue, 0) AS total_revenue,
        COALESCE(po.avg_order_value, 0) AS avg_order_value,
        COALESCE(po.unique_customers, 0) AS unique_customers,
        COALESCE(pr.total_returns, 0) AS total_returns,
        CASE 
            WHEN po.completed_orders > 0 
            THEN ROUND(COALESCE(pr.total_returns, 0) / po.completed_orders * 100, 2)
            ELSE 0 
        END AS return_rate_pct
    FROM products p
    LEFT JOIN product_orders po ON p.product_id = po.product_id
    LEFT JOIN product_returns pr ON p.product_id = pr.product_id
)

SELECT * FROM final
