{{
  config(
    materialized='view',
    tags=['staging', 'synthetic']
  )
}}

with source as (
    select * from {{ ref('raw_order_items') }}
),

renamed as (
    select
        cast(order_item_id as {{ dbt.type_string() }}) as order_item_id,
        cast(order_id as {{ dbt.type_string() }}) as order_id,
        cast(product_id as {{ dbt.type_string() }}) as product_id,
        cast(quantity as {{ dbt.type_int() }}) as quantity,
        cast(unit_price as {{ dbt.type_numeric() }}) as unit_price,
        cast(line_total as {{ dbt.type_numeric() }}) as line_total,
        cast(is_synthetic as boolean) as is_synthetic
    from source
)

select * from renamed
