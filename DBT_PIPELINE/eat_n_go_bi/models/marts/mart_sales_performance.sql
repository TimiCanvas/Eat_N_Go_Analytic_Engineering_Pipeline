WITH fact_orders AS (
    SELECT * FROM {{ ref('fact_orders') }}
),
dim_store AS (
    SELECT * FROM {{ ref('dim_store') }}
),
dim_customer AS (
    SELECT * FROM {{ ref('dim_customer') }}
),
dim_channel AS (
    SELECT * FROM {{ ref('dim_channel') }}
),
dim_payment AS (
    SELECT * FROM {{ ref('dim_payment_method') }}
),
enriched AS (
    SELECT
        -- Keys & IDs

        o.order_id,
        -- Store, City, Channel Mappings

        s.store_name,
        s.store_city,
        ch.channel_name,
        p.payment_method_name,

        -- Customer Mapping
        c.customer_type, -- "New" or "Returning"
        
        -- Standard Date Fields & Time Partitions
        o.order_date,
        DATE_TRUNC('week', o.order_ts)::DATE AS order_week,
        DATE_TRUNC('month', o.order_ts)::DATE AS order_month,
        DAYOFWEEK(o.order_ts) AS order_day_of_week,
        DATE_PART('hour', o.order_ts) AS order_hour,
        
        -- Promo Flag (Actual discount applied)
        CASE WHEN o.discount_ngn > 0 THEN TRUE ELSE FALSE END AS is_promo_applied,
        
        -- Delivery SLA Met Flag (Recalculated safely in Mart layer)
        CASE 
            WHEN o.actual_delivery_minutes IS NULL THEN NULL
            WHEN o.actual_delivery_minutes <= o.promised_delivery_minutes THEN TRUE 
            ELSE FALSE 
        END AS is_delivery_sla_met,
        
        -- Delay Minutes
        CASE 
            WHEN o.actual_delivery_minutes IS NULL THEN NULL 
            ELSE o.actual_delivery_minutes - o.promised_delivery_minutes 
        END AS delivery_delay_minutes,
        
        -- Items per order
        o.items_count,
        
        -- Average Order Value
        o.total_amount_ngn AS order_value_ngn,
                
        -- Financials
        o.subtotal_ngn,
        o.discount_ngn,
        o.tax_ngn,
        o.delivery_fee_ngn
        
    FROM fact_orders o
    LEFT JOIN dim_store s ON o.store_key = s.store_key
    LEFT JOIN dim_customer c ON o.customer_key = c.customer_key
    LEFT JOIN dim_channel ch ON o.channel_key = ch.channel_key
    LEFT JOIN dim_payment p ON o.payment_key = p.payment_key
)
SELECT * FROM enriched