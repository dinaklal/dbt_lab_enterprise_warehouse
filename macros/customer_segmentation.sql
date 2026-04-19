{% macro customer_segment(days_since_last_order) %}
    CASE
        WHEN {{ days_since_last_order }} IS NULL THEN 'Never Ordered'
        WHEN {{ days_since_last_order }} <= 30 THEN 'Active'
        WHEN {{ days_since_last_order }} <= 90 THEN 'At Risk'
        ELSE 'Churned'
    END
{% endmacro %}
