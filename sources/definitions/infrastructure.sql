-- =============================================================================
-- infrastructure.sql
-- Defines the compute warehouse and database schemas for the retail pipeline.
-- Demonstrates: DEFINE WAREHOUSE with Jinja templating for multi-env sizing.
-- =============================================================================

-- ----------------------------------------------------------------------------
-- WAREHOUSE
-- Named warehouse used by dynamic tables and tasks.
-- Note: Database roles cannot be granted warehouse access (account-level object).
-- ----------------------------------------------------------------------------
DEFINE WAREHOUSE DEMO_WH{{env_suffix}}
WITH
    WAREHOUSE_SIZE = '{{wh_size}}'
    AUTO_SUSPEND = 120
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Compute warehouse for retail analytics pipeline ({{env_suffix}} environment)';

-- ----------------------------------------------------------------------------
-- SCHEMAS
-- Four-layer architecture: RAW → ANALYTICS → SERVE, plus PIPELINE for tasks.
-- Note: DCM cannot define its own parent database (DCM_DEMO_DB).
--       Run setup/01_setup_prerequisites.sql first to create DCM_DEMO_DB.
-- ----------------------------------------------------------------------------
DEFINE SCHEMA DCM_DEMO_DB.RAW
    COMMENT = 'Landing zone for raw ingested data';

DEFINE SCHEMA DCM_DEMO_DB.ANALYTICS
    COMMENT = 'Intermediate transformations via Dynamic Tables';

DEFINE SCHEMA DCM_DEMO_DB.SERVE
    COMMENT = 'Consumption layer - views exposed to BI tools';

DEFINE SCHEMA DCM_DEMO_DB.PIPELINE
    COMMENT = 'Task DAG orchestration objects';

DEFINE SCHEMA DCM_DEMO_DB.PROJECTS
    COMMENT = 'DCM project registry';
