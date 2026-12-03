-- Remove exact duplicates and apply data quality rules.
-- Keep original quantities and recorded revenue for auditing.

WITH deduplicated AS (

    SELECT DISTINCT *
    FROM {{ ref('stg_orders') }}

),

quality_check AS (

    SELECT
        o.*,

        o.quantity NOT IN (1, 2, 3)
            AS is_quantity_anomaly,

        o.discount_raw IS NULL
            AS is_discount_missing,

        o.restaurant_id IS DISTINCT FROM i.registered_restaurant_id
            AS is_restaurant_item_mismatch,

        LOWER(TRIM(o.customer_city))
            IS DISTINCT FROM LOWER(TRIM(c.city))
            AS is_customer_city_mismatch

    FROM deduplicated AS o

    LEFT JOIN {{ ref('stg_menu_items') }} AS i
        ON o.item_id = i.item_id

    LEFT JOIN {{ ref('stg_customers') }} AS c
        ON o.customer_id = c.customer_id

)

SELECT
    source_row_hash AS order_line_key,
    *,

    CASE
        WHEN is_quantity_anomaly THEN 0
        ELSE quantity
    END AS adjusted_quantity,

    line_total AS gross_revenue,

    CASE
        WHEN order_status = 'delivered'
        THEN line_total
        ELSE 0
    END AS delivered_gross_revenue,

    CASE
        WHEN order_status = 'delivered'
            AND NOT is_quantity_anomaly
        THEN line_total
        ELSE 0
    END AS adjusted_delivered_revenue,

    CASE
        WHEN order_status = 'delivered'
            AND is_quantity_anomaly
        THEN line_total
        ELSE 0
    END AS anomaly_delivered_revenue,

    1 AS order_line_count

FROM quality_check