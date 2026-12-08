{# Turns a date or timestamp into an integer key like 20180315, matching dim_date.date_key #}
{% macro date_key(column) -%}
    cast(year({{ column }}) * 10000 + month({{ column }}) * 100 + day({{ column }}) as int)
{%- endmacro %}
