-- psql script: run from the project root, connected to bellabeat_analytics.
-- CSV names below are assumed; match them to your actual exports before running.
-- CSV columns must match staging table order (02_create_staging_tables.sql).
-- For pgAdmin use Import/Export Data instead of the psql backslash commands.
-- Fresh staging tables only; do not run twice against populated tables.
\set ON_ERROR_STOP on
BEGIN;
DO $$
BEGIN
 IF current_database() <> 'bellabeat_analytics' THEN
   RAISE EXCEPTION 'Connect to bellabeat_analytics first';
 END IF;
 IF EXISTS (SELECT 1 FROM staging.dim_user UNION ALL SELECT 1 FROM staging.dim_date UNION ALL SELECT 1 FROM staging.dim_hour UNION ALL SELECT 1 FROM staging.daily_activity UNION ALL SELECT 1 FROM staging.daily_sleep UNION ALL SELECT 1 FROM staging.hourly_steps UNION ALL SELECT 1 FROM staging.weight_log UNION ALL SELECT 1 FROM staging.weight_user_summary UNION ALL SELECT 1 FROM staging.daily_wellness) THEN
   RAISE EXCEPTION 'Staging tables must be empty before import';
 END IF;
END $$;
\copy staging.dim_user FROM '02_Cleaned_Data/PostgreSQL_Import/Dim_User.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.dim_date FROM '02_Cleaned_Data/PostgreSQL_Import/Dim_Date.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.dim_hour FROM '02_Cleaned_Data/PostgreSQL_Import/Dim_Hour.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.daily_activity FROM '02_Cleaned_Data/PostgreSQL_Import/Daily_Activity.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.daily_sleep FROM '02_Cleaned_Data/PostgreSQL_Import/Daily_Sleep.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.hourly_steps FROM '02_Cleaned_Data/PostgreSQL_Import/Hourly_Steps.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.weight_log FROM '02_Cleaned_Data/PostgreSQL_Import/Weight_Log.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.weight_user_summary FROM '02_Cleaned_Data/PostgreSQL_Import/Weight_User_Summary.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\copy staging.daily_wellness FROM '02_Cleaned_Data/PostgreSQL_Import/Daily_Wellness.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
COMMIT;

-- Original post-import inspection queries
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

SELECT COUNT(*) AS total_records
FROM staging.weight_log;

SELECT COUNT(*) AS total_records
FROM staging.weight_user_summary;

SELECT COUNT(*) AS total_records
FROM staging.daily_wellness;
