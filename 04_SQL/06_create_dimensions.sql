--Create and populate all three dimension tables

BEGIN;

-- 1. Create User Dimension

CREATE TABLE core.dim_user (
    id TEXT PRIMARY KEY,
    CHECK (TRIM(id) <> '')
);


-- 2. Create Date Dimension

CREATE TABLE core.dim_date (
    date DATE PRIMARY KEY,
    year INTEGER NOT NULL,
    month_number INTEGER NOT NULL
        CHECK (month_number BETWEEN 1 AND 12),
    month_name TEXT NOT NULL,
    day INTEGER NOT NULL
        CHECK (day BETWEEN 1 AND 31),
    weekday TEXT NOT NULL,
    weekday_number INTEGER NOT NULL
        CHECK (weekday_number BETWEEN 1 AND 7),
    day_type TEXT NOT NULL
        CHECK (day_type IN ('Weekday', 'Weekend')),
    month_start DATE NOT NULL
);


-- 3. Create Hour Dimension

CREATE TABLE core.dim_hour (
    hour INTEGER PRIMARY KEY
        CHECK (hour BETWEEN 0 AND 23),
    hour_label TEXT NOT NULL UNIQUE,
    time_of_day TEXT NOT NULL
        CHECK (time_of_day IN (
            'Night', 'Morning',
            'Afternoon', 'Evening'
        )),
    time_of_day_sort INTEGER NOT NULL
        CHECK (time_of_day_sort BETWEEN 1 AND 4)
);


-- 4. Populate Dimension Tables

INSERT INTO core.dim_user
SELECT * FROM staging.dim_user;

INSERT INTO core.dim_date
SELECT * FROM staging.dim_date;

INSERT INTO core.dim_hour
SELECT * FROM staging.dim_hour;

COMMIT;

--Verify all three dimension tables

SELECT 'dim_user' AS table_name,
       COUNT(*) AS total_rows
FROM core.dim_user

UNION ALL

SELECT 'dim_date', COUNT(*)
FROM core.dim_date

UNION ALL

SELECT 'dim_hour', COUNT(*)
FROM core.dim_hour;
