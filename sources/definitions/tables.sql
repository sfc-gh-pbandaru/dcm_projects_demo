-- =============================================================================
-- tables.sql
-- Defines raw source tables in the RAW schema.
-- Demonstrates: DEFINE TABLE with CHANGE_TRACKING for incremental DT refresh,
--               column types, defaults, comments, and retention settings.
-- =============================================================================

-- ----------------------------------------------------------------------------
-- CUSTOMERS
-- Master customer reference table. CHANGE_TRACKING enables dynamic tables
-- downstream to perform incremental refreshes.
-- ----------------------------------------------------------------------------
DEFINE TABLE DCM_DEMO_DB.RAW.CUSTOMERS (
    CUSTOMER_ID     NUMBER          NOT NULL,
    FULL_NAME       VARCHAR(200)    NOT NULL,
    EMAIL           VARCHAR(300),
    REGION          VARCHAR(50),
    COUNTRY         VARCHAR(100)    DEFAULT 'US',
    SIGNUP_DATE     DATE,
    IS_ACTIVE       BOOLEAN         DEFAULT TRUE,
    LOADED_AT       TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
CHANGE_TRACKING = TRUE
DATA_RETENTION_TIME_IN_DAYS = {{retention_days}}
COMMENT = 'Raw customer master data loaded from CRM';

-- ----------------------------------------------------------------------------
-- PRODUCTS
-- Product catalog. Used as a dimension in order aggregations.
-- ----------------------------------------------------------------------------
DEFINE TABLE DCM_DEMO_DB.RAW.PRODUCTS (
    PRODUCT_ID      NUMBER          NOT NULL,
    PRODUCT_NAME    VARCHAR(300)    NOT NULL,
    CATEGORY        VARCHAR(100),
    UNIT_PRICE      NUMBER(10,2),
    IS_ACTIVE       BOOLEAN         DEFAULT TRUE,
    CREATED_AT      TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
CHANGE_TRACKING = TRUE
DATA_RETENTION_TIME_IN_DAYS = {{retention_days}}
COMMENT = 'Product catalog from ERP system';

-- ----------------------------------------------------------------------------
-- ORDERS
-- Fact table for individual order transactions. This is the primary source
-- for the dynamic table pipeline.
-- ----------------------------------------------------------------------------
DEFINE TABLE DCM_DEMO_DB.RAW.ORDERS (
    ORDER_ID        NUMBER          NOT NULL,
    CUSTOMER_ID     NUMBER          NOT NULL,
    PRODUCT_ID      NUMBER          NOT NULL,
    ORDER_DATE      DATE            NOT NULL,
    QUANTITY        NUMBER          DEFAULT 1,
    UNIT_PRICE      NUMBER(10,2),
    TOTAL_AMOUNT    NUMBER(12,2),
    STATUS          VARCHAR(20)     DEFAULT 'PENDING',
    REGION          VARCHAR(50),
    LOADED_AT       TIMESTAMP_NTZ   DEFAULT CURRENT_TIMESTAMP()
)
CHANGE_TRACKING = TRUE
DATA_RETENTION_TIME_IN_DAYS = {{retention_days}}
COMMENT = 'Raw order transactions from POS system';
