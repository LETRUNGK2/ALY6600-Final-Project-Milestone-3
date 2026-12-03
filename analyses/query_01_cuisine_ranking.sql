-- Q1: Which cuisines generate the highest monthly
-- adjusted revenue, and how do the rankings change
-- after excluding abnormal quantities?

WITH monthly_revenue AS (

    SELECT
        d.year,
        d.month_number,
        d.month_name,
        r.cuisine,

        SUM(f.delivered_gross_revenue)
            AS recorded_revenue,

        SUM(f.adjusted_delivered_revenue)
            AS adjusted_revenue

    FROM `aly6600-510219.metroeats_dw.fct_order_lines` AS f

    JOIN `aly6600-510219.metroeats_dw.dim_date` AS d
        ON f.date_key = d.date_key

    JOIN `aly6600-510219.metroeats_dw.dim_restaurant` AS r
        ON f.restaurant_key = r.restaurant_key

    JOIN `aly6600-510219.metroeats_dw.dim_order_context` AS oc
        ON f.order_context_key = oc.order_context_key

    WHERE oc.is_delivered = TRUE

    GROUP BY
        d.year,
        d.month_number,
        d.month_name,
        r.cuisine

),

ranked_revenue AS (

    SELECT
        *,

        DENSE_RANK() OVER (
            PARTITION BY year, month_number
            ORDER BY recorded_revenue DESC
        ) AS recorded_rank,

        DENSE_RANK() OVER (
            PARTITION BY year, month_number
            ORDER BY adjusted_revenue DESC
        ) AS adjusted_rank

    FROM monthly_revenue

)

SELECT
    year,
    month_number,
    month_name,
    cuisine,
    ROUND(recorded_revenue, 2) AS recorded_revenue,
    ROUND(adjusted_revenue, 2) AS adjusted_revenue,
    recorded_rank,
    adjusted_rank,
    recorded_rank - adjusted_rank AS rank_improvement

FROM ranked_revenue

ORDER BY
    year,
    month_number,
    adjusted_rank,
    cuisine;