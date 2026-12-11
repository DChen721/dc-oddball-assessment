{{ config(materialized='table') }}

with service_categories as (
    select * from {{ ref('stg_service_categories') }}
)

, service_categories_jan as (
    select *
    from service_categories
    where update_month = '2025-01-01'
)

, service_categories_feb as (
    select *
    from service_categories
    where update_month <= '2025-02-01'
    qualify row_number() over (partition by category_id order by update_month desc) = 1
        and action != 'delete'
)

, service_categories_mar as (
    select *
    from service_categories
    where update_month <= '2025-03-01'
    qualify row_number() over (partition by category_id order by update_month desc) = 1
        and action != 'delete'
)

, snapshots as (
    select
        * except(action, update_month)
        , update_month as snapshot_month
    from service_categories_jan

    union all

    select
        * except(action, update_month)
        , '2025-02-01' as snapshot_month
    from service_categories_feb

    union all

    select
        * except(action, update_month)
        , '2025-03-01' as snapshot_month
    from service_categories_mar
)

select
    * except(category_extract_key)
    , {{ monthly_surrogate_key('category_id', 'snapshot_month') }} as category_snapshot_key
from snapshots
