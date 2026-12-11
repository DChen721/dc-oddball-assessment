{{
    config(
        materialized='table'
    )
}}

select * except(interaction_snapshot_key) from {{ ref('int_interactions') }}
qualify snapshot_month = max(snapshot_month) over ()
