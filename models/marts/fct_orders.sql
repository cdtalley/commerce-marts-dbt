{{
  config(
    materialized='table',
    tags=['marts', 'fact', 'synthetic']
  )
}}

-- Order fact: header grain with line-item rollups (synthetic data).
with orders as (
    select * from {{ ref('stg_orders') }}
),

items as (
    select
        order_id,
        count(*) as line_item_count,
        sum(quantity) as total_units,
        sum(line_total) as items_subtotal
    from {{ ref('stg_order_items') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.ordered_at,
    cast(o.ordered_at as date) as order_date,
    o.order_status,
    o.order_total,
    o.currency_code,
    coalesce(i.line_item_count, 0) as line_item_count,
    coalesce(i.total_units, 0) as total_units,
    coalesce(i.items_subtotal, 0) as items_subtotal,
    case
        when o.order_status = 'cancelled' then 0
        else coalesce(i.items_subtotal, 0)
    end as recognized_revenue,
    o.is_synthetic
from orders o
left join items i
    on o.order_id = i.order_id
