{{
  config(
    materialized='view',
    tags=['staging', 'synthetic']
  )
}}

-- Staging: synthetic customers. Snowflake-compatible SQL; runs on DuckDB too.
with source as (
    select * from {{ ref('raw_customers') }}
),

renamed as (
    select
        cast(customer_id as {{ dbt.type_string() }}) as customer_id,
        cast(first_name as {{ dbt.type_string() }}) as first_name,
        cast(last_name as {{ dbt.type_string() }}) as last_name,
        cast(email as {{ dbt.type_string() }}) as email,
        lower(cast(segment as {{ dbt.type_string() }})) as customer_segment,
        lower(cast(region as {{ dbt.type_string() }})) as region,
        cast(created_at as {{ dbt.type_timestamp() }}) as created_at,
        cast(is_synthetic as boolean) as is_synthetic
    from source
)

select * from renamed
