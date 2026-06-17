{{ config(materialized='table', table_type='iceberg') }}

with combined as (
    select * from {{ ref('int_dvla_smmt_combined') }}
),
thatcham as (
    select * from {{ ref('stg_thatcham') }}
),
cross_join as (
    select
        c.vrm,
        c.vin,
        c.make_final,
        c.model_final,
        c.cc_final,
        c.bhp_final,
        c.fuel_final,
        c.body_final,
        c.transmission_final,
        c.doors_final,
        c.manufacture_year,
        t.abi_code,
        t.make as thatcham_make,
        t.model_name as thatcham_model,
        t.abi_description,
        t.insurance_group,
        t.cc as thatcham_cc,
        t.bhp as thatcham_bhp,
        t.fuel_type as thatcham_fuel,
        t.body_style as thatcham_body,
        t.transmission_type as thatcham_transmission,
        t.doors as thatcham_doors,
        t.start_date,
        t.end_date
    from combined c
    cross join thatcham t
    where upper(c.make_final) = upper(t.make)
),
scoring as (
    select
        *,
        case
            when manufacture_year between extract(year from start_date) and extract(year from end_date)
            then 15
            when manufacture_year between extract(year from start_date) - 1 and extract(year from end_date) + 1
            then 10
            else 0
        end as date_score,
        case
            when cc_final = thatcham_cc then 15
            when abs(cc_final - thatcham_cc) between 1 and 4 then 8
            when abs(cc_final - thatcham_cc) between 5 and 49 then 4
            when abs(cc_final - thatcham_cc) between 50 and 149 then 0
            else -5
        end as cc_score,
        case
            when upper(body_final) like '%' || upper(thatcham_body) || '%' then 5
            else -10
        end as body_score,
        case
            when upper(fuel_final) = upper(thatcham_fuel) then 5
            else 0
        end as fuel_score,
        case
            when doors_final = thatcham_doors then 5
            else 0
        end as doors_score,
        case
            when upper(transmission_final) = upper(thatcham_transmission) then 5
            else 0
        end as transmission_score,
        case
            when bhp_final > 0 and bhp_final = thatcham_bhp then 8
            when bhp_final > 0 and abs(bhp_final - thatcham_bhp) <= (bhp_final * 0.01) then 7
            when bhp_final > 0 and abs(bhp_final - thatcham_bhp) <= (bhp_final * 0.05) then 6
            when bhp_final > 0 and abs(bhp_final - thatcham_bhp) <= (bhp_final * 0.1) then 5
            else 0
        end as bhp_score
    from cross_join
)
select
    *,
    (date_score + cc_score + body_score + fuel_score + doors_score + transmission_score + bhp_score) as total_score
from scoring
