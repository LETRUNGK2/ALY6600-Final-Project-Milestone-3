-- Clean menu item master information.
-- Keep the registered restaurant for relationship validation.

SELECT
    item_id,
    restaurant_id AS registered_restaurant_id,
    TRIM(item_name) AS item_name,
    LOWER(TRIM(item_category)) AS item_category,
    CAST(base_price AS NUMERIC) AS base_price

FROM {{ source('metroeats', 'menu_items') }}