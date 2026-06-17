{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw', 'src_smmt') }}
),
renamed as (
    select
        cast(smmt_id as varchar) as smmt_id,
        cast(make as varchar) as make,
        cast(model_variant as varchar) as model_variant,
        cast(exact_cc as int) as exact_cc,
        cast(bhp as int) as bhp,
        cast(fuel_type as varchar) as fuel_type,
        cast(body_type as varchar) as body_type,
        cast(gearbox_type as varchar) as transmission_type,
        cast(doors as int) as doors,
        cast(registration_date as date) as registration_date,
        cast(vin_prefix as varchar) as vin_prefix,
        current_date as loaded_at
    from source
)
select * from renamed
