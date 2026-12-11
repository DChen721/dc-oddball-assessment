{{
    config(
        materialized='table'
    )
}}

select * except(category_snapshot_key) from {{ ref('int_service_categories') }}
qualify snapshot_month = max(snapshot_month) over ()
