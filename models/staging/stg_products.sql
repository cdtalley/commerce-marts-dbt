{{
  config(
    materialized='view',
    tags=['staging', 'synthetic']
  )
}}

with source as (
    select * from {{ ref('raw_products') }}
),

renamed as (
    select
        cast(product_id as {{ dbt.type_string() }}) as product_id,
        cast(product_name as {{ dbt.type_string() }}) as product_name,
        lower(cast(category as {{ dbt.type_string() }})) as product_category,
        cast(unit_price as {{ dbt.type_numeric() }}) as list_unit_price,
        cast(is_active as boolean) as is_active,
        cast(is_synthetic as boolean) as is_synthetic
    from source
)

select * from renamed
