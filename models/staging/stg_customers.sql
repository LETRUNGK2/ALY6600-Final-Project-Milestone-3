-- Clean customer master information.

SELECT
    customer_id,
    TRIM(first_name) AS first_name,
    TRIM(last_name) AS last_name,
    LOWER(TRIM(email)) AS email,
    TRIM(phone) AS phone,
    LPAD(CAST(zip AS STRING), 5, '0') AS zip,
    TRIM(city) AS city,
    UPPER(TRIM(state)) AS state,
    LOWER(TRIM(loyalty_tier)) AS loyalty_tier,
    signup_date

FROM {{ source('metroeats', 'customers') }}