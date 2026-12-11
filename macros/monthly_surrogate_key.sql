{% macro monthly_surrogate_key(object_id, month_column) -%}
    case
        when {{ object_id }} is not null and {{ month_column }} is not null
        then to_hex(sha256(to_json_string(struct({{ object_id }} as object_id, {{ month_column }} as month_value))))
    end
{%- endmacro %}