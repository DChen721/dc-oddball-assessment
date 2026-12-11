{{ config(materialized='table') }}

with interactions as (
    select * from {{ ref('stg_interactions') }}
)

, interactions_jan as (
    select *
    from interactions
    where update_month = '2025-01-01'
)

, interactions_feb as (
    select *
    from interactions
    where update_month <= '2025-02-01'
    qualify row_number() over (partition by interaction_id order by update_month desc) = 1
        and action != 'delete'
)

, interactions_mar as (
    select *
    from interactions
    where update_month <= '2025-03-01'
    qualify row_number() over (partition by interaction_id order by update_month desc) = 1
        and action != 'delete'
)

, snapshots as (
    select
        * except(action, update_month)
        , update_month as snapshot_month
    from interactions_jan

    union all

    select
        * except(action, update_month)
        , '2025-02-01' as snapshot_month
    from interactions_feb

    union all

    select
        * except(action, update_month)
        , '2025-03-01' as snapshot_month
    from interactions_mar
)

select
    * except(interaction_extract_key)
    , {{ monthly_surrogate_key('interaction_id', 'snapshot_month') }} as interaction_snapshot_key
from snapshots
