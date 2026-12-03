-- Build restaurant dimension using master information.

SELECT
    TO_HEX(SHA256(CAST(restaurant_id AS STRING)))
        AS restaurant_key,

    restaurant_id,
    restaurant_name,
    cuisine,
    zip,
    city,
    state,
    commission_rate,
    is_active

FROM {{ ref('stg_restaurants') }}