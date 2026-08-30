WITH source AS (
    SELECT * FROM {{ ref('stg_stores') }}
),
final AS (
    SELECT
        -- unique key for the dimension
        {{ dbt_utils.generate_surrogate_key(['store_id']) }} AS store_key,
        store_id,
        store_name,
        city AS store_city,
        opening_hours,
        delivery_sla_minutes
    FROM source
)
SELECT * FROM final