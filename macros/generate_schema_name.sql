{% macro generate_schema_name(custom_schema_name, node) -%}
    {#-
      Use the custom schema as-is so DuckDB and Snowflake share the same
      logical layout: raw / staging / marts. Falls back to target.schema.
    -#}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
