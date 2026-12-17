-- Run once while connected to the postgres maintenance database.
-- Run outside a transaction. Skip CREATE DATABASE if it already exists.
CREATE DATABASE bellabeat_analytics;
-- Reconnect to bellabeat_analytics before running 01_create_schemas.sql.
-- In pgAdmin open a new Query Tool for bellabeat_analytics.
-- In psql use: \connect bellabeat_analytics
-- Run SELECT current_database(); after reconnecting to confirm the target.
