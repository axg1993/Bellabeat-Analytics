-- Rolling seven-day steps: SQL averages available calendar-day means equally.
-- Power BI Rolling 7 Day Average Steps averages individual activity records
-- across the same seven calendar days (record-weighted). Results can differ
-- when daily participant counts vary. Neither method imputes missing days.
-- Original calculations are intentionally retained.

--Rolling seven-day activity average
--Business question: How does physical activity evolve over time when short-term daily fluctuations are smoothed out?

WITH daily_summary AS (
    SELECT
        activity_date,
        COUNT(DISTINCT id) AS unique_users,
        AVG(total_steps) AS avg_daily_steps,
        AVG(total_active_minutes) AS avg_active_minutes
    FROM core.fact_daily_activity
    GROUP BY activity_date
)

SELECT
    activity_date,
    unique_users,

    ROUND(avg_daily_steps, 2)
        AS avg_daily_steps,

    ROUND(
        AVG(avg_daily_steps) OVER (
            ORDER BY activity_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS rolling_7day_steps,

    ROUND(
        AVG(avg_active_minutes) OVER (
            ORDER BY activity_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS rolling_7day_active_minutes

FROM daily_summary

ORDER BY activity_date;

--Week-over-week activity changes
--Business question: Is recorded physical activity improving or declining from one week to the next?

WITH weekly_summary AS (
    SELECT
        DATE_TRUNC('week', activity_date)::date
            AS week_start,
        COUNT(DISTINCT id) AS unique_users,
        COUNT(DISTINCT activity_date) AS recorded_dates,
        AVG(total_steps) AS avg_weekly_steps
    FROM core.fact_daily_activity
    GROUP BY 1
),

weekly_comparison AS (
    SELECT
        *,
        LAG(avg_weekly_steps) OVER (
            ORDER BY week_start
        ) AS previous_week_steps
    FROM weekly_summary
    WHERE recorded_dates = 7
)

SELECT
    week_start,
    unique_users,
    ROUND(avg_weekly_steps, 2)
        AS avg_daily_steps,
    ROUND(previous_week_steps, 2)
        AS previous_week_steps,

    ROUND(
        avg_weekly_steps - previous_week_steps, 2
    ) AS step_change,

    ROUND(
        100.0 * (avg_weekly_steps - previous_week_steps)
        / NULLIF(previous_week_steps, 0), 2
    ) AS wow_change_pct,

    CASE
        WHEN previous_week_steps IS NULL
            THEN 'Baseline'
        WHEN avg_weekly_steps > previous_week_steps
            THEN 'Improving'
        WHEN avg_weekly_steps < previous_week_steps
            THEN 'Declining'
        ELSE 'Stable'
    END AS activity_trend

FROM weekly_comparison

ORDER BY week_start;

--User performance ranking and quartile segmentation
--Business question: Which users belong to the highest and lowest relative activity groups?

WITH ranked_users AS (
    SELECT
        id,
        activity_days,
        avg_daily_steps,
        goal_achievement_pct,
        activity_segment,
        customer_segment,

        RANK() OVER (
            ORDER BY avg_daily_steps DESC
        ) AS activity_rank,

        NTILE(4) OVER (
            ORDER BY avg_daily_steps DESC, id
        ) AS activity_quartile

    FROM analytics.vw_customer_segments
    WHERE avg_daily_steps IS NOT NULL
)

SELECT
    *,
    CASE activity_quartile
        WHEN 1 THEN 'Top Activity Quartile'
        WHEN 2 THEN 'Upper Middle Quartile'
        WHEN 3 THEN 'Lower Middle Quartile'
        WHEN 4 THEN 'Bottom Activity Quartile'
    END AS performance_segment

FROM ranked_users

ORDER BY activity_rank, id;

