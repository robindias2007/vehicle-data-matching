{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'src_thatcham') }}
),
renamed as (
    select
        cast(abi_code as varchar) as abi_code,
        cast(make as varchar) as make,
        cast(model_name as varchar) as model_name,
        cast(abi_description as varchar) as abi_description,
        cast(insurance_group as int) as insurance_group,
        cast(cc as int) as cc,
        cast(bhp as int) as bhp,
        cast(fuel_type as varchar) as fuel_type,
        cast(body_style as varchar) as body_style,
        cast(transmission as varchar) as transmission_type,
        cast(doors as int) as doors,
        cast(start_date as date) as start_date,
        cast(end_date as date) as end_date,
        cast(kerb_weight as int) as kerb_weight,
        cast(co2_emissions as int) as co2_emissions,
        current_date as loaded_at
    from source
)
select * from renamed
