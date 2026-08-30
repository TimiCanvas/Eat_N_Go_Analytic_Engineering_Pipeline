WITH source AS (
    SELECT 
        raw_payload
    FROM {{ source('raw', 'JSON_STORES') }}
),
flattened AS (
    SELECT 
        f.value:store_id::VARCHAR AS store_id,
        f.value:store_name::VARCHAR AS store_name,
        f.value:city::VARCHAR AS city,
        f.value:opening_hours::VARCHAR AS opening_hours,
        f.value:delivery_sla_minutes::INT AS delivery_sla_minutes
    FROM source, LATERAL FLATTEN(input => raw_payload) f
)
SELECT * FROM flattened