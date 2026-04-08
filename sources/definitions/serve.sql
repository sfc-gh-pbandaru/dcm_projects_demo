-- =============================================================================
-- serve.sql
-- Defines Views for BI/consumption layer.
-- Demonstrates: DEFINE VIEW on top of dynamic tables, simple transformation,
--               and the SERVE layer pattern.
-- =============================================================================

-- ----------------------------------------------------------------------------
-- V_SALES_SUMMARY
-- Aggregated weekly revenue view for executive dashboards.
-- Reads from the DT_DAILY_SALES dynamic table.
-- ----------------------------------------------------------------------------
DEFINE VIEW DCM_DEMO_DB.SERVE.V_SALES_SUMMARY
AS
SELECT
    DATE_TRUNC('WEEK', SALE_DATE)       AS SALE_WEEK,
    CATEGORY,
    REGION,
    SUM(ORDER_COUNT)                    AS WEEKLY_ORDERS,
    SUM(UNITS_SOLD)                     AS WEEKLY_UNITS,
    SUM(REVENUE)                        AS WEEKLY_REVENUE,
    ROUND(AVG(AVG_ORDER_VALUE), 2)      AS AVG_ORDER_VALUE
FROM DCM_DEMO_DB.ANALYTICS.DT_DAILY_SALES
GROUP BY
    DATE_TRUNC('WEEK', SALE_DATE),
    CATEGORY,
    REGION
ORDER BY SALE_WEEK DESC, WEEKLY_REVENUE DESC;

-- ----------------------------------------------------------------------------
-- V_TOP_CUSTOMERS
-- Filters high-value customers (LTV > $1,000) for marketing use cases.
-- Reads from the DT_CUSTOMER_METRICS dynamic table.
-- ----------------------------------------------------------------------------
DEFINE VIEW DCM_DEMO_DB.SERVE.V_TOP_CUSTOMERS
AS
SELECT
    CUSTOMER_ID,
    FULL_NAME,
    REGION,
    TOTAL_ORDERS,
    LIFETIME_VALUE,
    AVG_ORDER_VALUE,
    LAST_ORDER_DATE,
    CUSTOMER_TENURE_DAYS
FROM DCM_DEMO_DB.ANALYTICS.DT_CUSTOMER_METRICS
WHERE LIFETIME_VALUE > 1000
ORDER BY LIFETIME_VALUE DESC;

-- ----------------------------------------------------------------------------
-- V_PRODUCT_PERFORMANCE
-- Revenue and volume by product category for product team reporting.
-- Directly sourced from raw orders for simplicity.
-- ----------------------------------------------------------------------------
DEFINE VIEW DCM_DEMO_DB.SERVE.V_PRODUCT_PERFORMANCE
AS
SELECT
    p.CATEGORY,
    p.PRODUCT_NAME,
    COUNT(DISTINCT o.ORDER_ID)          AS ORDER_COUNT,
    SUM(o.QUANTITY)                     AS TOTAL_UNITS_SOLD,
    SUM(o.TOTAL_AMOUNT)                 AS TOTAL_REVENUE,
    ROUND(AVG(o.UNIT_PRICE), 2)         AS AVG_SELLING_PRICE
FROM DCM_DEMO_DB.RAW.ORDERS o
JOIN DCM_DEMO_DB.RAW.PRODUCTS p
    ON o.PRODUCT_ID = p.PRODUCT_ID
WHERE o.STATUS = 'COMPLETED'
GROUP BY p.CATEGORY, p.PRODUCT_NAME
ORDER BY TOTAL_REVENUE DESC;
