WITH source AS (
    SELECT raw_payload
    FROM {{ source('raw', 'JSON_ORDER_ITEMS') }}
),
flattened AS (
    SELECT 
        f.value:order_id::VARCHAR AS order_id,
        f.value:product_id::VARCHAR AS product_id,
        f.value:product_name::VARCHAR AS product_name,
        f.value:category::VARCHAR AS category,
        f.value:qty::INT AS qty,
        f.value:unit_price_ngn::NUMBER(12,2) AS unit_price_ngn,
        f.value:line_total_ngn::NUMBER(12,2) AS line_total_ngn
    FROM source, LATERAL FLATTEN(input => raw_payload) f
)
SELECT * FROM flattened