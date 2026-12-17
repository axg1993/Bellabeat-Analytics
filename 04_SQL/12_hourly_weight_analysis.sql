--Hourly activity patterns

SELECT
    h.hour,
    d.hour_label,
    d.time_of_day,

    COUNT(*) AS recorded_hours,
    COUNT(DISTINCT h.id) AS unique_users,

    ROUND(AVG(h.step_total), 2)
        AS avg_hourly_steps,

    SUM(h.step_total) AS total_steps,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE h.step_total = 0
        ) / COUNT(*), 2
    ) AS zero_step_pct,

    DENSE_RANK() OVER (
        ORDER BY AVG(h.step_total) DESC
    ) AS activity_rank

FROM core.fact_hourly_steps h

JOIN core.dim_hour d
    ON h.hour = d.hour

GROUP BY h.hour, d.hour_label, d.time_of_day

ORDER BY h.hour;

--Time-of-day activity across weekdays and weekends

SELECT
    d.day_type,
    h.time_of_day,
    h.time_of_day_sort,

    COUNT(*) AS recorded_hours,
    COUNT(DISTINCT f.id) AS unique_users,

    ROUND(AVG(f.step_total), 2)
        AS avg_hourly_steps,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.step_total = 0
        ) / COUNT(*), 2
    ) AS zero_step_pct,

    ROUND(
        100.0 * SUM(f.step_total) /
        NULLIF(
            SUM(SUM(f.step_total)) OVER (
                PARTITION BY d.day_type
            ), 0
        ), 2
    ) AS step_contribution_pct

FROM core.fact_hourly_steps f

JOIN core.dim_hour h
    ON f.hour = h.hour

JOIN core.dim_date d
    ON f.activity_date = d.date

GROUP BY
    d.day_type,
    h.time_of_day,
    h.time_of_day_sort

ORDER BY
    d.day_type,
    h.time_of_day_sort;

--Weight tracking engagement

SELECT
    tracking_frequency,

    COUNT(*) AS unique_users,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage_of_weight_users,

    SUM(total_weight_logs)
        AS total_weight_records,

    ROUND(AVG(total_weight_logs), 2)
        AS avg_logs_per_user,

    ROUND(AVG(average_weight_kg), 2)
        AS avg_weight_kg,

    ROUND(AVG(average_bmi), 2)
        AS avg_bmi,

    ROUND(
        AVG(last_weight_log - first_weight_log), 2
    ) AS avg_tracking_span_days

FROM analytics.vw_weight_user_summary

GROUP BY tracking_frequency

ORDER BY avg_logs_per_user DESC;
