-- Grain: One row per customer order.
-- Support order-level revenue, order counts and tips.

SELECT
    TO_HEX(SHA256(CAST(o.order_id AS STRING)))
        AS order_key,

    c.customer_key,
    r.restaurant_key,
    d.driver_key,
    dt.date_key,
    oc.order_context_key,

    -- Degenerate dimension
    o.order_id,
    o.order_datetime,

    -- Order-level measures
    o.order_count,
    o.delivered_order_count,
    o.order_gross_revenue,
    o.delivered_gross_revenue,
    o.adjusted_delivered_revenue,
    o.anomaly_delivered_revenue,
    o.tip_amount,

    -- Data quality indicators
    o.is_tip_missing,
    o.has_quantity_anomaly

FROM {{ ref('int_orders') }} AS o

LEFT JOIN {{ ref('dim_customer') }} AS c
    ON o.customer_id = c.customer_id
    AND o.order_datetime >= c.effective_from
    AND o.order_datetime < c.effective_to

LEFT JOIN {{ ref('dim_restaurant') }} AS r
    ON o.restaurant_id = r.restaurant_id

LEFT JOIN {{ ref('dim_driver') }} AS d
    ON o.driver_id = d.driver_id

LEFT JOIN {{ ref('dim_date') }} AS dt
    ON DATE(o.order_datetime) = dt.full_date

LEFT JOIN {{ ref('dim_order_context') }} AS oc
    ON o.order_status = oc.order_status
    AND o.payment_method = oc.payment_method