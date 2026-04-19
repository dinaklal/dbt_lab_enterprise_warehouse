WITH source AS (
    SELECT * FROM {{ source('ecommerce_raw', 'raw_products') }}
),

cleaned AS (
    SELECT
        product_id,
        TRIM(product_name) AS product_name,
        TRIM(category) AS category,
        price,
        is_active,
        CURRENT_TIMESTAMP() AS loaded_at
    FROM source
    WHERE product_id IS NOT NULL
      AND price > 0
)

SELECT * FROM cleaned 


