-- Grain: One row per retained order line.
-- Connect transaction measures to all six dimensions.

SELECT
    o.order_line_key,

    c.customer_key,
    r.restaurant_key,
    i.item_key,
    d.driver_key,
    dt.date_key,
    oc.order_context_key,

    -- Degenerate dimension
    o.order_id,
    o.order_datetime,

    -- Transaction measures
    o.quantity,
    o.adjusted_quantity,
    o.unit_price,
    o.discount_raw,
    o.gross_revenue,
    o.delivered_gross_revenue,
    o.adjusted_delivered_revenue,
    o.anomaly_delivered_revenue,
    o.order_line_count,

    -- Data quality indicators
    o.is_quantity_anomaly,
    o.is_discount_missing,
    o.is_restaurant_item_mismatch,
    o.is_customer_city_mismatch

FROM {{ ref('int_order_lines') }} AS o

LEFT JOIN {{ ref('dim_customer') }} AS c
    ON o.customer_id = c.customer_id
    AND o.order_datetime >= c.effective_from
    AND o.order_datetime < c.effective_to

LEFT JOIN {{ ref('dim_restaurant') }} AS r
    ON o.restaurant_id = r.restaurant_id

LEFT JOIN {{ ref('dim_item') }} AS i
    ON o.item_id = i.item_id

LEFT JOIN {{ ref('dim_driver') }} AS d
    ON o.driver_id = d.driver_id

LEFT JOIN {{ ref('dim_date') }} AS dt
    ON DATE(o.order_datetime) = dt.full_date

LEFT JOIN {{ ref('dim_order_context') }} AS oc
    ON o.order_status = oc.order_status
    AND o.payment_method = oc.payment_method