-- Generate a complete calendar dimension.
-- Include every date between the first and last order.

WITH date_range AS (

    SELECT
        MIN(DATE(order_datetime)) AS start_date,
        MAX(DATE(order_datetime)) AS end_date

    FROM {{ ref('int_orders') }}

),

calendar AS (

    SELECT full_date

    FROM date_range,
    UNNEST(
        GENERATE_DATE_ARRAY(start_date, end_date)
    ) AS full_date

)

SELECT
    CAST(FORMAT_DATE('%Y%m%d', full_date) AS INT64)
        AS date_key,

    full_date,

    EXTRACT(DAY FROM full_date) AS day_of_month,

    FORMAT_DATE('%A', full_date) AS day_name,

    EXTRACT(WEEK FROM full_date) AS week_of_year,

    EXTRACT(MONTH FROM full_date) AS month_number,

    FORMAT_DATE('%B', full_date) AS month_name,

    EXTRACT(QUARTER FROM full_date) AS quarter,

    EXTRACT(YEAR FROM full_date) AS year,

    EXTRACT(DAYOFWEEK FROM full_date) IN (1, 7)
        AS is_weekend

FROM calendar