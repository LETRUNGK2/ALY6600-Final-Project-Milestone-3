-- Validate historical customer relationships.
-- Each order must match exactly one customer version.

SELECT
    o.order_id,
    COUNT(c.customer_key) AS matched_versions

FROM {{ ref('int_orders') }} AS o

LEFT JOIN {{ ref('dim_customer') }} AS c
    ON o.customer_id = c.customer_id
    AND o.order_datetime >= c.effective_from
    AND o.order_datetime < c.effective_to

GROUP BY o.order_id

HAVING COUNT(c.customer_key) != 1