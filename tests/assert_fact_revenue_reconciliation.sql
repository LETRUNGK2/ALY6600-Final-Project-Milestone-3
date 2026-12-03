-- Compare line-level and order-level revenue.

WITH line_revenue AS (

    SELECT
        order_id,
        SUM(gross_revenue) AS gross_revenue,
        SUM(delivered_gross_revenue) AS delivered_revenue,
        SUM(adjusted_delivered_revenue) AS adjusted_revenue,
        SUM(anomaly_delivered_revenue) AS anomaly_revenue

    FROM {{ ref('fct_order_lines') }}

    GROUP BY order_id

)

SELECT
    l.order_id AS line_order_id,
    o.order_id AS fact_order_id,
    l.delivered_revenue AS line_revenue,
    o.delivered_gross_revenue AS order_revenue

FROM line_revenue AS l

FULL OUTER JOIN {{ ref('fct_orders') }} AS o
    ON l.order_id = o.order_id

WHERE
    l.order_id IS NULL

    OR o.order_id IS NULL

    OR l.gross_revenue
        IS DISTINCT FROM o.order_gross_revenue

    OR l.delivered_revenue
        IS DISTINCT FROM o.delivered_gross_revenue

    OR l.adjusted_revenue
        IS DISTINCT FROM o.adjusted_delivered_revenue

    OR l.anomaly_revenue
        IS DISTINCT FROM o.anomaly_delivered_revenue