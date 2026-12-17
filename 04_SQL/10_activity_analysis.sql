--Weekday vs. weekend activity

SELECT
    day_type,
    COUNT(*) AS recorded_days,
    COUNT(DISTINCT id) AS unique_users,
    ROUND(AVG(total_steps), 0) AS avg_steps,
    ROUND(AVG(calories), 0) AS avg_calories,
    ROUND(AVG(total_active_minutes), 2)
        AS avg_active_minutes,
    ROUND(AVG(sedentary_minutes), 2)
        AS avg_sedentary_minutes,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_steps >= 10000
        ) / NULLIF(COUNT(total_steps), 0), 2
    ) AS goal_achievement_pct

FROM core.fact_daily_activity

GROUP BY day_type

ORDER BY avg_steps DESC;

--Physical activity segmentation

SELECT
    activity_level,
    COUNT(*) AS recorded_days,
    COUNT(DISTINCT id) AS unique_users,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage_of_days,

    ROUND(AVG(total_steps), 0)
        AS avg_steps,

    ROUND(AVG(total_active_minutes), 2)
        AS avg_active_minutes,

    ROUND(AVG(sedentary_minutes), 2)
        AS avg_sedentary_minutes,

    ROUND(AVG(calories), 0)
        AS avg_calories

FROM core.fact_daily_activity

GROUP BY activity_level

ORDER BY avg_steps;

--Daily activity patterns and goal achievement

SELECT
    weekday,
    weekday_number,
    COUNT(*) AS recorded_days,

    ROUND(AVG(total_steps), 0)
        AS avg_steps,

    ROUND(AVG(total_active_minutes), 2)
        AS avg_active_minutes,

    ROUND(AVG(sedentary_minutes), 2)
        AS avg_sedentary_minutes,

    ROUND(AVG(sedentary_percentage) * 100, 2)
        AS avg_sedentary_pct,

    COUNT(*) FILTER (
        WHERE total_steps >= 10000
    ) AS goal_achieved_days,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_steps >= 10000
        ) / NULLIF(COUNT(total_steps), 0), 2
    ) AS goal_achievement_pct

FROM core.fact_daily_activity

GROUP BY weekday, weekday_number

ORDER BY weekday_number;

