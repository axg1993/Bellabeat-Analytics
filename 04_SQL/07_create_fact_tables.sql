--Create and populate all four fact tables
BEGIN;

-- 1. Daily Activity Fact Table

CREATE TABLE core.fact_daily_activity (
    LIKE staging.daily_activity,

    PRIMARY KEY (user_day_key),

    FOREIGN KEY (id)
        REFERENCES core.dim_user(id),

    FOREIGN KEY (activity_date)
        REFERENCES core.dim_date(date),

    UNIQUE (id, activity_date),

    CHECK (total_steps >= 0),
    CHECK (calories >= 0),
    CHECK (total_recorded_minutes BETWEEN 0 AND 1440)
);

ALTER TABLE core.fact_daily_activity
    ALTER COLUMN id SET NOT NULL,
    ALTER COLUMN activity_date SET NOT NULL,
    ALTER COLUMN total_steps SET NOT NULL;


-- 2. Daily Sleep Fact Table

CREATE TABLE core.fact_daily_sleep (
    LIKE staging.daily_sleep,

    PRIMARY KEY (user_day_key),

    FOREIGN KEY (id)
        REFERENCES core.dim_user(id),

    FOREIGN KEY (activity_date)
        REFERENCES core.dim_date(date),

    UNIQUE (id, activity_date),

    CHECK (total_minutes_asleep >= 0),
    CHECK (total_time_in_bed > 0),
    CHECK (total_minutes_asleep <= total_time_in_bed),
    CHECK (sleep_efficiency BETWEEN 0 AND 1)
);

ALTER TABLE core.fact_daily_sleep
    ALTER COLUMN id SET NOT NULL,
    ALTER COLUMN activity_date SET NOT NULL,
    ALTER COLUMN total_minutes_asleep SET NOT NULL,
    ALTER COLUMN total_time_in_bed SET NOT NULL;


-- 3. Hourly Steps Fact Table

CREATE TABLE core.fact_hourly_steps (
    LIKE staging.hourly_steps,

    PRIMARY KEY (hourly_record_key),

    FOREIGN KEY (id)
        REFERENCES core.dim_user(id),

    FOREIGN KEY (activity_date)
        REFERENCES core.dim_date(date),

    FOREIGN KEY (hour)
        REFERENCES core.dim_hour(hour),

    UNIQUE (id, activity_date, hour),

    CHECK (step_total >= 0)
);

ALTER TABLE core.fact_hourly_steps
    ALTER COLUMN id SET NOT NULL,
    ALTER COLUMN activity_date SET NOT NULL,
    ALTER COLUMN activity_hour SET NOT NULL,
    ALTER COLUMN hour SET NOT NULL,
    ALTER COLUMN step_total SET NOT NULL;


-- 4. Weight Log Fact Table

CREATE TABLE core.fact_weight_log (
    LIKE staging.weight_log,

    PRIMARY KEY (weight_record_key),

    FOREIGN KEY (id)
        REFERENCES core.dim_user(id),

    FOREIGN KEY (activity_date)
        REFERENCES core.dim_date(date),

    UNIQUE (id, log_id),

    CHECK (weight_kg > 0),
    CHECK (weight_pounds > 0),
    CHECK (bmi > 0)
);

ALTER TABLE core.fact_weight_log
    ALTER COLUMN id SET NOT NULL,
    ALTER COLUMN activity_date SET NOT NULL,
    ALTER COLUMN log_id SET NOT NULL,
    ALTER COLUMN weight_kg SET NOT NULL,
    ALTER COLUMN bmi SET NOT NULL;


-- 5. Populate All Fact Tables

INSERT INTO core.fact_daily_activity
SELECT * FROM staging.daily_activity;

INSERT INTO core.fact_daily_sleep
SELECT * FROM staging.daily_sleep;

INSERT INTO core.fact_hourly_steps
SELECT * FROM staging.hourly_steps;

INSERT INTO core.fact_weight_log
SELECT * FROM staging.weight_log;

COMMIT;

--Verify all four fact tables

SELECT 'fact_daily_activity' AS table_name,
       COUNT(*) AS total_rows
FROM core.fact_daily_activity

UNION ALL

SELECT 'fact_daily_sleep', COUNT(*)
FROM core.fact_daily_sleep

UNION ALL

SELECT 'fact_hourly_steps', COUNT(*)
FROM core.fact_hourly_steps

UNION ALL

SELECT 'fact_weight_log', COUNT(*)
FROM core.fact_weight_log;
