-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 01_drop_schema.sql
-- Purpose      : DDL (DROP) - Cleanly drop all views and 12 tables in reverse
--                foreign-key dependency order so the schema can be rebuilt
--                from scratch without ORA-02449 parent-key errors.
-- Run As       : RO_TRADING (sqlplus ro_trading/rotrading123@localhost:1521/xe)
-- =============================================================================


-- === Dropping Reporting Views (if any) ===
DECLARE
    PROCEDURE drop_view_if_exists(p_name VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE 'DROP VIEW ' || p_name;
        DBMS_OUTPUT.PUT_LINE('Dropped view  : ' || p_name);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE != -942 THEN RAISE; END IF;
    END;
BEGIN
    drop_view_if_exists('VW_TRIP_CASH_FLOAT');
    drop_view_if_exists('VW_TANK_FILL_STATUS');
    drop_view_if_exists('VW_INVOICE_SUMMARY');
    drop_view_if_exists('VW_VOUCHER_SUMMARY');
END;
/

-- === Dropping All 12 Tables in Reverse Foreign-Key Dependency Order ===
DECLARE
    PROCEDURE drop_table_if_exists(p_name VARCHAR2) IS
    BEGIN
        EXECUTE IMMEDIATE 'DROP TABLE ' || p_name || ' CASCADE CONSTRAINTS PURGE';
        DBMS_OUTPUT.PUT_LINE('Dropped table : ' || p_name);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE != -942 THEN RAISE; END IF;
    END;
BEGIN
    -- 1. Outbound Sales children first
    drop_table_if_exists('SALES_ITEM');
    drop_table_if_exists('SALES_INVOICE');

    -- 2. Inbound Collection children next
    drop_table_if_exists('VOUCHER_ITEM');
    drop_table_if_exists('COLLECTION_VOUCHER');
    drop_table_if_exists('COLLECTION_REQUEST');

    -- 3. Staff and Fleet child
    drop_table_if_exists('COLLECTION_TRIP');

    -- 4. Inventory child before parent
    drop_table_if_exists('STORAGE_TANK');
    drop_table_if_exists('OIL_GRADE');

    -- 5. Independent master / parent tables last
    drop_table_if_exists('BUYER');
    drop_table_if_exists('WORKSHOP');
    drop_table_if_exists('LORRY');
    drop_table_if_exists('STAFF');
END;
/

-- === Verifying Schema Is Clean ===
SELECT object_type, object_name
FROM   user_objects
ORDER BY object_type, object_name;
