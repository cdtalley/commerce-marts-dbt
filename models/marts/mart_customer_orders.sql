{{
  config(
    materialized='table',
    tags=['marts', 'reporting', 'synthetic']
  )
}}

-- Customer × order reporting mart for analytics engineering demos (synthetic).
with customers as (
    select * from {{ ref('dim_customers') }}
),

orders as (
    select * from {{ ref('fct_orders') }}
)

select
    o.order_id,
    o.order_date,
    o.ordered_at,
    o.order_status,
    o.order_total,
    o.recognized_revenue,
    o.line_item_count,
    o.total_units,
    o.currency_code,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.customer_segment,
    c.region,
    c.lifetime_order_total,
    c.completed_order_count,
    o.is_synthetic
from orders o
inner join customers c
    on o.customer_id = c.customer_id
