{{
  config(
    materialized='table',
    tags=['marts', 'dimension', 'synthetic']
  )
}}

-- Customer dimension with order activity aggregates (synthetic data).
with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

order_stats as (
    select
        customer_id,
        count(*) as order_count,
        sum(case when order_status = 'completed' then 1 else 0 end) as completed_order_count,
        sum(case when order_status = 'completed' then order_total else 0 end) as lifetime_order_total,
        min(ordered_at) as first_ordered_at,
        max(ordered_at) as last_ordered_at
    from orders
    group by customer_id
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.customer_segment,
    c.region,
    c.created_at,
    coalesce(o.order_count, 0) as order_count,
    coalesce(o.completed_order_count, 0) as completed_order_count,
    coalesce(o.lifetime_order_total, 0) as lifetime_order_total,
    o.first_ordered_at,
    o.last_ordered_at,
    c.is_synthetic
from customers c
left join order_stats o
    on c.customer_id = o.customer_id
