-- Clean and standardize original order transactions.
-- Preserve a hash of the raw record before cleaning.

SELECT
    TO_HEX(SHA256(TO_JSON_STRING(o))) AS source_row_hash,

    order_id,
    order_datetime,
    customer_id,
    TRIM(customer_name) AS customer_name,
    LOWER(TRIM(customer_email)) AS customer_email,
    TRIM(customer_city) AS customer_city,
    LPAD(CAST(customer_zip AS STRING), 5, '0') AS customer_zip,
    UPPER(TRIM(customer_state)) AS customer_state,

    restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    LOWER(TRIM(restaurant_cuisine)) AS restaurant_cuisine,

    driver_id,
    item_id,
    TRIM(item_name) AS item_name,
    LOWER(TRIM(item_category)) AS item_category,

    CAST(unit_price AS NUMERIC) AS unit_price,
    quantity,
    CAST(line_total AS NUMERIC) AS line_total,
    discount AS discount_raw,
    CAST(tip AS NUMERIC) AS tip_amount,

    LOWER(TRIM(payment_method)) AS payment_method,
    LOWER(TRIM(order_status)) AS order_status

FROM {{ source('metroeats', 'orders') }} AS o