-- =============================================================================
-- 01_setup_prerequisites.sql
-- Creates the parent database and a minimal staging schema needed before
-- the DCM project can be registered.
--
-- IMPORTANT: DCM cannot define its own parent database. This script must
-- be run manually BEFORE `02_create_dcm_project.sh`.
--
-- Run as: SYSADMIN or ACCOUNTADMIN
-- =============================================================================

USE ROLE SYSADMIN;

-- Parent database for the entire demo
CREATE DATABASE IF NOT EXISTS DCM_DEMO_DB
    COMMENT = 'Database for DCM Retail Pipeline demo';

-- Project registry schema (holds DCM project object)
CREATE SCHEMA IF NOT EXISTS DCM_DEMO_DB.PROJECTS
    COMMENT = 'DCM project registry';

-- Staging schema used by the Task DAG seed data flow
CREATE SCHEMA IF NOT EXISTS DCM_DEMO_DB.RAW
    COMMENT = 'RAW schema pre-created for prerequisites';

-- Staging tables referenced by Task DAG (not managed by DCM)
CREATE TABLE IF NOT EXISTS DCM_DEMO_DB.RAW.CUSTOMERS_STAGING LIKE DCM_DEMO_DB.RAW.CUSTOMERS;
CREATE TABLE IF NOT EXISTS DCM_DEMO_DB.RAW.ORDERS_STAGING    LIKE DCM_DEMO_DB.RAW.ORDERS;

-- Pipeline log table used by the task DAG
CREATE TABLE IF NOT EXISTS DCM_DEMO_DB.RAW.PIPELINE_LOG (
    LOG_ID       NUMBER AUTOINCREMENT PRIMARY KEY,
    RUN_DATE     DATE,
    STEP         VARCHAR(100),
    STATUS       VARCHAR(50),
    STARTED_AT   TIMESTAMP_NTZ,
    COMPLETED_AT TIMESTAMP_NTZ
);

SELECT 'Prerequisites created successfully.' AS STATUS;
