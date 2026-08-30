WITH channels AS (
    SELECT DISTINCT channel 
    FROM {{ ref('stg_orders') }}
    WHERE channel IS NOT NULL
),
final AS (
    SELECT
        {{ dbt_utils.generate_surrogate_key(['channel']) }} AS channel_key,
        channel AS channel_name
    FROM channels
)
SELECT * FROM final