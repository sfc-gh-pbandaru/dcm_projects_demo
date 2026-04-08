-- =============================================================================
-- seed_products.sql
-- Inserts 15 sample products into DCM_DEMO_DB.RAW.PRODUCTS
-- Run AFTER deployment to populate demo data.
-- =============================================================================

INSERT INTO DCM_DEMO_DB.RAW.PRODUCTS
    (PRODUCT_ID, PRODUCT_NAME, CATEGORY, UNIT_PRICE, IS_ACTIVE)
VALUES
    (2001, 'Laptop Pro 15"',        'Electronics',   1299.99, TRUE),
    (2002, 'Wireless Headphones',   'Electronics',    149.99, TRUE),
    (2003, 'USB-C Hub 7-Port',      'Electronics',     49.99, TRUE),
    (2004, 'Mechanical Keyboard',   'Electronics',    129.99, TRUE),
    (2005, '4K Monitor 27"',        'Electronics',    449.99, TRUE),
    (2006, 'Office Chair Ergonomic','Furniture',      399.99, TRUE),
    (2007, 'Standing Desk 60"',     'Furniture',      599.99, TRUE),
    (2008, 'Bookshelf 5-Tier',      'Furniture',      149.99, TRUE),
    (2009, 'Whiteboard 48x36',      'Office Supplies', 89.99, TRUE),
    (2010, 'Notebook 5-Pack',       'Office Supplies', 24.99, TRUE),
    (2011, 'Premium Pen Set',       'Office Supplies', 34.99, TRUE),
    (2012, 'Wireless Mouse',        'Electronics',     39.99, TRUE),
    (2013, 'Webcam HD 1080p',       'Electronics',     79.99, TRUE),
    (2014, 'Desk Lamp LED',         'Furniture',       59.99, TRUE),
    (2015, 'Cable Organizer Kit',   'Office Supplies', 19.99, FALSE);
