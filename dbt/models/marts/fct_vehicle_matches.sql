{{ config(materialized='table', table_type='iceberg') }}

with scored as (
    select * from {{ ref('int_scored_matches') }}
),
ranked as (
    select
        *,
        row_number() over (partition by vrm order by total_score desc) as match_rank
    from scored
),
best_match as (
    select
        vrm,
        vin,
        make_final,
        model_final,
        cc_final,
        bhp_final,
        fuel_final,
        body_final,
        transmission_final,
        doors_final,
        manufacture_year,
        abi_code,
        thatcham_make,
        thatcham_model,
        abi_description,
        insurance_group,
        total_score as match_confidence_score,
        date_score,
        cc_score,
        body_score,
        fuel_score,
        doors_score,
        transmission_score,
        bhp_score,
        current_date as matched_at
    from ranked
    where match_rank = 1
)
select * from best_match
