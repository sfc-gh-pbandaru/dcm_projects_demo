-- =============================================================================
-- analytics.sql
-- Defines Dynamic Tables for pipeline transformations.
-- Demonstrates: DEFINE DYNAMIC TABLE with TARGET_LAG, INITIALIZE, chained DTs,
--               and the declarative pipeline pattern (RAW → ANALYTICS → SERVE).
-- =============================================================================

-- ----------------------------------------------------------------------------
-- DT_DAILY_SALES
-- Aggregates orders by day and product category.
-- Refreshes on a fixed cadence controlled by {{dt_lag}} Jinja variable.
-- Source tables have CHANGE_TRACKING = TRUE for incremental refresh.
-- ----------------------------------------------------------------------------
DEFINE DYNAMIC TABLE DCM_DEMO_DB.ANALYTICS.DT_DAILY_SALES
WAREHOUSE = DEMO_WH{{env_suffix}}
TARGET_LAG = '{{dt_lag}}'
INITIALIZE = 'ON_CREATE'
REFRESH_MODE = 'AUTO'
COMMENT = 'Daily sales aggregated by category and region'
AS
SELECT
    DATE_TRUNC('DAY', o.ORDER_DATE)     AS SALE_DATE,
    p.CATEGORY                          AS CATEGORY,
    o.REGION                            AS REGION,
    COUNT(DISTINCT o.ORDER_ID)          AS ORDER_COUNT,
    SUM(o.QUANTITY)                     AS UNITS_SOLD,
    SUM(o.TOTAL_AMOUNT)                 AS REVENUE,
    AVG(o.TOTAL_AMOUNT)                 AS AVG_ORDER_VALUE
FROM DCM_DEMO_DB.RAW.ORDERS o
JOIN DCM_DEMO_DB.RAW.PRODUCTS p
    ON o.PRODUCT_ID = p.PRODUCT_ID
WHERE o.STATUS != 'CANCELLED'
GROUP BY
    DATE_TRUNC('DAY', o.ORDER_DATE),
    p.CATEGORY,
    o.REGION;

-- ----------------------------------------------------------------------------
-- DT_CUSTOMER_METRICS
-- Computes per-customer lifetime value metrics.
-- Uses DOWNSTREAM lag so it only refreshes when a consumer queries it,
-- chaining from DT_DAILY_SALES for dependency demonstration.
-- ----------------------------------------------------------------------------
DEFINE DYNAMIC TABLE DCM_DEMO_DB.ANALYTICS.DT_CUSTOMER_METRICS
WAREHOUSE = DEMO_WH{{env_suffix}}
TARGET_LAG = 'DOWNSTREAM'
INITIALIZE = 'ON_CREATE'
REFRESH_MODE = 'AUTO'
COMMENT = 'Customer-level spend and order metrics for LTV analysis'
AS
SELECT
    c.CUSTOMER_ID,
    c.FULL_NAME,
    c.REGION,
    COUNT(DISTINCT o.ORDER_ID)          AS TOTAL_ORDERS,
    SUM(o.TOTAL_AMOUNT)                 AS LIFETIME_VALUE,
    AVG(o.TOTAL_AMOUNT)                 AS AVG_ORDER_VALUE,
    MIN(o.ORDER_DATE)                   AS FIRST_ORDER_DATE,
    MAX(o.ORDER_DATE)                   AS LAST_ORDER_DATE,
    DATEDIFF('day',
        MIN(o.ORDER_DATE),
        MAX(o.ORDER_DATE))              AS CUSTOMER_TENURE_DAYS
FROM DCM_DEMO_DB.RAW.CUSTOMERS c
LEFT JOIN DCM_DEMO_DB.RAW.ORDERS o
    ON c.CUSTOMER_ID = o.CUSTOMER_ID
   AND o.STATUS != 'CANCELLED'
GROUP BY
    c.CUSTOMER_ID,
    c.FULL_NAME,
    c.REGION;
