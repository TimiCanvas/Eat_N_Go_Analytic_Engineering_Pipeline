USE WAREHOUSE WH_DBT_EATNGO;
USE DATABASE DB_EAT_N_GO;
USE SCHEMA WAREHOUSE;

-- Verifying warehouse tables
SELECT 'STORES' AS tbl, COUNT(*) FROM DB_EAT_N_GO.WAREHOUSE.DIM_STORE UNION ALL
SELECT 'PRODUCTS', COUNT(*) FROM DB_EAT_N_GO.WAREHOUSE.DIM_PRODUCT UNION ALL
SELECT 'CUSTOMERS', COUNT(*) FROM DB_EAT_N_GO.WAREHOUSE.DIM_CUSTOMER UNION ALL
SELECT 'CHANNELS', COUNT(*) FROM DB_EAT_N_GO.WAREHOUSE.DIM_CHANNEL UNION ALL
SELECT 'PAYMENTS', COUNT(*) FROM DB_EAT_N_GO.WAREHOUSE.DIM_PAYMENT_METHOD;

----------------------------------------------------------------------------------------------------------
USE WAREHOUSE WH_DBT_EATNGO;
USE DATABASE DB_EAT_N_GO;
USE SCHEMA STAGING;

-- (verifying stg_orders)
SELECT COUNT(*) AS order_count FROM DB_EAT_N_GO.WAREHOUSE.FACT_ORDERS; 

-- (verifying stg_order_items)
SELECT COUNT(*) AS item_count FROM DB_EAT_N_GO.WAREHOUSE.FACT_ORDER_ITEMS; 

-- checking an order to see if the surrogate keys and delivery SLA joined cleanly
SELECT 
    order_id, 
    store_key, 
    customer_key, 
    total_amount_ngn, 
    actual_delivery_minutes, 
    delivered_within_sla_flag 
FROM DB_EAT_N_GO.WAREHOUSE.FACT_ORDERS 
WHERE actual_delivery_minutes IS NOT NULL 
LIMIT 5;

-- ---------------------------------------------------
USE WAREHOUSE WH_DBT_EATNGO;
USE DATABASE DB_EAT_N_GO;
USE SCHEMA MARTS;

-- RECONCILIATION CHECKS
SELECT * FROM DB_EAT_N_GO.MARTS.MART_RECONCILIATION;