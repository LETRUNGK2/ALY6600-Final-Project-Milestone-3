-- Q3: How does adjusted Salads revenue change
-- compared with the previous calendar month?

WITH monthly_revenue AS (

    SELECT
        DATE_TRUNC(d.full_date, MONTH) AS revenue_month,

        SUM(
            CASE
                WHEN r.cuisine = 'salads'
                THEN f.delivered_gross_revenue
                ELSE 0
            END
        ) AS recorded_revenue,

        SUM(
            CASE
                WHEN r.cuisine = 'salads'
                THEN f.adjusted_delivered_revenue
                ELSE 0
            END
        ) AS adjusted_revenue

    FROM `aly6600-510219.metroeats_dw.dim_date` AS d

    LEFT JOIN `aly6600-510219.metroeats_dw.fct_order_lines` AS f
        ON d.date_key = f.date_key

    LEFT JOIN `aly6600-510219.metroeats_dw.dim_restaurant` AS r
        ON f.restaurant_key = r.restaurant_key

    GROUP BY revenue_month

),

previous_month AS (

    SELECT
        *,

        LAG(adjusted_revenue) OVER (
            ORDER BY revenue_month
        ) AS previous_month_revenue

    FROM monthly_revenue

)

SELECT
    revenue_month,

    ROUND(recorded_revenue, 2)
        AS recorded_revenue,

    ROUND(adjusted_revenue, 2)
        AS adjusted_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(
        adjusted_revenue - previous_month_revenue, 2
    ) AS mom_revenue_change,

    ROUND(
        SAFE_DIVIDE(
            adjusted_revenue - previous_month_revenue,
            previous_month_revenue
        ) * 100, 2
    ) AS mom_growth_percentage

FROM previous_month

ORDER BY revenue_month;