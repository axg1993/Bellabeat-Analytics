WITH import_validation AS (

    SELECT 'dim_user' AS table_name,
           COUNT(*) AS actual_rows,
           35 AS expected_rows
    FROM staging.dim_user

    UNION ALL

    SELECT 'dim_date', COUNT(*), 62
    FROM staging.dim_date

    UNION ALL

    SELECT 'dim_hour', COUNT(*), 24
    FROM staging.dim_hour

    UNION ALL

    SELECT 'daily_activity', COUNT(*), 1373
    FROM staging.daily_activity

    UNION ALL

    SELECT 'daily_sleep', COUNT(*), 832
    FROM staging.daily_sleep

    UNION ALL

    SELECT 'hourly_steps', COUNT(*), 46008
    FROM staging.hourly_steps

    UNION ALL

    SELECT 'weight_log', COUNT(*), 98
    FROM staging.weight_log

    UNION ALL

    SELECT 'weight_user_summary', COUNT(*), 13
    FROM staging.weight_user_summary

    UNION ALL

    SELECT 'daily_wellness', COUNT(*), 1373
    FROM staging.daily_wellness

)

SELECT
    table_name,
    actual_rows,
    expected_rows,
    actual_rows - expected_rows AS difference,

    CASE
        WHEN actual_rows = expected_rows
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM import_validation
ORDER BY table_name;