{{ config(materialized='table', table_type='iceberg') }}

with dvla as (
    select * from {{ ref('stg_dvla') }}
),
smmt as (
    select * from {{ ref('stg_smmt') }}
),
combined as (
    select
        d.vrm,
        d.vin,
        d.make as dvla_make,
        d.model as dvla_model,
        coalesce(s.make, d.make) as make_final,
        coalesce(s.model_variant, d.model) as model_final,
        coalesce(s.exact_cc, d.engine_cc) as cc_final,
        coalesce(s.bhp, 0) as bhp_final,
        coalesce(s.fuel_type, d.fuel_type) as fuel_final,
        coalesce(s.body_type, d.body_type) as body_final,
        coalesce(s.transmission_type, 'UNKNOWN') as transmission_final,
        coalesce(s.doors, d.doors) as doors_final,
        d.manufacture_year,
        d.registration_date,
        d.loaded_at
    from dvla d
    left join smmt s
        on upper(d.make) = upper(s.make)
        and upper(d.model) = upper(substr(s.model_variant, 1, length(d.model)))
)
select * from combined
