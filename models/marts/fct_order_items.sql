{{
  config(
    materialized='table',
    tags=['marts', 'fact', 'synthetic']
  )
}}

-- Line-item fact joined to product attributes (synthetic data).
with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select
        order_id,
        customer_id,
        ordered_at,
        order_status,
        currency_code
    from {{ ref('stg_orders') }}
),

products as (
    select
        product_id,
        product_name,
        product_category,
        list_unit_price
    from {{ ref('stg_products') }}
)

select
    i.order_item_id,
    i.order_id,
    o.customer_id,
    i.product_id,
    p.product_name,
    p.product_category,
    o.ordered_at,
    cast(o.ordered_at as date) as order_date,
    o.order_status,
    i.quantity,
    i.unit_price as charged_unit_price,
    p.list_unit_price,
    i.line_total,
    (i.unit_price - p.list_unit_price) as unit_price_delta,
    o.currency_code,
    i.is_synthetic
from items i
inner join orders o
    on i.order_id = o.order_id
left join products p
    on i.product_id = p.product_id
