{% test revenue_positive(model, column_name) %}

SELECT
    {{ column_name }},
    COUNT(*) AS invalid_count
FROM {{ model }}
WHERE {{ column_name }} < 0
GROUP BY {{ column_name }}
HAVING COUNT(*) > 0

{% endtest %}
