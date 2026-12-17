--Overall executive KPIs
WITH activity AS (
    SELECT
        COUNT(DISTINCT id) AS activity_users,
        COUNT(*) AS activity_records,
        ROUND(AVG(total_steps), 0) AS avg_daily_steps,
        ROUND(AVG(calories), 0) AS avg_daily_calories,
        ROUND(AVG(total_active_minutes), 2)
            AS avg_active_minutes,
        ROUND(AVG(sedentary_minutes), 2)
            AS avg_sedentary_minutes,
        ROUND(
            100.0 * COUNT(*) FILTER (
                WHERE total_steps >= 10000
            ) / NULLIF(COUNT(total_steps), 0), 2
        ) AS step_goal_achievement_pct
    FROM core.fact_daily_activity
),

sleep AS (
    SELECT
        COUNT(DISTINCT id) AS sleep_users,
        ROUND(AVG(sleep_hours), 2) AS avg_sleep_hours,
        ROUND(AVG(sleep_efficiency) * 100, 2)
            AS avg_sleep_efficiency_pct
    FROM core.fact_daily_sleep
),

weight AS (
    SELECT
        COUNT(DISTINCT id) AS weight_users,
        COUNT(*) AS weight_records
    FROM core.fact_weight_log
)

SELECT
    (SELECT COUNT(*) FROM core.dim_user) AS total_users,
    a.*,
    s.*,
    w.*
FROM activity a
CROSS JOIN sleep s
CROSS JOIN weight w;

--Feature adoption and tracking participation

WITH participation AS (
    SELECT 'Daily Activity' AS tracking_feature,
           COUNT(DISTINCT id) AS users
    FROM core.fact_daily_activity

    UNION ALL

    SELECT 'Hourly Activity', COUNT(DISTINCT id)
    FROM core.fact_hourly_steps

    UNION ALL

    SELECT 'Sleep Tracking', COUNT(DISTINCT id)
    FROM core.fact_daily_sleep

    UNION ALL

    SELECT 'Weight Tracking', COUNT(DISTINCT id)
    FROM core.fact_weight_log
)

SELECT
    tracking_feature,
    users,
    (SELECT COUNT(*) FROM core.dim_user) AS total_users,
    ROUND(
        100.0 * users /
        NULLIF((SELECT COUNT(*) FROM core.dim_user), 0),
        2
    ) AS participation_pct
FROM participation
ORDER BY participation_pct DESC;

--Multi-feature tracking engagement

SELECT
    tracking_combination,
    COUNT(*) AS recorded_days,
    COUNT(DISTINCT id) AS unique_users,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage_of_days,

    ROUND(AVG(total_steps), 0)
        AS avg_daily_steps,

    ROUND(AVG(total_active_minutes), 2)
        AS avg_active_minutes,

    ROUND(AVG(sleep_hours), 2)
        AS avg_sleep_hours

FROM analytics.vw_daily_wellness

GROUP BY tracking_combination

ORDER BY recorded_days DESC;
