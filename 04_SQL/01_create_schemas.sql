SELECT current_database();


CREATE SCHEMA IF NOT EXISTS staging;

CREATE SCHEMA IF NOT EXISTS core;

CREATE SCHEMA IF NOT EXISTS analytics;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN (
    'staging',
    'core',
    'analytics'
)
ORDER BY schema_name;