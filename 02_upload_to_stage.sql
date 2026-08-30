-- all these commands were ran on SNOWSQL using the CLI
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/customers.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/deliveries.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/products.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/order_items.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/orders.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
PUT 'file://C:/Users/adeye/Downloads/ENG_BI Engineer Case_Study/stores.json' @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;


LIST @DB_EAT_N_GO.RAW.S3_INGESTION_STAGE;
---------------------------------------------------------------------------------------------------------------------
USE WAREHOUSE WH_DBT_EATNGO;
USE DATABASE DB_EAT_N_GO;
USE SCHEMA WAREHOUSE;


-- this copies the JSON data loaded in the stage area into the raw layer
COPY INTO JSON_STORES FROM @S3_INGESTION_STAGE/stores.json FILE_FORMAT = (TYPE = 'JSON');
COPY INTO JSON_PRODUCTS FROM @S3_INGESTION_STAGE/products.json FILE_FORMAT = (TYPE = 'JSON');
COPY INTO JSON_CUSTOMERS FROM @S3_INGESTION_STAGE/customers.json FILE_FORMAT = (TYPE = 'JSON');
COPY INTO JSON_ORDERS FROM @S3_INGESTION_STAGE/orders.json FILE_FORMAT = (TYPE = 'JSON');
COPY INTO JSON_ORDER_ITEMS FROM @S3_INGESTION_STAGE/order_items.json FILE_FORMAT = (TYPE = 'JSON');
COPY INTO JSON_DELIVERIES FROM @S3_INGESTION_STAGE/deliveries.json FILE_FORMAT = (TYPE = 'JSON');

-- verifying the JSON loaded into the tables
SELECT 'STORES' AS tbl, COUNT(*) FROM JSON_STORES UNION ALL
SELECT 'PRODUCTS', COUNT(*) FROM JSON_PRODUCTS UNION ALL
SELECT 'CUSTOMERS', COUNT(*) FROM JSON_CUSTOMERS UNION ALL
SELECT 'ORDERS', COUNT(*) FROM JSON_ORDERS UNION ALL
SELECT 'ITEMS', COUNT(*) FROM JSON_ORDER_ITEMS UNION ALL
SELECT 'DELIVERIES', COUNT(*) FROM JSON_DELIVERIES;

--after flattening the table in the staging layer on dbt;
-- Verification Query
SELECT 'STORES' AS tbl, COUNT(*) AS cnt FROM DB_EAT_N_GO.STAGING.STG_STORES UNION ALL
SELECT 'PRODUCTS', COUNT(*) FROM DB_EAT_N_GO.STAGING.STG_PRODUCTS UNION ALL
SELECT 'CUSTOMERS', COUNT(*) FROM DB_EAT_N_GO.STAGING.STG_CUSTOMERS;

-- Second verification Query
SELECT 'ORDERS' AS tbl, COUNT(*) AS cnt FROM DB_EAT_N_GO.STAGING.STG_ORDERS UNION ALL
SELECT 'ORDER_ITEMS', COUNT(*) FROM DB_EAT_N_GO.STAGING.STG_ORDER_ITEMS UNION ALL
SELECT 'DELIVERIES', COUNT(*) FROM DB_EAT_N_GO.STAGING.STG_DELIVERIES;