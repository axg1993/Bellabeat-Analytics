--Sleep duration and efficiency distribution

SELECT
    sleep_category,
    COUNT(*) AS recorded_days,
    COUNT(DISTINCT id) AS unique_users,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage_of_days,

    ROUND(AVG(sleep_hours), 2)
        AS avg_sleep_hours,

    ROUND(AVG(time_in_bed_hours), 2)
        AS avg_time_in_bed,

    ROUND(AVG(sleep_efficiency) * 100, 2)
        AS avg_sleep_efficiency_pct,

    ROUND(AVG(awake_in_bed_minutes), 2)
        AS avg_awake_minutes

FROM core.fact_daily_sleep

GROUP BY sleep_category

ORDER BY avg_sleep_hours;

--Weekday vs. weekend sleep patterns

SELECT
    day_type,
    COUNT(*) AS recorded_days,
    COUNT(DISTINCT id) AS unique_users,

    ROUND(AVG(sleep_hours), 2)
        AS avg_sleep_hours,

    ROUND(AVG(time_in_bed_hours), 2)
        AS avg_time_in_bed,

    ROUND(AVG(sleep_efficiency) * 100, 2)
        AS avg_sleep_efficiency_pct,

    ROUND(AVG(awake_in_bed_minutes), 2)
        AS avg_awake_minutes,

    ROUND(STDDEV_SAMP(sleep_hours), 2)
        AS sleep_duration_stddev

FROM core.fact_daily_sleep

GROUP BY day_type

ORDER BY avg_sleep_hours DESC;

--Relationship between sleep and physical activity

SELECT
    activity_level,
    COUNT(*) AS matched_days,
    COUNT(DISTINCT id) AS unique_users,

    ROUND(AVG(total_steps), 0)
        AS avg_daily_steps,

    ROUND(AVG(total_active_minutes), 2)
        AS avg_active_minutes,

    ROUND(AVG(sleep_hours), 2)
        AS avg_sleep_hours,

    ROUND(AVG(sleep_efficiency) * 100, 2)
        AS avg_sleep_efficiency_pct,

    ROUND(
        CORR(total_steps, sleep_hours)::numeric, 4
    ) AS steps_sleep_correlation,

    ROUND(
        CORR(total_active_minutes, sleep_efficiency)
        ::numeric, 4
    ) AS activity_efficiency_correlation

FROM analytics.vw_daily_wellness

WHERE has_sleep_data = 1

GROUP BY activity_level

ORDER BY avg_daily_steps;

