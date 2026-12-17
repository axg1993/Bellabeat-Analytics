--Create the Daily Wellness view

CREATE OR REPLACE VIEW analytics.vw_daily_wellness AS

WITH hourly_summary AS (
    SELECT
        id,
        activity_date,
        SUM(step_total) AS hourly_total_steps,
        AVG(step_total) AS average_hourly_steps,
        MAX(step_total) AS peak_hourly_steps,
        COUNT(*) AS recorded_hours,
        COUNT(*) / 24.0 AS hourly_recording_coverage
    FROM core.fact_hourly_steps
    GROUP BY id, activity_date
),

weight_summary AS (
    SELECT
        id,
        activity_date,
        AVG(weight_kg) AS daily_average_weight_kg,
        AVG(bmi) AS daily_average_bmi,
        COUNT(*) AS daily_weight_logs
    FROM core.fact_weight_log
    GROUP BY id, activity_date
)

SELECT
    a.*,

    -- Sleep metrics
    s.total_sleep_records,
    s.total_minutes_asleep,
    s.total_time_in_bed,
    s.sleep_hours,
    s.time_in_bed_hours,
    s.awake_in_bed_minutes,
    s.sleep_efficiency,
    s.sleep_category,
    s.sleep_efficiency_category,

    -- Hourly activity metrics
    h.hourly_total_steps,
    h.average_hourly_steps,
    h.peak_hourly_steps,
    h.recorded_hours,
    h.hourly_recording_coverage,

    -- Weight metrics
    w.daily_average_weight_kg,
    w.daily_average_bmi,
    w.daily_weight_logs,

    -- Tracking indicators
    CASE WHEN s.total_minutes_asleep IS NOT NULL
        THEN 1 ELSE 0
    END AS has_sleep_data,

    CASE WHEN w.daily_weight_logs IS NOT NULL
        THEN 1 ELSE 0
    END AS has_weight_data,

    CASE WHEN h.recorded_hours IS NOT NULL
        THEN 1 ELSE 0
    END AS has_hourly_data,

    -- Tracking combination
    CASE
        WHEN s.total_minutes_asleep IS NOT NULL
         AND w.daily_weight_logs IS NOT NULL
            THEN 'Activity + Sleep + Weight'

        WHEN s.total_minutes_asleep IS NOT NULL
            THEN 'Activity + Sleep'

        WHEN w.daily_weight_logs IS NOT NULL
            THEN 'Activity + Weight'

        ELSE 'Activity Only'
    END AS tracking_combination,

    -- Step consistency
    a.total_steps - h.hourly_total_steps
        AS step_count_difference,

    CASE
        WHEN h.recorded_hours IS NULL
            THEN 'No Hourly Data'

        WHEN h.recorded_hours <> 24
            THEN 'Incomplete Hourly Coverage'

        WHEN a.total_steps = h.hourly_total_steps
            THEN 'Exact Match'

        ELSE 'Mismatch'
    END AS step_consistency_status

FROM core.fact_daily_activity a

LEFT JOIN core.fact_daily_sleep s
    ON a.id = s.id
    AND a.activity_date = s.activity_date

LEFT JOIN hourly_summary h
    ON a.id = h.id
    AND a.activity_date = h.activity_date

LEFT JOIN weight_summary w
    ON a.id = w.id
    AND a.activity_date = w.activity_date;

--Create the Weight User Summary view

CREATE OR REPLACE VIEW analytics.vw_weight_user_summary AS

SELECT
    id,
    COUNT(*) AS total_weight_logs,
    AVG(weight_kg) AS average_weight_kg,
    AVG(bmi) AS average_bmi,
    MIN(activity_date) AS first_weight_log,
    MAX(activity_date) AS last_weight_log,

    CASE
        WHEN COUNT(*) = 1 THEN 'One-time Tracker'
        WHEN COUNT(*) <= 5 THEN 'Occasional Tracker'
        WHEN COUNT(*) <= 15 THEN 'Regular Tracker'
        ELSE 'Frequent Tracker'
    END AS tracking_frequency

FROM core.fact_weight_log

GROUP BY id;

--Validate both analytical views

SELECT
    'Daily Wellness' AS view_name,
    COUNT(*) AS actual_rows,
    1373 AS expected_rows
FROM analytics.vw_daily_wellness

UNION ALL

SELECT
    'Weight User Summary',
    COUNT(*),
    13
FROM analytics.vw_weight_user_summary;
