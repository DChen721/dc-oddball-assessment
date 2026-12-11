{{
    config(
        materialized='table'
    )
}}

select * except(contact_center_snapshot_key) from {{ ref('int_contact_centers') }}
qualify snapshot_month = max(snapshot_month) over ()
