--Primary key validation
WITH keys AS (
    SELECT 'daily_activity' AS tbl, user_day_key AS key
    FROM staging.daily_activity
    UNION ALL
    SELECT 'daily_sleep', user_day_key
    FROM staging.daily_sleep
    UNION ALL
    SELECT 'hourly_steps', hourly_record_key
    FROM staging.hourly_steps
    UNION ALL
    SELECT 'weight_log', weight_record_key
    FROM staging.weight_log
    UNION ALL
    SELECT 'daily_wellness', user_day_key
    FROM staging.daily_wellness
    UNION ALL
    SELECT 'weight_user_summary', id
    FROM staging.weight_user_summary
    UNION ALL
    SELECT 'dim_user', id
    FROM staging.dim_user
    UNION ALL
    SELECT 'dim_date', date::text
    FROM staging.dim_date
    UNION ALL
    SELECT 'dim_hour', hour::text
    FROM staging.dim_hour
)
SELECT
    tbl AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT key) AS unique_keys,
    COUNT(key) - COUNT(DISTINCT key) AS duplicates,
    COUNT(*) FILTER (
        WHERE key IS NULL OR TRIM(key) = ''
    ) AS missing_keys
FROM keys
GROUP BY tbl
ORDER BY tbl;

--Referential integrity and numerical validation
WITH facts AS (
    SELECT 'activity' AS source, id, activity_date
    FROM staging.daily_activity
    UNION ALL
    SELECT 'sleep', id, activity_date
    FROM staging.daily_sleep
    UNION ALL
    SELECT 'hourly', id, activity_date
    FROM staging.hourly_steps
    UNION ALL
    SELECT 'weight', id, activity_date
    FROM staging.weight_log
),
checks AS (
    SELECT 'Unmatched users' AS test, COUNT(*) AS issues
    FROM facts f
    LEFT JOIN staging.dim_user u ON f.id = u.id
    WHERE u.id IS NULL

    UNION ALL
    SELECT 'Unmatched dates', COUNT(*)
    FROM facts f
    LEFT JOIN staging.dim_date d
        ON f.activity_date = d.date
    WHERE d.date IS NULL

    UNION ALL
    SELECT 'Unmatched hours', COUNT(*)
    FROM staging.hourly_steps h
    LEFT JOIN staging.dim_hour d ON h.hour = d.hour
    WHERE d.hour IS NULL

    UNION ALL
    SELECT 'Invalid activity', COUNT(*)
    FROM staging.daily_activity
    WHERE total_steps < 0
       OR total_steps IS NULL
       OR calories < 0
       OR total_recorded_minutes NOT BETWEEN 0 AND 1440

    UNION ALL
    SELECT 'Invalid sleep', COUNT(*)
    FROM staging.daily_sleep
    WHERE total_minutes_asleep < 0
       OR total_time_in_bed <= 0
       OR total_minutes_asleep > total_time_in_bed
       OR sleep_efficiency NOT BETWEEN 0 AND 1
       OR total_minutes_asleep IS NULL
       OR total_time_in_bed IS NULL

    UNION ALL
    SELECT 'Invalid hourly steps', COUNT(*)
    FROM staging.hourly_steps
    WHERE step_total < 0 OR step_total IS NULL

    UNION ALL
    SELECT 'Invalid weight or BMI', COUNT(*)
    FROM staging.weight_log
    WHERE weight_kg <= 0 OR bmi <= 0
       OR weight_kg IS NULL OR bmi IS NULL

    UNION ALL
    SELECT 'Invalid activity percentages', COUNT(*)
    FROM staging.daily_activity
    WHERE active_percentage NOT BETWEEN 0 AND 1
       OR sedentary_percentage NOT BETWEEN 0 AND 1
       OR recording_coverage NOT BETWEEN 0 AND 1

    UNION ALL
    SELECT 'Integration row count difference',
        ABS(
            (SELECT COUNT(*) FROM staging.daily_activity)
            -
            (SELECT COUNT(*) FROM staging.daily_wellness)
        )
)
SELECT
    test,
    issues,
    CASE
        WHEN issues = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM checks;

--Missing data and step consistency
SELECT
    COUNT(*) AS total_records,
    COUNT(sleep_hours) AS sleep_available,
    COUNT(hourly_total_steps) AS hourly_available,
    COUNT(daily_average_weight_kg) AS weight_available,
    COUNT(*) - COUNT(sleep_hours) AS missing_sleep,
    COUNT(*) - COUNT(hourly_total_steps) AS missing_hourly,
    COUNT(*) - COUNT(daily_average_weight_kg) AS missing_weight,

    COUNT(*) FILTER (
        WHERE step_consistency_status = 'Exact Match'
    ) AS exact_step_matches,

    COUNT(*) FILTER (
        WHERE step_consistency_status = 'Mismatch'
    ) AS step_mismatches

FROM staging.daily_wellness;
