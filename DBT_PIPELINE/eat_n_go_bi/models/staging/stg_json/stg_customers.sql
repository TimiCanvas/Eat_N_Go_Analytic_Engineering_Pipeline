WITH source AS (
    SELECT raw_payload
    FROM {{ source('raw', 'JSON_CUSTOMERS') }}
),
flattened AS (
    SELECT 
        f.value:customer_id::VARCHAR AS customer_id,
        f.value:signup_date::DATE AS signup_date,
        f.value:city::VARCHAR AS city,
        f.value:phone::VARCHAR AS phone,
        --a little Engineering touch: I converted 0/1 integer to a proper boolean flag
        f.value:is_business::INT = 1 AS is_business 
    FROM source, LATERAL FLATTEN(input => raw_payload) f
)
SELECT * FROM flattened