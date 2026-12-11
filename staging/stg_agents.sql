{{
    config(
        materialized='view'
    )
}}

with changes as (
    select
        *
        , 'init' as action
        , '2025-01-01' as update_month
    from {{ ref('agents') }}

    union all by name

    select
        * replace(lower(trim(action)) as action)
        , '2025-02-01' as update_month
    from {{ ref('agents_delta_202502') }}

    union all by name

    select
        * replace(lower(trim(action)) as action)
        , '2025-03-01' as update_month
    from {{ ref('agents_delta_202503') }}
)

select
    *
    , {{ monthly_surrogate_key('agent_id', 'update_month') }} as agent_extract_key
from changes
