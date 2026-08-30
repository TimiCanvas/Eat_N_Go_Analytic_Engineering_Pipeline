WITH items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
),
dim_product AS (
    SELECT product_key, product_id FROM {{ ref('dim_product') }}
),
orders AS (
    SELECT order_key, order_id FROM {{ ref('fact_orders') }}
),
final AS (
    SELECT
        -- Surrogate key
        {{ dbt_utils.generate_surrogate_key(['i.order_id', 'i.product_id']) }} AS order_item_key,
        o.order_key,
        -- Natural Keys
        i.order_id,
        i.product_id,
        -- Foreign Key to Product Dimension
        p.product_key,
        -- Order Item Metrics
        i.qty,
        i.unit_price_ngn,
        i.line_total_ngn
    FROM items i
    LEFT JOIN dim_product p ON i.product_id = p.product_id
    LEFT JOIN orders o ON i.order_id = o.order_id
)
SELECT * FROM final