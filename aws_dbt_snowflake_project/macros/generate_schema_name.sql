{% macro generate_schema_name(custom_schema_name, node) -%}

    {#-
        dev / prod : models land in their layer schema (bronze, silver, gold).
        ci         : every layer is prefixed with the CI schema
                     (e.g. CI_PR_12_SILVER) so pull-request builds never
                     touch the real tables and can be dropped afterwards.
    -#}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}

        {{ default_schema }}

    {%- elif target.name == 'ci' -%}

        {{ default_schema }}_{{ custom_schema_name | trim }}

    {%- else -%}

        {{ custom_schema_name | trim }}

    {%- endif -%}

{%- endmacro %}
