# PostgreSQL reproduction guide

Run on a fresh database only. Existing working databases do not need to be rebuilt. No destructive reset is included.

1. Install PostgreSQL and ensure psql is available in your terminal. Open the project root (the folder containing 04_SQL and 02_Cleaned_Data).
2. Run `psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f 04_SQL/00_create_database.sql` once. If the database exists, skip this step; use a fresh empty database named bellabeat_analytics for reproduction.
3. Run scripts 01 and 02 in order using `psql -U postgres -d bellabeat_analytics -v ON_ERROR_STOP=1 -f 04_SQL/01_create_schemas.sql` (replace filename for each script).
4. Check the nine CSV filenames in 03 against your actual exports. Ensure UTF-8 comma-separated files with headers and column order matching 02. Empty unquoted fields represent NULL. Run 03 using the same psql command pattern from the project root. It uses client-side copy, not server-side paths. In pgAdmin instead import each CSV into its corresponding staging table using Import/Export Data, CSV, Header enabled, UTF-8, comma delimiter; then run the inspection SELECT statements from 03 separately. Do not use both import methods.
5. Run 04 and 05; inspect row counts and validation statuses before continuing. Expected rows: dim_user 35, dim_date 62, dim_hour 24, daily_activity 1373, daily_sleep 832, hourly_steps 46008, weight_log 98, weight_user_summary 13, daily_wellness 1373. Missing tracking observations and step mismatches are documented data limitations, not automatically import failures.
6. Run 06 through 15 in numerical order using the same psql command pattern. Inspect output and stop on errors. Scripts 06 and 07 create tables and are not intended for repeated execution on a populated database.
7. Connect Python and Power BI to bellabeat_analytics. Keep passwords outside version control.

## Metric convention
SQL scripts 14 and 15 calculate rolling seven-day steps as the mean of available daily means. Power BI uses the mean of individual activity records within the seven-day window. Unequal daily record counts can produce different results. Both definitions are retained intentionally.

## Verification status
Source reviewed; not executed against PostgreSQL in this environment. CSV filenames and column order must be confirmed against actual exports.
