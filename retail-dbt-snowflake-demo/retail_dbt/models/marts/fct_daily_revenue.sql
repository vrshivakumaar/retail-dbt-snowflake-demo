{{ config(
    materialized='incremental',
    unique_key='order_date',
    incremental_strategy='merge',
    on_schema_change='fail'
) }}

WITH base AS (
    SELECT *
    FROM {{ ref('stg_orders') }}
    {% if is_incremental() %}
    WHERE updated_at >= (
        SELECT DATEADD('day', -3, COALESCE(MAX(max_updated_at), '1970-01-01'::timestamp_ntz))
        FROM {{ this }}
    )
    {% endif %}
)

SELECT
    CAST(DATE_TRUNC('day', order_ts) AS DATE) AS order_date,
    SUM(order_amount) AS net_revenue,
    COUNT(DISTINCT order_id) AS order_count,
    MAX(updated_at) AS max_updated_at
FROM base
GROUP BY 1