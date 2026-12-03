-- Validate quantity flags and delivered revenue rules.
-- Any returned record represents a business rule failure.

SELECT
    f.order_line_key,
    f.order_id,
    f.quantity,
    f.is_quantity_anomaly,
    f.gross_revenue,
    f.delivered_gross_revenue,
    f.adjusted_delivered_revenue,
    f.anomaly_delivered_revenue

FROM {{ ref('fct_order_lines') }} AS f

LEFT JOIN {{ ref('dim_order_context') }} AS c
    ON f.order_context_key = c.order_context_key

WHERE
    f.quantity IS NULL

    OR c.order_status IS NULL

    OR f.is_quantity_anomaly
        IS DISTINCT FROM (f.quantity NOT IN (1, 2, 3))

    OR f.adjusted_delivered_revenue IS DISTINCT FROM
        CASE
            WHEN c.order_status = 'delivered'
                AND f.quantity IN (1, 2, 3)
            THEN f.gross_revenue
            ELSE 0
        END

    OR f.delivered_gross_revenue IS DISTINCT FROM
        (f.adjusted_delivered_revenue
         + f.anomaly_delivered_revenue)