-- Q2: How does adjusted delivered revenue
-- accumulate throughout each calendar year?

WITH monthly_revenue AS (

    SELECT
        d.year,
        d.month_number,
        d.month_name,

        COALESCE(
            SUM(f.delivered_gross_revenue), 0
        ) AS recorded_revenue,

        COALESCE(
            SUM(f.adjusted_delivered_revenue), 0
        ) AS adjusted_revenue

    FROM `aly6600-510219.metroeats_dw.dim_date` AS d

    LEFT JOIN `aly6600-510219.metroeats_dw.fct_orders` AS f
        ON d.date_key = f.date_key

    GROUP BY
        d.year,
        d.month_number,
        d.month_name

)

SELECT
    year,
    month_number,
    month_name,

    ROUND(recorded_revenue, 2)
        AS monthly_recorded_revenue,

    ROUND(adjusted_revenue, 2)
        AS monthly_adjusted_revenue,

    ROUND(
        SUM(recorded_revenue) OVER (
            PARTITION BY year
            ORDER BY month_number
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
        ), 2
    ) AS ytd_recorded_revenue,

    ROUND(
        SUM(adjusted_revenue) OVER (
            PARTITION BY year
            ORDER BY month_number
            ROWS BETWEEN UNBOUNDED PRECEDING
                AND CURRENT ROW
        ), 2
    ) AS ytd_adjusted_revenue

FROM monthly_revenue

ORDER BY
    year,
    month_number;