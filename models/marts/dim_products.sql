{{ config(
    materialized='table',
    cluster_by=['category', 'is_active']
) }}

SELECT
    product_id,
    product_name,
    category,
    price,
    is_active,
    total_orders,
    completed_orders,
    total_revenue,
    avg_order_value,
    unique_customers,
    total_returns,
    return_rate_pct,
    CASE
        WHEN total_revenue >= 10000 THEN 'High Performer'
        WHEN total_revenue >= 5000 THEN 'Medium Performer'
        WHEN total_revenue > 0 THEN 'Low Performer'
        ELSE 'No Sales'
    END AS performance_tier,
    CURRENT_TIMESTAMP() AS updated_at
FROM {{ ref('int_product_performance') }}
