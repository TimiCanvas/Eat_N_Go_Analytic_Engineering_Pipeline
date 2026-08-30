WITH customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),
first_orders AS (
    SELECT 
        customer_id, 
        MIN(order_ts) AS first_order_date
    FROM {{ ref('stg_orders') }}
    GROUP BY customer_id
),
final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }} AS customer_key,
        c.customer_id,
        c.signup_date,
        c.city AS customer_city,
        c.phone,
        c.is_business,
        CASE 
            WHEN c.signup_date >= COALESCE(fo.first_order_date, '2099-01-01'::DATE) THEN 'New'
            ELSE 'Returning' 
        END AS customer_type
    FROM customers c
    LEFT JOIN first_orders fo ON c.customer_id = fo.customer_id
)
SELECT * FROM final