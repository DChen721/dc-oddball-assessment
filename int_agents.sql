{{
    config(
        materialized='table'
    )
}}

/* import ctes */

with agents as (

  select *
  from {{ ref('stg_agents') }}

)

/* transform ctes */

, agents_jan as (

  select *
  from agents
  where update_month = '2025-01-01'

)

, agents_feb as (

  select *
  from agents
  where update_month <= '2025-02-01'
  qualify row_number() over (partition by agent_id order by update_month desc) = 1 --pull latest record from most recent month
    and agents.action != 'delete' --remove deleted records

)

, agents_mar as (

  select *
  from agents
  where update_month <= '2025-03-01'
  qualify row_number() over (partition by agent_id order by update_month desc) = 1
    and agents.action != 'delete' --remove deleted records

)

/* final cte */

, final as (

    select
        * except(action, update_month)
        , update_month as snapshot_month
    from agents_jan
    union all
    select
        * except(action, update_month)
        , '2025-02-01' as snapshot_month
    from agents_feb
    union all
    select
        * except(action, update_month)
        , '2025-03-01' as snapshot_month
    from agents_mar

)

select
    * except(agent_extract_key)
    , {{ monthly_surrogate_key('agent_id', 'snapshot_month') }} as agent_snapshot_key
from final