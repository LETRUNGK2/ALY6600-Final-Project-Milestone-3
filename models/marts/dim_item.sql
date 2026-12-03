-- Build menu item dimension.
-- Preserve registered restaurant information for auditing.

SELECT
    TO_HEX(SHA256(CAST(i.item_id AS STRING)))
        AS item_key,

    i.item_id,
    i.item_name,
    i.item_category,
    i.base_price,
    i.registered_restaurant_id,

    r.restaurant_name AS registered_restaurant_name

FROM {{ ref('stg_menu_items') }} AS i

LEFT JOIN {{ ref('stg_restaurants') }} AS r
    ON i.registered_restaurant_id = r.restaurant_id