{% macro drop_ci_schemas(schema_prefix) %}
    {#- Drops every schema created by a CI run, e.g. CI_PR_12, CI_PR_12_BRONZE ... -#}
    {%- if target.name != 'ci' -%}
        {{ exceptions.raise_compiler_error("drop_ci_schemas only runs against the ci target") }}
    {%- endif -%}

    {%- set prefix = schema_prefix | upper -%}
    {%- set find_schemas -%}
        select schema_name
        from {{ target.database }}.information_schema.schemata
        where schema_name = '{{ prefix }}' or startswith(schema_name, '{{ prefix }}_')
    {%- endset -%}

    {%- set results = run_query(find_schemas) -%}
    {%- for row in results.rows -%}
        {%- do log("Dropping schema " ~ target.database ~ "." ~ row[0], info=True) -%}
        {%- do run_query("drop schema if exists " ~ target.database ~ "." ~ row[0] ~ " cascade") -%}
    {%- endfor -%}
{% endmacro %}
