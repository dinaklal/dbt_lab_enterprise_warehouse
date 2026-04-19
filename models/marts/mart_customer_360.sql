{{ config(
    materialized='table',
    cluster_by=['country', 'customer_segment']
) }}

WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

metrics AS (
    SELECT * FROM {{ ref('int_customer_order_metrics') }}
),

final AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.email,
        c.country,
        c.signup_date,
        COALESCE(m.total_orders, 0) AS total_orders,
        COALESCE(m.completed_orders, 0) AS completed_orders,
        COALESCE(m.cancelled_orders, 0) AS cancelled_orders,
        COALESCE(m.pending_orders, 0) AS pending_orders,
        COALESCE(m.total_revenue, 0) AS lifetime_value,
        COALESCE(m.avg_order_value, 0) AS avg_order_value,
        m.first_order_date,
        m.last_order_date,
        COALESCE(m.customer_lifetime_days, 0) AS customer_lifetime_days,
        m.days_since_last_order,
        {{ customer_segment('m.days_since_last_order') }} AS customer_segment,
        DATE_DIFF(CURRENT_DATE(), c.signup_date, DAY) AS days_since_signup,
        CURRENT_TIMESTAMP() AS updated_at
    FROM customers c
    LEFT JOIN metrics m ON c.customer_id = m.customer_id
)

SELECT * FROM final
