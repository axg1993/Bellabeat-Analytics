-- Rolling seven-day steps: SQL averages available calendar-day means equally.
-- Power BI Rolling 7 Day Average Steps averages individual activity records
-- across the same seven calendar days (record-weighted). Results can differ
-- when daily participant counts vary. Neither method imputes missing days.
-- Original calculations are intentionally retained.

--Executive KPI summary

CREATE OR REPLACE VIEW analytics.vw_executive_kpis AS

SELECT
    (SELECT COUNT(*) FROM core.dim_user)
        AS total_users,

    (SELECT COUNT(*) FROM core.fact_daily_activity)
        AS total_activity_days,

    (SELECT ROUND(AVG(total_steps), 2)
     FROM core.fact_daily_activity)
        AS avg_daily_steps,

    (SELECT ROUND(AVG(calories), 2)
     FROM core.fact_daily_activity)
        AS avg_daily_calories,

    (SELECT ROUND(AVG(total_active_minutes), 2)
     FROM core.fact_daily_activity)
        AS avg_active_minutes,

    (SELECT ROUND(AVG(sedentary_minutes), 2)
     FROM core.fact_daily_activity)
        AS avg_sedentary_minutes,

    (SELECT ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE total_steps >= 10000
        ) / NULLIF(COUNT(total_steps), 0), 2)
     FROM core.fact_daily_activity)
        AS goal_achievement_pct,

    (SELECT ROUND(AVG(sleep_hours), 2)
     FROM core.fact_daily_sleep)
        AS avg_sleep_hours,

    (SELECT ROUND(AVG(sleep_efficiency) * 100, 2)
     FROM core.fact_daily_sleep)
        AS avg_sleep_efficiency_pct,

    (SELECT COUNT(DISTINCT id)
     FROM core.fact_daily_sleep)
        AS sleep_users,

    (SELECT COUNT(DISTINCT id)
     FROM core.fact_weight_log)
        AS weight_users;

--Daily activity trends

CREATE OR REPLACE VIEW analytics.vw_daily_trends AS

WITH daily AS (
    SELECT
        activity_date,
        COUNT(DISTINCT id) AS unique_users,
        SUM(total_steps) AS total_steps,
        AVG(total_steps) AS avg_daily_steps,
        AVG(calories) AS avg_daily_calories,
        AVG(total_active_minutes) AS avg_active_minutes,
        AVG(sedentary_minutes) AS avg_sedentary_minutes
    FROM core.fact_daily_activity
    GROUP BY activity_date
)

SELECT
    *,
    ROUND(
        AVG(avg_daily_steps) OVER (
            ORDER BY activity_date
            RANGE BETWEEN INTERVAL '6 days' PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS rolling_7day_steps

FROM daily;

--Hourly activity profile

CREATE OR REPLACE VIEW analytics.vw_hourly_profile AS

SELECT
    f.hour,
    h.hour_label,
    h.time_of_day,
    h.time_of_day_sort,
    d.day_type,

    COUNT(*) AS recorded_hours,
    COUNT(DISTINCT f.id) AS unique_users,
    SUM(f.step_total) AS total_steps,

    ROUND(AVG(f.step_total), 2)
        AS avg_hourly_steps,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE f.step_total = 0
        ) / NULLIF(COUNT(*), 0), 2
    ) AS zero_step_pct

FROM core.fact_hourly_steps f

JOIN core.dim_hour h
    ON f.hour = h.hour

JOIN core.dim_date d
    ON f.activity_date = d.date

GROUP BY
    f.hour,
    h.hour_label,
    h.time_of_day,
    h.time_of_day_sort,
    d.day_type;

--Verify all six analytical views

SELECT 'vw_daily_wellness' AS view_name,
       COUNT(*) AS total_rows
FROM analytics.vw_daily_wellness

UNION ALL

SELECT 'vw_weight_user_summary', COUNT(*)
FROM analytics.vw_weight_user_summary

UNION ALL

SELECT 'vw_customer_segments', COUNT(*)
FROM analytics.vw_customer_segments

UNION ALL

SELECT 'vw_executive_kpis', COUNT(*)
FROM analytics.vw_executive_kpis

UNION ALL

SELECT 'vw_daily_trends', COUNT(*)
FROM analytics.vw_daily_trends

UNION ALL

SELECT 'vw_hourly_profile', COUNT(*)
FROM analytics.vw_hourly_profile;
