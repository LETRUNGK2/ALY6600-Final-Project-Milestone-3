-- Build customer dimension with SCD Type 2 history.
-- Track geography and loyalty tier changes.

WITH customer_history AS (

    SELECT
        *,

        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY dbt_valid_from, dbt_scd_id
        ) AS version_number,

        FIRST_VALUE(signup_date) OVER (
            PARTITION BY customer_id
            ORDER BY dbt_valid_from, dbt_scd_id
        ) AS original_signup_date

    FROM {{ ref('snap_customers') }}

)

SELECT
    h.dbt_scd_id AS customer_key,
    h.customer_id,

    c.first_name,
    c.last_name,
    c.email,
    c.phone,

    h.zip,
    h.city,
    h.state,
    h.loyalty_tier,
    h.original_signup_date AS signup_date,

    CASE
        WHEN h.version_number = 1
        THEN TIMESTAMP('1900-01-01 00:00:00 UTC')
        ELSE h.dbt_valid_from
    END AS effective_from,

    COALESCE(
        h.dbt_valid_to,
        TIMESTAMP('9999-12-31 00:00:00 UTC')
    ) AS effective_to,

    h.dbt_valid_to IS NULL AS is_current,

    h.dbt_valid_from AS observed_from,

    h.version_number = 1 AS is_baseline_version

FROM customer_history AS h

LEFT JOIN {{ ref('stg_customers') }} AS c
    ON h.customer_id = c.customer_id