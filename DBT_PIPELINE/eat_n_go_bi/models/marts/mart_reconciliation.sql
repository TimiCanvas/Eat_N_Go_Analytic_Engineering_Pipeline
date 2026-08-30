WITH source_orders AS (
    SELECT 
        COUNT(*) AS src_order_count, 
        SUM(total_amount_ngn) AS src_order_revenue 
    FROM {{ ref('stg_orders') }}
),
target_orders AS (
    SELECT 
        COUNT(*) AS tgt_order_count, 
        SUM(total_amount_ngn) AS tgt_order_revenue 
    FROM {{ ref('fact_orders') }}
),
source_items AS (
    SELECT 
        COUNT(*) AS src_item_count, 
        SUM(line_total_ngn) AS src_item_revenue 
    FROM {{ ref('stg_order_items') }}
),
target_items AS (
    SELECT 
        COUNT(*) AS tgt_item_count, 
        SUM(line_total_ngn) AS tgt_item_revenue 
    FROM {{ ref('fact_order_items') }}
),
final AS (
    -- Order Level Reconciliation
    SELECT 
        'Order Count' AS metric,
        src_order_count AS source_value,
        tgt_order_count AS target_value,
        (src_order_count - tgt_order_count) AS variance
    FROM source_orders, target_orders
    
    UNION ALL
    
    SELECT 
        'Order Revenue (NGN)' AS metric,
        src_order_revenue,
        tgt_order_revenue,
        (src_order_revenue - tgt_order_revenue)
    FROM source_orders, target_orders
    
    UNION ALL
    
    -- Item Level Reconciliation
    SELECT 
        'Item Count' AS metric,
        src_item_count,
        tgt_item_count,
        (src_item_count - tgt_item_count)
    FROM source_items, target_items
    
    UNION ALL
    
    SELECT 
        'Item Revenue (NGN)' AS metric,
        src_item_revenue,
        tgt_item_revenue,
        (src_item_revenue - tgt_item_revenue)
    FROM source_items, target_items
)
SELECT * FROM final