-- =============================================================================
-- tasks.sql
-- Defines a Task DAG for nightly ETL orchestration.
-- Demonstrates: DEFINE TASK with root + child pattern, SCHEDULE, AFTER,
--               serverless compute, and BEGIN...END bodies.
-- Note: DCM auto-suspends/resumes the task graph during every deployment.
-- =============================================================================

-- ----------------------------------------------------------------------------
-- TSK_NIGHTLY_ROOT  (Root Task)
-- Fires at 02:00 UTC nightly and kicks off the ETL pipeline.
-- Root tasks require SCHEDULE; child tasks use AFTER instead.
-- ----------------------------------------------------------------------------
DEFINE TASK DCM_DEMO_DB.PIPELINE.TSK_NIGHTLY_ROOT
USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
SCHEDULE = 'USING CRON 0 2 * * * UTC'
COMMENT = 'Root task: nightly retail ETL pipeline trigger at 02:00 UTC'
AS
BEGIN
    -- Log pipeline start
    INSERT INTO DCM_DEMO_DB.RAW.PIPELINE_LOG (RUN_DATE, STEP, STATUS, STARTED_AT)
    VALUES (CURRENT_DATE, 'NIGHTLY_ROOT', 'STARTED', CURRENT_TIMESTAMP());
END;

-- ----------------------------------------------------------------------------
-- TSK_LOAD_CUSTOMERS  (Child Task)
-- Runs after the root task. Simulates loading incremental customer records.
-- ----------------------------------------------------------------------------
DEFINE TASK DCM_DEMO_DB.PIPELINE.TSK_LOAD_CUSTOMERS
WAREHOUSE = DEMO_WH{{env_suffix}}
AFTER DCM_DEMO_DB.PIPELINE.TSK_NIGHTLY_ROOT
COMMENT = 'Loads incremental customer records from staging into RAW.CUSTOMERS'
AS
BEGIN
    -- Simulate customer upsert from a staging source
    MERGE INTO DCM_DEMO_DB.RAW.CUSTOMERS AS target
    USING (
        SELECT CUSTOMER_ID, FULL_NAME, EMAIL, REGION, COUNTRY, SIGNUP_DATE, IS_ACTIVE
        FROM DCM_DEMO_DB.RAW.CUSTOMERS_STAGING
        WHERE LOADED_AT >= CURRENT_DATE - INTERVAL '1 DAY'
    ) AS source
    ON target.CUSTOMER_ID = source.CUSTOMER_ID
    WHEN MATCHED THEN UPDATE SET
        target.FULL_NAME    = source.FULL_NAME,
        target.EMAIL        = source.EMAIL,
        target.IS_ACTIVE    = source.IS_ACTIVE,
        target.LOADED_AT    = CURRENT_TIMESTAMP()
    WHEN NOT MATCHED THEN INSERT (
        CUSTOMER_ID, FULL_NAME, EMAIL, REGION, COUNTRY, SIGNUP_DATE, IS_ACTIVE, LOADED_AT
    ) VALUES (
        source.CUSTOMER_ID, source.FULL_NAME, source.EMAIL,
        source.REGION, source.COUNTRY, source.SIGNUP_DATE,
        source.IS_ACTIVE, CURRENT_TIMESTAMP()
    );
END;

-- ----------------------------------------------------------------------------
-- TSK_LOAD_ORDERS  (Child Task)
-- Runs after root task in parallel with TSK_LOAD_CUSTOMERS.
-- Loads new orders from staging.
-- ----------------------------------------------------------------------------
DEFINE TASK DCM_DEMO_DB.PIPELINE.TSK_LOAD_ORDERS
WAREHOUSE = DEMO_WH{{env_suffix}}
AFTER DCM_DEMO_DB.PIPELINE.TSK_NIGHTLY_ROOT
COMMENT = 'Loads incremental order records from staging into RAW.ORDERS'
AS
BEGIN
    INSERT INTO DCM_DEMO_DB.RAW.ORDERS (
        ORDER_ID, CUSTOMER_ID, PRODUCT_ID, ORDER_DATE,
        QUANTITY, UNIT_PRICE, TOTAL_AMOUNT, STATUS, REGION, LOADED_AT
    )
    SELECT
        ORDER_ID, CUSTOMER_ID, PRODUCT_ID, ORDER_DATE,
        QUANTITY, UNIT_PRICE, TOTAL_AMOUNT, STATUS, REGION,
        CURRENT_TIMESTAMP()
    FROM DCM_DEMO_DB.RAW.ORDERS_STAGING
    WHERE ORDER_DATE >= CURRENT_DATE - INTERVAL '1 DAY'
      AND ORDER_ID NOT IN (SELECT ORDER_ID FROM DCM_DEMO_DB.RAW.ORDERS);
END;

-- ----------------------------------------------------------------------------
-- TSK_PIPELINE_COMPLETE  (Finalizer Task)
-- Runs only after BOTH child tasks complete — fan-in pattern.
-- Logs successful pipeline completion.
-- ----------------------------------------------------------------------------
DEFINE TASK DCM_DEMO_DB.PIPELINE.TSK_PIPELINE_COMPLETE
USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
AFTER DCM_DEMO_DB.PIPELINE.TSK_LOAD_CUSTOMERS,
      DCM_DEMO_DB.PIPELINE.TSK_LOAD_ORDERS
COMMENT = 'Finalizer: runs after both load tasks complete, logs success'
AS
BEGIN
    UPDATE DCM_DEMO_DB.RAW.PIPELINE_LOG
    SET STATUS = 'COMPLETED', COMPLETED_AT = CURRENT_TIMESTAMP()
    WHERE RUN_DATE = CURRENT_DATE
      AND STEP = 'NIGHTLY_ROOT'
      AND STATUS = 'STARTED';
END;
