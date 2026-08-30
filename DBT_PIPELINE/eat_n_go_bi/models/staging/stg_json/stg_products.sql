WITH source AS (
    SELECT raw_payload
    FROM {{ source('raw', 'JSON_PRODUCTS') }}
),
flattened AS (
    SELECT 
        f.value:product_id::VARCHAR AS product_id,
        f.value:product_name::VARCHAR AS product_name,
        f.value:category::VARCHAR AS category,
        f.value:base_price_ngn::NUMBER(12,2) AS base_price_ngn
    FROM source, LATERAL FLATTEN(input => raw_payload) f
)
SELECT * FROM flattened