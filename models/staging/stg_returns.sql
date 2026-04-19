WITH source AS (
    SELECT * FROM {{ source('ecommerce_raw', 'raw_returns') }}
),

cleaned AS (
    SELECT
        return_id,
        order_id,
        return_date,
        LOWER(TRIM(return_reason)) AS return_reason,
        CURRENT_TIMESTAMP() AS loaded_at
    FROM source
    WHERE return_id IS NOT NULL
      AND order_id IS NOT NULL
      AND return_date IS NOT NULL
)

SELECT * FROM cleaned
