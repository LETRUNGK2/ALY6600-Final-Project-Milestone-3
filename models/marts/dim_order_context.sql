-- Build a junk dimension for order status
-- and payment method combinations.

WITH order_context AS (

    SELECT DISTINCT
        order_status,
        payment_method

    FROM {{ ref('int_orders') }}

)

SELECT
    TO_HEX(SHA256(
        CONCAT(order_status, '|', payment_method)
    )) AS order_context_key,

    order_status,
    payment_method,

    CASE
        WHEN payment_method = 'card'
        THEN 'card'

        WHEN payment_method IN ('paypal', 'apple_pay')
        THEN 'digital_wallet'

        ELSE 'unknown'
    END AS payment_channel,

    order_status = 'delivered' AS is_delivered,

    order_status = 'cancelled' AS is_cancelled

FROM order_context