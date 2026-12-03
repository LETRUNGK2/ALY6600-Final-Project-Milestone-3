-- Aggregate order lines to one row per order.
-- Count tips only once to avoid double-counting.

SELECT
    order_id,
    order_datetime,
    customer_id,
    restaurant_id,
    driver_id,
    payment_method,
    order_status,

    1 AS order_count,

    CASE
        WHEN order_status = 'delivered' THEN 1
        ELSE 0
    END AS delivered_order_count,

    SUM(gross_revenue) AS order_gross_revenue,

    SUM(delivered_gross_revenue)
        AS delivered_gross_revenue,

    SUM(adjusted_delivered_revenue)
        AS adjusted_delivered_revenue,

    SUM(anomaly_delivered_revenue)
        AS anomaly_delivered_revenue,

    MAX(tip_amount) AS tip_amount,

    MAX(tip_amount) IS NULL AS is_tip_missing,

    COUNTIF(is_quantity_anomaly) > 0
        AS has_quantity_anomaly

FROM {{ ref('int_order_lines') }}

GROUP BY
    order_id,
    order_datetime,
    customer_id,
    restaurant_id,
    driver_id,
    payment_method,
    order_status