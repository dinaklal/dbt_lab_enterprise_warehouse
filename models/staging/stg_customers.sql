WITH source AS (
    SELECT * FROM {{ source('ecommerce_raw', 'raw_customers') }}
),

cleaned AS (
    SELECT
        customer_id,
        TRIM(customer_name) AS customer_name,
        LOWER(TRIM(email)) AS email,
        UPPER(TRIM(country)) AS country,
        signup_date,
        CURRENT_TIMESTAMP() AS loaded_at
    FROM source
    WHERE email IS NOT NULL
      AND signup_date IS NOT NULL
)

SELECT * FROM cleaned