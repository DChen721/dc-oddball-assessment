{{ config(materialized='table') }}

with contact_centers as (
    select * from {{ ref('stg_contact_centers') }}
)

, contact_centers_jan as (
    select *
    from contact_centers
    where update_month = '2025-01-01'
)

, contact_centers_feb as (
    select *
    from contact_centers
    -- No February delta was supplied, so carry forward the January baseline.
    where update_month <= '2025-02-01'
    qualify row_number() over (partition by contact_center_id order by update_month desc) = 1
        and action != 'delete'
)

, contact_centers_mar as (
    select *
    from contact_centers
    where update_month <= '2025-03-01'
    qualify row_number() over (partition by contact_center_id order by update_month desc) = 1
        and action != 'delete'
)

, snapshots as (
    select
        * except(action, update_month)
        , update_month as snapshot_month
    from contact_centers_jan

    union all

    select
        * except(action, update_month)
        , '2025-02-01' as snapshot_month
    from contact_centers_feb

    union all

    select
        * except(action, update_month)
        , '2025-03-01' as snapshot_month
    from contact_centers_mar
)

select
    * except(contact_center_extract_key)
    , {{ monthly_surrogate_key('contact_center_id', 'snapshot_month') }} as contact_center_snapshot_key
from snapshots
