{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'src_dvla') }}
),
renamed as (
    select
        cast(vrm as varchar) as vrm,
        cast(vin as varchar) as vin,
        cast(make as varchar) as make,
        cast(model as varchar) as model,
        cast(engine_cc as int) as engine_cc,
        cast(fuel_type as varchar) as fuel_type,
        cast(body_type as varchar) as body_type,
        cast(colour as varchar) as colour,
        cast(manufacture_year as int) as manufacture_year,
        cast(registration_date as date) as registration_date,
        cast(doors as int) as doors,
        current_date as loaded_at
    from source
)
select * from renamed
