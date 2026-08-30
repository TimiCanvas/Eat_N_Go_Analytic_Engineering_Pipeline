WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),
deliveries AS (
    SELECT * FROM {{ ref('stg_deliveries') }}
),
dim_store AS (
    SELECT store_key, store_id FROM {{ ref('dim_store') }}
),
dim_customer AS (
    SELECT customer_key, customer_id FROM {{ ref('dim_customer') }}
),
dim_channel AS (
    SELECT channel_key, channel_name FROM {{ ref('dim_channel') }}
),
dim_payment AS (
    SELECT payment_key, payment_method_name FROM {{ ref('dim_payment_method') }}
),
final AS (
    SELECT
        -- Surrogate Key
        {{ dbt_utils.generate_surrogate_key(['o.order_id']) }} AS order_key, 
        -- Natural Key
        o.order_id,
        -- Foreign Keys to the dimension tables
        s.store_key,
        c.customer_key,
        ch.channel_key,
        p.payment_key,
        -- Dates
        o.order_ts,
        CAST(o.order_ts AS DATE) AS order_date,
        -- Order Financials (only at order level to prevent double counting)
        o.subtotal_ngn,
        o.discount_ngn,
        o.tax_ngn,
        o.delivery_fee_ngn,
        o.total_amount_ngn,
        -- Order Metrics
        o.items_count,
        o.qty_total,
        -- Delivery Metrics (I did a 1:1 join, because the relationship is 1:1 between orders and deliveries)
        d.promised_delivery_minutes,
        d.actual_delivery_minutes,
        d.delivered_within_sla_flag
        
    FROM orders o
    LEFT JOIN dim_store s ON o.store_id = s.store_id
    LEFT JOIN dim_customer c ON o.customer_id = c.customer_id
    LEFT JOIN dim_channel ch ON o.channel = ch.channel_name
    LEFT JOIN dim_payment p ON o.payment_method = p.payment_method_name
    LEFT JOIN deliveries d ON o.order_id = d.order_id
)
SELECT * FROM final