-- Custom data test: every order header total must equal the sum of its lines.
-- Returns failing rows (dbt singular test convention). Synthetic dataset only.

with item_sums as (
    select
        order_id,
        sum(line_total) as items_subtotal
    from {{ ref('stg_order_items') }}
    group by order_id
),

compared as (
    select
        o.order_id,
        o.order_total as header_total,
        coalesce(i.items_subtotal, 0) as items_subtotal,
        (o.order_total - coalesce(i.items_subtotal, 0)) as delta
    from {{ ref('stg_orders') }} o
    left join item_sums i
        on o.order_id = i.order_id
)

select *
from compared
where abs(delta) > 0.001
