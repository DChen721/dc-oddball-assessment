{{ config(materialized='view') }}

with changes as (
    select
        *
        , 'init' as action
        , '2025-01-01' as update_month
    from {{ ref('service_categories') }}

    union all by name

    select
        * replace(lower(trim(action)) as action)
        , '2025-02-01' as update_month
    from {{ ref('service_categories_delta_202502') }}

    union all by name

    select
        * replace(lower(trim(action)) as action)
        , '2025-03-01' as update_month
    from {{ ref('service_categories_delta_202503') }}
)

select
    *
    , {{ monthly_surrogate_key('category_id', 'update_month') }} as category_extract_key
from changes
