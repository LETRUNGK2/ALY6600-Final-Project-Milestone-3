-- Clean delivery driver master information.

SELECT
    driver_id,
    TRIM(driver_name) AS driver_name,
    LOWER(TRIM(vehicle_type)) AS vehicle_type,
    TRIM(region) AS region,
    hire_date,
    LOWER(TRIM(status)) AS driver_status

FROM {{ source('metroeats', 'drivers') }}