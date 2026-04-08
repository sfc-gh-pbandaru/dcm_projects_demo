-- =============================================================================
-- seed_customers.sql
-- Inserts 20 sample customers into DCM_DEMO_DB.RAW.CUSTOMERS
-- Run AFTER deployment to populate demo data.
-- =============================================================================

INSERT INTO DCM_DEMO_DB.RAW.CUSTOMERS
    (CUSTOMER_ID, FULL_NAME, EMAIL, REGION, COUNTRY, SIGNUP_DATE, IS_ACTIVE)
VALUES
    (1001, 'Alice Johnson',    'alice.johnson@example.com',   'Northeast', 'US', '2022-01-15', TRUE),
    (1002, 'Bob Martinez',     'bob.martinez@example.com',    'Southeast', 'US', '2022-03-22', TRUE),
    (1003, 'Carol White',      'carol.white@example.com',     'West',      'US', '2022-05-10', TRUE),
    (1004, 'David Kim',        'david.kim@example.com',       'Midwest',   'US', '2022-07-04', TRUE),
    (1005, 'Eva Chen',         'eva.chen@example.com',        'West',      'US', '2022-08-18', TRUE),
    (1006, 'Frank Torres',     'frank.torres@example.com',    'Southwest', 'US', '2022-09-01', TRUE),
    (1007, 'Grace Lee',        'grace.lee@example.com',       'Northeast', 'US', '2022-10-12', FALSE),
    (1008, 'Henry Brown',      'henry.brown@example.com',     'Southeast', 'US', '2022-11-05', TRUE),
    (1009, 'Isabella Davis',   'isabella.davis@example.com',  'Midwest',   'US', '2023-01-20', TRUE),
    (1010, 'James Wilson',     'james.wilson@example.com',    'West',      'US', '2023-02-14', TRUE),
    (1011, 'Karen Taylor',     'karen.taylor@example.com',    'Northeast', 'US', '2023-03-08', TRUE),
    (1012, 'Leo Anderson',     'leo.anderson@example.com',    'Southwest', 'US', '2023-04-25', TRUE),
    (1013, 'Maria Thomas',     'maria.thomas@example.com',    'Southeast', 'US', '2023-05-17', TRUE),
    (1014, 'Nathan Jackson',   'nathan.jackson@example.com',  'Midwest',   'US', '2023-06-30', FALSE),
    (1015, 'Olivia Harris',    'olivia.harris@example.com',   'West',      'US', '2023-07-22', TRUE),
    (1016, 'Paul Martin',      'paul.martin@example.com',     'Northeast', 'US', '2023-08-09', TRUE),
    (1017, 'Quinn Thompson',   'quinn.thompson@example.com',  'Southeast', 'US', '2023-09-14', TRUE),
    (1018, 'Rachel Garcia',    'rachel.garcia@example.com',   'Southwest', 'US', '2023-10-01', TRUE),
    (1019, 'Samuel Martinez',  'samuel.martinez@example.com', 'Midwest',   'US', '2023-11-18', TRUE),
    (1020, 'Tanya Robinson',   'tanya.robinson@example.com',  'West',      'US', '2023-12-05', TRUE);
