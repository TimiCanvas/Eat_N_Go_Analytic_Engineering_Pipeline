{% macro generate_schema_name(custom_schema_name, node) %}
  
  {# If a custom schema is provided in dbt_project.yml, use it EXACTLY. Stop concatenating! #}
  {% if custom_schema_name %}
    {{ custom_schema_name }}
  {# Otherwise, default to the target schema from profiles.yml #}
  {% else %}
    {{ target.schema }}
  {% endif %}

{% endmacro %}