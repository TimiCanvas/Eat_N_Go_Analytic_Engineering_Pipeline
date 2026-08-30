WITH payments AS (
    SELECT DISTINCT payment_method 
    FROM {{ ref('stg_orders') }}
    WHERE payment_method IS NOT NULL
),
final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['payment_method']) }} AS payment_key,
        payment_method AS payment_method_name
    FROM payments
)
SELECT * FROM final