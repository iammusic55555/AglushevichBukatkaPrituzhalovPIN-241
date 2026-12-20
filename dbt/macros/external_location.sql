{% macro external_location(relation, config) %}
  {% set tags = config.get('tags', []) %}
  {% if 'staging' in tags %}
    {% set bucket = 'staging' %}
  {% elif 'mart' in tags %}
    {% set bucket = 'mart' %}
  {% else %}
    {{ exceptions.raise_compiler_error(
        'External dbt model must have either the staging or mart tag.'
    ) }}
  {% endif %}

  {{ return('s3://' ~ bucket ~ '/airbnb_amsterdam_listings/source_ingested_on='
      ~ var('source_ingested_on') ~ '/' ~ relation.identifier ~ '.parquet') }}
{% endmacro %}
