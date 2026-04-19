WITH source AS (
    SELECT * FROM {{ source('ecommerce_raw', 'raw_orders') }}
),

cleaned AS (
    SELECT
        order_id,
        customer_id,
        product_id,
        order_date,
        LOWER(TRIM(status)) AS status,
        amount,
        CURRENT_TIMESTAMP() AS loaded_at
    FROM source
    WHERE order_id IS NOT NULL
      AND order_date IS NOT NULL
      AND amount >= 0
)

SELECT * FROM cleaned
