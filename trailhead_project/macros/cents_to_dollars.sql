{% macro cents_to_dollars(column_name) %}

({{column_name}}::integer / 100)::number(10, 2)

{% endmacro %}