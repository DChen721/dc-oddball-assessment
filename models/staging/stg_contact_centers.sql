{{ config(materialized='view') }}

with changes as (
    select
        *
        , 'init' as action
        , '2025-01-01' as update_month
    from {{ ref('contact_centers') }}

    union all by name

    select
        * replace(lower(trim(action)) as action)
        , '2025-03-01' as update_month
    from {{ ref('contact_centers_delta_202503') }}
)

select
    *
    , {{ monthly_surrogate_key('contact_center_id', 'update_month') }} as contact_center_extract_key
from changes
