WITH source AS (
    SELECT raw_payload
    FROM {{ source('raw', 'JSON_ORDERS') }}
),
flattened AS (
    SELECT 
        f.value:order_id::VARCHAR AS order_id,
        f.value:order_ts::TIMESTAMP AS order_ts,
        f.value:store_id::VARCHAR AS store_id,
        f.value:customer_id::VARCHAR AS customer_id,
        f.value:channel::VARCHAR AS channel,
        f.value:payment_method::VARCHAR AS payment_method,
        f.value:promo_code::VARCHAR AS promo_code,
        f.value:items_count::INT AS items_count,
        f.value:qty_total::INT AS qty_total,
        f.value:subtotal_ngn::NUMBER(12,2) AS subtotal_ngn,
        f.value:discount_ngn::NUMBER(12,2) AS discount_ngn,
        f.value:tax_ngn::NUMBER(12,2) AS tax_ngn,
        f.value:delivery_fee_ngn::NUMBER(12,2) AS delivery_fee_ngn,
        f.value:total_amount_ngn::NUMBER(12,2) AS total_amount_ngn,
        f.value:promised_delivery_minutes::INT AS promised_delivery_minutes,
        f.value:actual_delivery_minutes::INT AS actual_delivery_minutes
    FROM source, LATERAL FLATTEN(input => raw_payload) f
),
enriched AS (
    SELECT 
        *,
        --Data Quality: Flag if promo code exists but discount is 0
        CASE WHEN promo_code IS NOT NULL AND discount_ngn = 0 THEN TRUE ELSE FALSE END AS is_promo_anomaly,
        
        --Transformation: Identify delivery channels for SLA joining later
        CASE WHEN channel IN ('Delivery', 'Online App') THEN TRUE ELSE FALSE END AS is_delivery_order
    FROM flattened
)
SELECT * FROM enriched