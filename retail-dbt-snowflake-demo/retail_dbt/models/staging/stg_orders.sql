SELECT
    order_id,
    customer_id,
    UPPER(TRIM(order_status)) AS order_status,
    CAST(order_amount AS NUMBER(18,2)) AS order_amount,
    CAST(order_ts AS TIMESTAMP_NTZ) AS order_ts,
    CAST(updated_at AS TIMESTAMP_NTZ) AS updated_at
FROM {{ source('raw', 'orders_raw') }}
WHERE order_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id, updated_at
    ORDER BY order_ts DESC
) = 1