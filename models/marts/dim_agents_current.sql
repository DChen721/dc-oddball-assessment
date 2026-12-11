{{
    config(
        materialized='table'
    )
}}

select * except(agent_snapshot_key) from {{ ref('int_agents') }}
qualify snapshot_month = max(snapshot_month) over ()
