{{ config(
    materialized='incremental',
    unique_key='order_id',
    partition_by={
        "field": "order_date",
        "data_type": "date",
        "granularity": "day"
    },
    cluster_by=['status', 'customer_id']
) }}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

customers AS (
    SELECT 
        customer_id,
        country,
        signup_date
    FROM {{ ref('stg_customers') }}
),

products AS (
    SELECT
        product_id,
        product_name,
        category,
        price AS product_price
    FROM {{ ref('stg_products') }}
),

returns AS (
    SELECT
        return_id,
        order_id,
        return_date,
        return_reason
    FROM {{ ref('stg_returns') }}
),

final AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.country AS customer_country,
        o.product_id,
        p.product_name,
        p.category AS product_category,
        o.order_date,
        o.status,
        o.amount,
        p.product_price,
        r.return_date,
        r.return_reason,
        CASE WHEN r.return_id IS NOT NULL THEN TRUE ELSE FALSE END AS is_returned,
        DATE_DIFF(c.signup_date, o.order_date, DAY) AS days_since_signup_at_order,
        o.loaded_at
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    INNER JOIN products p ON o.product_id = p.product_id
    LEFT JOIN returns r ON o.order_id = r.order_id
    
    {% if is_incremental() %}
        -- Only process new or updated orders
        WHERE o.loaded_at > (SELECT MAX(loaded_at) FROM {{ this }})
    {% endif %}
)

SELECT * FROM final
