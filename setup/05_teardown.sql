-- =============================================================================
-- 05_teardown.sql
-- Cleans up ALL demo objects from Snowflake.
-- WARNING: This drops DCM_DEMO_DB entirely. Use with caution.
--
-- Run as: SYSADMIN or ACCOUNTADMIN
-- =============================================================================

USE ROLE SYSADMIN;

-- Drop DCM projects first (before dropping the parent database)
DROP DCM PROJECT IF EXISTS DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE_DEV;
DROP DCM PROJECT IF EXISTS DCM_DEMO_DB.PROJECTS.RETAIL_PIPELINE;

-- Drop warehouses
DROP WAREHOUSE IF EXISTS DEMO_WH_DEV;
DROP WAREHOUSE IF EXISTS DEMO_WH;

-- Drop the parent database (cascades all schemas, tables, views, tasks, etc.)
DROP DATABASE IF EXISTS DCM_DEMO_DB;

SELECT 'Demo teardown complete.' AS STATUS;
