CREATE TABLE IF NOT EXISTS staging.dim_user (
    id TEXT
);


CREATE TABLE IF NOT EXISTS staging.dim_date (
    date DATE,
    year INTEGER,
    month_number INTEGER,
    month_name TEXT,
    day INTEGER,
    weekday TEXT,
    weekday_number INTEGER,
    day_type TEXT,
    month_start DATE
);


CREATE TABLE IF NOT EXISTS staging.dim_hour (
    hour INTEGER,
    hour_label TEXT,
    time_of_day TEXT,
    time_of_day_sort INTEGER
);


CREATE TABLE IF NOT EXISTS staging.daily_activity (
    id TEXT,
    activity_date DATE,
    total_steps INTEGER,
    total_distance NUMERIC,
    tracker_distance NUMERIC,
    logged_activities_distance NUMERIC,
    very_active_distance NUMERIC,
    moderately_active_distance NUMERIC,
    light_active_distance NUMERIC,
    sedentary_active_distance NUMERIC,
    very_active_minutes INTEGER,
    fairly_active_minutes INTEGER,
    lightly_active_minutes INTEGER,
    sedentary_minutes INTEGER,
    calories INTEGER,
    total_recorded_minutes INTEGER,
    weekday TEXT,
    total_active_minutes INTEGER,
    activity_level TEXT,
    sedentary_percentage NUMERIC,
    active_percentage NUMERIC,
    recording_coverage NUMERIC,
    recording_status TEXT,
    day_type TEXT,
    step_goal_status TEXT,
    weekday_number INTEGER,
    user_day_key TEXT
);


CREATE TABLE IF NOT EXISTS staging.daily_sleep (
    id TEXT,
    activity_date DATE,
    total_sleep_records INTEGER,
    total_minutes_asleep INTEGER,
    total_time_in_bed INTEGER,
    sleep_hours NUMERIC,
    time_in_bed_hours NUMERIC,
    awake_in_bed_minutes INTEGER,
    sleep_efficiency NUMERIC,
    sleep_category TEXT,
    sleep_efficiency_category TEXT,
    weekday TEXT,
    day_type TEXT,
    weekday_number INTEGER,
    user_day_key TEXT
);


CREATE TABLE IF NOT EXISTS staging.hourly_steps (
    id TEXT,
    activity_hour TIMESTAMP,
    step_total INTEGER,
    activity_date DATE,
    hour INTEGER,
    hour_label TEXT,
    time_of_day TEXT,
    time_of_day_sort INTEGER,
    hourly_activity_level TEXT,
    weekday TEXT,
    weekday_number INTEGER,
    day_type TEXT,
    user_day_key TEXT,
    hourly_record_key TEXT
);


CREATE TABLE IF NOT EXISTS staging.weight_log (
    id TEXT,
    date TIMESTAMP,
    weight_kg NUMERIC,
    weight_pounds NUMERIC,
    bmi NUMERIC,
    is_manual_report BOOLEAN,
    log_id TEXT,
    activity_date DATE,
    bmi_category TEXT,
    bmi_category_sort INTEGER,
    reporting_method TEXT,
    weekday TEXT,
    weekday_number INTEGER,
    day_type TEXT,
    month DATE,
    user_day_key TEXT,
    weight_record_key TEXT
);


CREATE TABLE IF NOT EXISTS staging.weight_user_summary (
    id TEXT,
    total_weight_logs INTEGER,
    average_weight_kg NUMERIC,
    average_bmi NUMERIC,
    first_weight_log DATE,
    last_weight_log DATE,
    tracking_frequency TEXT
);


CREATE TABLE IF NOT EXISTS staging.daily_wellness (
    LIKE staging.daily_activity,

    -- Sleep metrics
    total_sleep_records INTEGER,
    total_minutes_asleep INTEGER,
    total_time_in_bed INTEGER,
    sleep_hours NUMERIC,
    time_in_bed_hours NUMERIC,
    awake_in_bed_minutes INTEGER,
    sleep_efficiency NUMERIC,
    sleep_category TEXT,
    sleep_efficiency_category TEXT,

    -- Hourly activity metrics
    hourly_total_steps INTEGER,
    average_hourly_steps NUMERIC,
    peak_hourly_steps INTEGER,
    recorded_hours INTEGER,
    hourly_recording_coverage NUMERIC,

    -- Weight metrics
    daily_average_weight_kg NUMERIC,
    daily_average_bmi NUMERIC,
    daily_weight_logs INTEGER,

    -- Integrated business metrics
    has_sleep_data INTEGER,
    has_weight_data INTEGER,
    has_hourly_data INTEGER,
    tracking_combination TEXT,
    step_count_difference INTEGER,
    step_consistency_status TEXT
);

SELECT table_schema,
       table_name
FROM information_schema.tables
WHERE table_schema = 'staging'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


SELECT
    table_name,
    COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'staging'
GROUP BY table_name
ORDER BY table_name;

SELECT *
FROM staging.dim_user
ORDER BY id;

SELECT COUNT(*) AS total_users
FROM staging.dim_user;

SELECT COUNT(*) AS total_hours
FROM staging.dim_hour;

SELECT COUNT(*) AS total_dates
FROM staging.dim_date;

SELECT COUNT(*) AS total_records
FROM staging.daily_activity;

SELECT *
FROM staging.daily_activity
LIMIT 10;

SELECT COUNT(*) AS total_records
FROM staging.daily_sleep;

SELECT COUNT(*) AS total_records
FROM staging.hourly_steps;