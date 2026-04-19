-- Returns should always occur after the order date
SELECT
    f.order_id,
    f.order_date,
    f.return_date
FROM {{ ref('fct_orders') }} f
WHERE f.is_returned = TRUE
  AND f.return_date < f.order_date
