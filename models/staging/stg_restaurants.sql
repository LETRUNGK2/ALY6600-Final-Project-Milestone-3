-- Clean restaurant master information.

SELECT
    restaurant_id,
    TRIM(restaurant_name) AS restaurant_name,
    LOWER(TRIM(cuisine)) AS cuisine,
    LPAD(CAST(zip AS STRING), 5, '0') AS zip,
    TRIM(city) AS city,
    UPPER(TRIM(state)) AS state,
    CAST(commission_rate AS NUMERIC) AS commission_rate,

    CASE
        WHEN is_active = 1 THEN TRUE
        WHEN is_active = 0 THEN FALSE
        ELSE NULL
    END AS is_active

FROM {{ source('metroeats', 'restaurants') }}