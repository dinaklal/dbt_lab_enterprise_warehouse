{{ config(
    materialized='view'
) }}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

customer_metrics AS (
    SELECT
        customer_id,
        COUNT(*) AS total_orders,
        COUNT(CASE WHEN status = 'completed' THEN 1 END) AS completed_orders,
        COUNT(CASE WHEN status = 'cancelled' THEN 1 END) AS cancelled_orders,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) AS pending_orders,
        SUM(CASE WHEN status = 'completed' THEN amount ELSE 0 END) AS total_revenue,
        AVG(CASE WHEN status = 'completed' THEN amount END) AS avg_order_value,
        MIN(order_date) AS first_order_date,
        MAX(order_date) AS last_order_date,
        DATE_DIFF(MAX(order_date), MIN(order_date), DAY) AS customer_lifetime_days,
        DATE_DIFF(CURRENT_DATE(), MAX(order_date), DAY) AS days_since_last_order
    FROM orders
    GROUP BY customer_id
)

SELECT * FROM customer_metrics
