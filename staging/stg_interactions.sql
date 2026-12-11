{{ config(materialized='view') }}

with changes as (
    select
        * replace(
            cast(nullif(trim(cast(satisfaction_rating as string)), '') as numeric) as satisfaction_rating
        )
        , 'init' as action
        , '2025-01-01' as update_month
    from {{ ref('interactions') }}

    union all by name

    select
        * replace(
            cast(nullif(trim(cast(satisfaction_rating as string)), '') as numeric) as satisfaction_rating
            , lower(trim(action)) as action
        )
        , '2025-02-01' as update_month
    from {{ ref('interactions_delta_202502') }}

    union all by name

    select
        * replace(
            cast(nullif(trim(cast(satisfaction_rating as string)), '') as numeric) as satisfaction_rating
            , lower(trim(action)) as action
        )
        , '2025-03-01' as update_month
    from {{ ref('interactions_delta_202503') }}
)

select
    *
    , {{ monthly_surrogate_key('interaction_id', 'update_month') }} as interaction_extract_key
from changes