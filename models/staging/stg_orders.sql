{{
  config(
    materialized='view',
    tags=['staging', 'synthetic']
  )
}}

with source as (
    select * from {{ ref('raw_orders') }}
),

renamed as (
    select
        cast(order_id as {{ dbt.type_string() }}) as order_id,
        cast(customer_id as {{ dbt.type_string() }}) as customer_id,
        cast(ordered_at as {{ dbt.type_timestamp() }}) as ordered_at,
        lower(cast(status as {{ dbt.type_string() }})) as order_status,
        cast(order_total as {{ dbt.type_numeric() }}) as order_total,
        upper(cast(currency as {{ dbt.type_string() }})) as currency_code,
        cast(is_synthetic as boolean) as is_synthetic
    from source
)

select * from renamed
