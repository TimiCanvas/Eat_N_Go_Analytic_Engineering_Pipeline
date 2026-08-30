WITH source AS (
    SELECT raw_payload
    FROM {{ source('raw', 'JSON_DELIVERIES') }}
),
flattened AS (
    SELECT 
        f.value:order_id::VARCHAR AS order_id,
        f.value:store_id::VARCHAR AS store_id,
        f.value:order_ts::TIMESTAMP AS order_ts,
        f.value:promised_delivery_minutes::INT AS promised_delivery_minutes,
        f.value:actual_delivery_minutes::INT AS actual_delivery_minutes,
        f.value:delivered_within_sla::INT = 1 AS delivered_within_sla_flag
    FROM source, LATERAL FLATTEN(input => raw_payload) f
)
SELECT * FROM flattened