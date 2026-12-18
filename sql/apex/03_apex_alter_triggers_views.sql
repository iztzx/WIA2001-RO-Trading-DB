-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 03_alter_and_triggers.sql
-- Purpose      : (1) DDL (ALTER TABLE) examples and foreign-key / business indexes
--                (2) Oracle 11g Triggers enforcing cross-table business rules
--                    from Section 2 (BR1-BR22) and Section 5.4 that cannot be
--                    expressed with single-table CHECK constraints.
--                (3) Reusable SQL Views for derived calculations (Section 5.4).
-- Run As       : RO_TRADING
-- =============================================================================


-- =============================================================================
-- PART A : DDL (ALTER TABLE) STATEMENTS and INDEXES
-- =============================================================================

-- A1. ALTER TABLE ADD CONSTRAINT: prevent a staff member supervising themselves
ALTER TABLE STAFF
    ADD CONSTRAINT ck_staff_no_self_sup
    CHECK (Supervisor_ID IS NULL OR Supervisor_ID <> Staff_ID);

-- A2. ALTER TABLE ADD / MODIFY / DROP COLUMN demonstration (keeps final 3NF schema intact)
ALTER TABLE WORKSHOP ADD (Workshop_Notes VARCHAR2(100));
ALTER TABLE WORKSHOP MODIFY (Workshop_Notes VARCHAR2(200));
ALTER TABLE WORKSHOP DROP COLUMN Workshop_Notes;

-- A3. Function-based Unique Index enforcing BR1: at most ONE Operations Manager
CREATE UNIQUE INDEX uq_staff_single_manager
    ON STAFF (CASE WHEN Role = 'Manager' THEN 'M' END);

-- A4. Foreign-key and search indexes for common queries (Section 4.2 and 4.3)
CREATE INDEX idx_trip_driver     ON COLLECTION_TRIP (Driver_ID);
CREATE INDEX idx_trip_lorry      ON COLLECTION_TRIP (Lorry_ID);
CREATE INDEX idx_req_workshop    ON COLLECTION_REQUEST (Workshop_ID);
CREATE INDEX idx_req_trip        ON COLLECTION_REQUEST (Trip_ID);
CREATE INDEX idx_tank_grade      ON STORAGE_TANK (Grade_ID);
CREATE INDEX idx_inv_buyer       ON SALES_INVOICE (Buyer_ID);

-- =============================================================================
-- PART B : CROSS-TABLE BUSINESS RULE TRIGGERS (ORACLE 11g PL/SQL)
-- =============================================================================

-- -----------------------------------------------------------------------------
-- TRIGGER 1 (BR4): Validate Driver Role, GDL Licence Validity and Lorry Status
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_trip_validate
BEFORE INSERT OR UPDATE OF Driver_ID, Lorry_ID, Trip_Date, Trip_Status
ON COLLECTION_TRIP
FOR EACH ROW
DECLARE
    v_role       STAFF.Role%TYPE;
    v_gdl_expiry STAFF.GDL_Expiry_Date%TYPE;
    v_lorry_stat LORRY.Lorry_Status%TYPE;
BEGIN
    -- Verify staff is a Driver with a valid GDL on the trip date
    SELECT Role, GDL_Expiry_Date
    INTO   v_role, v_gdl_expiry
    FROM   STAFF
    WHERE  Staff_ID = :NEW.Driver_ID;

    IF v_role <> 'Driver' THEN
        RAISE_APPLICATION_ERROR(-20001,
            'BR4 Violation: Staff ' || :NEW.Driver_ID || ' has role ' || v_role || ' (must be Driver).');
    END IF;

    IF v_gdl_expiry < TRUNC(:NEW.Trip_Date) THEN
        RAISE_APPLICATION_ERROR(-20002,
            'BR4 Violation: Driver ' || :NEW.Driver_ID || ' GDL expired on ' ||
            TO_CHAR(v_gdl_expiry, 'YYYY-MM-DD') || ' (before trip date).');
    END IF;

    -- Verify lorry availability on dispatch (new trip or lorry reassignment)
    IF INSERTING OR (:NEW.Lorry_ID <> :OLD.Lorry_ID) THEN
        SELECT Lorry_Status
        INTO   v_lorry_stat
        FROM   LORRY
        WHERE  Lorry_ID = :NEW.Lorry_ID;

        IF v_lorry_stat = 'Maintenance' THEN
            RAISE_APPLICATION_ERROR(-20003,
                'BR4 Violation: Lorry ' || :NEW.Lorry_ID || ' is in Maintenance and cannot be dispatched.');
        END IF;

        IF :NEW.Trip_Status IN ('Scheduled', 'In Progress') AND v_lorry_stat <> 'Available' THEN
            RAISE_APPLICATION_ERROR(-20004,
                'BR4 Violation: Lorry ' || :NEW.Lorry_ID || ' is currently ' || v_lorry_stat || ' (must be Available).');
        END IF;
    END IF;
END;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 2 (BR6 and BR17): Add Unloaded Oil to Storage Tanks When Trip Completes
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_trip_complete_unload
AFTER UPDATE OF Trip_Status
ON COLLECTION_TRIP
FOR EACH ROW
WHEN (OLD.Trip_Status <> 'Completed' AND NEW.Trip_Status = 'Completed')
BEGIN
    FOR rec IN (
        SELECT vi.Tank_ID, SUM(vi.Volume_Liters) AS total_liters
        FROM   COLLECTION_REQUEST cr
               JOIN COLLECTION_VOUCHER cv ON cv.Request_ID = cr.Request_ID
               JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
        WHERE  cr.Trip_ID = :NEW.Trip_ID
        GROUP BY vi.Tank_ID
    ) LOOP
        -- ck_tank_vol_range automatically rejects if Current_Volume > Max_Capacity
        UPDATE STORAGE_TANK
        SET    Current_Volume = Current_Volume + rec.total_liters
        WHERE  Tank_ID = rec.Tank_ID;
    END LOOP;
END;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 3 (BR8 and Section 5.4): Only Admin Staff May Log Collection Requests
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_req_admin_check
BEFORE INSERT OR UPDATE OF Logged_By
ON COLLECTION_REQUEST
FOR EACH ROW
DECLARE
    v_role STAFF.Role%TYPE;
BEGIN
    SELECT Role
    INTO   v_role
    FROM   STAFF
    WHERE  Staff_ID = :NEW.Logged_By;

    IF v_role <> 'Admin' THEN
        RAISE_APPLICATION_ERROR(-20005,
            'BR8 Violation: Staff ' || :NEW.Logged_By || ' has role ' || v_role || ' (must be Admin).');
    END IF;
END;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 4 (BR10): Only Assigned Requests Generate Vouchers -> Marks Completed
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_vch_req_sync
BEFORE INSERT
ON COLLECTION_VOUCHER
FOR EACH ROW
DECLARE
    v_req_status COLLECTION_REQUEST.Request_Status%TYPE;
BEGIN
    SELECT Request_Status
    INTO   v_req_status
    FROM   COLLECTION_REQUEST
    WHERE  Request_ID = :NEW.Request_ID;

    IF v_req_status <> 'Assigned' THEN
        RAISE_APPLICATION_ERROR(-20006,
            'BR10 Violation: Request ' || :NEW.Request_ID || ' is ' || v_req_status ||
            ' (must be Assigned before issuing a voucher).');
    END IF;

    UPDATE COLLECTION_REQUEST
    SET    Request_Status = 'Completed'
    WHERE  Request_ID = :NEW.Request_ID;
END;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 5 (BR13 and BR16): Compound Trigger on VOUCHER_ITEM
--   - BEFORE EACH ROW : Verify destination tank holds the SAME Grade_ID (BR16)
--   - AFTER STATEMENT : Verify total Cash payouts on trip <= Cash_Float_Given (BR13)
--     (Uses Oracle 11g Compound Trigger to avoid ORA-04091 mutating table error)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_vi_grade_and_float
FOR INSERT OR UPDATE ON VOUCHER_ITEM
COMPOUND TRIGGER

    TYPE t_vch_list IS TABLE OF VARCHAR2(10) INDEX BY PLS_INTEGER;
    g_vouchers t_vch_list;
    g_idx      PLS_INTEGER := 0;

    BEFORE EACH ROW IS
        v_tank_grade STORAGE_TANK.Grade_ID%TYPE;
    BEGIN
        SELECT Grade_ID
        INTO   v_tank_grade
        FROM   STORAGE_TANK
        WHERE  Tank_ID = :NEW.Tank_ID;

        IF v_tank_grade <> :NEW.Grade_ID THEN
            RAISE_APPLICATION_ERROR(-20007,
                'BR16 Violation: Tank ' || :NEW.Tank_ID || ' holds grade ' || v_tank_grade ||
                ', cannot receive grade ' || :NEW.Grade_ID || '.');
        END IF;

        g_idx := g_idx + 1;
        g_vouchers(g_idx) := :NEW.Voucher_ID;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        v_trip_id    COLLECTION_TRIP.Trip_ID%TYPE;
        v_method     COLLECTION_VOUCHER.Payment_Method%TYPE;
        v_float      COLLECTION_TRIP.Cash_Float_Given%TYPE;
        v_cash_spent NUMBER(12,2);
    BEGIN
        FOR i IN 1 .. g_idx LOOP
            SELECT cr.Trip_ID, cv.Payment_Method, ct.Cash_Float_Given
            INTO   v_trip_id, v_method, v_float
            FROM   COLLECTION_VOUCHER cv
                   JOIN COLLECTION_REQUEST cr ON cr.Request_ID = cv.Request_ID
                   JOIN COLLECTION_TRIP ct    ON ct.Trip_ID    = cr.Trip_ID
            WHERE  cv.Voucher_ID = g_vouchers(i);

            IF v_method = 'Cash' THEN
                SELECT NVL(SUM(vi.Volume_Liters * vi.Unit_Buy_Price), 0)
                INTO   v_cash_spent
                FROM   COLLECTION_REQUEST cr
                       JOIN COLLECTION_VOUCHER cv ON cv.Request_ID = cr.Request_ID
                       JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
                WHERE  cr.Trip_ID = v_trip_id
                AND    cv.Payment_Method = 'Cash';

                IF v_cash_spent > v_float THEN
                    RAISE_APPLICATION_ERROR(-20008,
                        'BR13 Violation: Total cash payouts (RM ' || TO_CHAR(v_cash_spent, 'FM999,990.00') ||
                        ') on trip ' || v_trip_id || ' exceed Cash_Float_Given (RM ' ||
                        TO_CHAR(v_float, 'FM999,990.00') || ').');
                END IF;
            END IF;
        END LOOP;
    END AFTER STATEMENT;
END trg_vi_grade_and_float;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 6 (BR19, BR21 and BR22): Validate Invoice Admin, Due_Date and Amount_Paid
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_inv_admin_and_due
BEFORE INSERT OR UPDATE OF Staff_ID, Buyer_ID, Invoice_Date, Due_Date, Amount_Paid
ON SALES_INVOICE
FOR EACH ROW
DECLARE
    v_role      STAFF.Role%TYPE;
    v_term      BUYER.Credit_Term_Days%TYPE;
    v_inv_total NUMBER(12,2);
BEGIN
    -- BR19: Only Admin staff may issue sales invoices
    SELECT Role
    INTO   v_role
    FROM   STAFF
    WHERE  Staff_ID = :NEW.Staff_ID;

    IF v_role <> 'Admin' THEN
        RAISE_APPLICATION_ERROR(-20009,
            'BR19 Violation: Staff ' || :NEW.Staff_ID || ' has role ' || v_role || ' (must be Admin).');
    END IF;

    -- BR21: Due_Date at issue must equal Invoice_Date + buyer's credit term
    IF INSERTING THEN
        SELECT Credit_Term_Days
        INTO   v_term
        FROM   BUYER
        WHERE  Buyer_ID = :NEW.Buyer_ID;

        IF :NEW.Due_Date IS NULL THEN
            :NEW.Due_Date := :NEW.Invoice_Date + v_term;
        ELSIF TRUNC(:NEW.Due_Date) <> TRUNC(:NEW.Invoice_Date) + v_term THEN
            RAISE_APPLICATION_ERROR(-20010,
                'BR21 Violation: Due_Date must equal Invoice_Date + ' || v_term || ' days.');
        END IF;
    END IF;

    -- BR22: Keep Amount_Paid within [0, Invoice Total] and sync Payment_Status
    IF UPDATING('Amount_Paid') THEN
        SELECT NVL(SUM(Sold_Liters * Unit_Sell_Price), 0)
        INTO   v_inv_total
        FROM   SALES_ITEM
        WHERE  Invoice_ID = :NEW.Invoice_ID;

        IF :NEW.Amount_Paid > v_inv_total THEN
            RAISE_APPLICATION_ERROR(-20011,
                'BR22 Violation: Amount_Paid (RM ' || TO_CHAR(:NEW.Amount_Paid, 'FM999,990.00') ||
                ') exceeds invoice total (RM ' || TO_CHAR(v_inv_total, 'FM999,990.00') || ').');
        END IF;

        IF :NEW.Amount_Paid = 0 THEN
            :NEW.Payment_Status := 'Unpaid';
        ELSIF :NEW.Amount_Paid < v_inv_total THEN
            :NEW.Payment_Status := 'Partially Paid';
        ELSE
            :NEW.Payment_Status := 'Paid';
        END IF;
    END IF;
END;
/

-- -----------------------------------------------------------------------------
-- TRIGGER 7 (BR17 and BR22): Compound Trigger on SALES_ITEM
--   - BEFORE EACH ROW : Validate tank stock and deduct/restore Sold_Liters
--   - AFTER STATEMENT : Re-sync SALES_INVOICE.Payment_Status against new total
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER trg_si_stock_and_status
FOR INSERT OR UPDATE OR DELETE ON SALES_ITEM
COMPOUND TRIGGER

    TYPE t_inv_list IS TABLE OF VARCHAR2(10) INDEX BY PLS_INTEGER;
    g_invoices t_inv_list;
    g_idx      PLS_INTEGER := 0;

    BEFORE EACH ROW IS
        v_avail STORAGE_TANK.Current_Volume%TYPE;
    BEGIN
        IF INSERTING THEN
            SELECT Current_Volume INTO v_avail
            FROM   STORAGE_TANK
            WHERE  Tank_ID = :NEW.Tank_ID;

            IF :NEW.Sold_Liters > v_avail THEN
                RAISE_APPLICATION_ERROR(-20012,
                    'BR17 Violation: Sold_Liters (' || :NEW.Sold_Liters ||
                    ' L) exceeds available stock (' || v_avail || ' L) in tank ' || :NEW.Tank_ID || '.');
            END IF;

            UPDATE STORAGE_TANK
            SET    Current_Volume = Current_Volume - :NEW.Sold_Liters
            WHERE  Tank_ID = :NEW.Tank_ID;

            g_idx := g_idx + 1;
            g_invoices(g_idx) := :NEW.Invoice_ID;

        ELSIF UPDATING THEN
            -- Restore old volume first, then check and deduct new volume
            UPDATE STORAGE_TANK
            SET    Current_Volume = Current_Volume + :OLD.Sold_Liters
            WHERE  Tank_ID = :OLD.Tank_ID;

            SELECT Current_Volume INTO v_avail
            FROM   STORAGE_TANK
            WHERE  Tank_ID = :NEW.Tank_ID;

            IF :NEW.Sold_Liters > v_avail THEN
                RAISE_APPLICATION_ERROR(-20012,
                    'BR17 Violation: Updated Sold_Liters (' || :NEW.Sold_Liters ||
                    ' L) exceeds available stock (' || v_avail || ' L) in tank ' || :NEW.Tank_ID || '.');
            END IF;

            UPDATE STORAGE_TANK
            SET    Current_Volume = Current_Volume - :NEW.Sold_Liters
            WHERE  Tank_ID = :NEW.Tank_ID;

            g_idx := g_idx + 1;
            g_invoices(g_idx) := :NEW.Invoice_ID;

        ELSIF DELETING THEN
            UPDATE STORAGE_TANK
            SET    Current_Volume = Current_Volume + :OLD.Sold_Liters
            WHERE  Tank_ID = :OLD.Tank_ID;

            g_idx := g_idx + 1;
            g_invoices(g_idx) := :OLD.Invoice_ID;
        END IF;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        v_total NUMBER(12,2);
        v_paid  NUMBER(12,2);
        v_stat  VARCHAR2(15);
    BEGIN
        FOR i IN 1 .. g_idx LOOP
            SELECT NVL(SUM(Sold_Liters * Unit_Sell_Price), 0)
            INTO   v_total
            FROM   SALES_ITEM
            WHERE  Invoice_ID = g_invoices(i);

            SELECT Amount_Paid
            INTO   v_paid
            FROM   SALES_INVOICE
            WHERE  Invoice_ID = g_invoices(i);

            IF v_paid > v_total THEN
                RAISE_APPLICATION_ERROR(-20011,
                    'BR22 Violation: Existing Amount_Paid exceeds updated invoice total for ' || g_invoices(i) || '.');
            END IF;

            IF v_paid = 0 THEN
                v_stat := 'Unpaid';
            ELSIF v_paid < v_total THEN
                v_stat := 'Partially Paid';
            ELSE
                v_stat := 'Paid';
            END IF;

            -- Updates Payment_Status only (does not re-fire trg_inv_admin_and_due)
            UPDATE SALES_INVOICE
            SET    Payment_Status = v_stat
            WHERE  Invoice_ID = g_invoices(i);
        END LOOP;
    END AFTER STATEMENT;
END trg_si_stock_and_status;
/

-- =============================================================================
-- PART C : DERIVED-VALUE VIEWS (Section 5.4 - Calculated, Never Stored)
-- =============================================================================

CREATE OR REPLACE VIEW VW_VOUCHER_SUMMARY AS
SELECT cv.Voucher_ID,
       cv.Request_ID,
       cr.Trip_ID,
       cr.Workshop_ID,
       cv.Collection_Date,
       cv.Payment_Method,
       cv.Payment_Ref,
       SUM(vi.Volume_Liters)                    AS Total_Liters,
       SUM(vi.Volume_Liters * vi.Unit_Buy_Price) AS Voucher_Total
FROM   COLLECTION_VOUCHER cv
       JOIN COLLECTION_REQUEST cr ON cr.Request_ID = cv.Request_ID
       JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
GROUP BY cv.Voucher_ID, cv.Request_ID, cr.Trip_ID, cr.Workshop_ID,
         cv.Collection_Date, cv.Payment_Method, cv.Payment_Ref;

CREATE OR REPLACE VIEW VW_INVOICE_SUMMARY AS
SELECT si.Invoice_ID,
       si.Buyer_ID,
       b.Company_Name,
       si.Staff_ID,
       si.Invoice_Date,
       si.Due_Date,
       NVL(SUM(s.Sold_Liters), 0)                    AS Total_Sold_Liters,
       NVL(SUM(s.Sold_Liters * s.Unit_Sell_Price), 0) AS Invoice_Total,
       si.Amount_Paid,
       NVL(SUM(s.Sold_Liters * s.Unit_Sell_Price), 0) - si.Amount_Paid AS Balance_Due,
       si.Payment_Status
FROM   SALES_INVOICE si
       JOIN BUYER b       ON b.Buyer_ID = si.Buyer_ID
       LEFT JOIN SALES_ITEM s ON s.Invoice_ID = si.Invoice_ID
GROUP BY si.Invoice_ID, si.Buyer_ID, b.Company_Name, si.Staff_ID,
         si.Invoice_Date, si.Due_Date, si.Amount_Paid, si.Payment_Status;

CREATE OR REPLACE VIEW VW_TRIP_CASH_FLOAT AS
SELECT ct.Trip_ID,
       ct.Trip_Date,
       ct.Driver_ID,
       st.Full_Name                                                                AS Driver_Name,
       ct.Lorry_ID,
       ct.Trip_Status,
       ct.Cash_Float_Given,
       NVL(SUM(CASE WHEN cv.Payment_Method = 'Cash'
                    THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0)      AS Cash_Payouts,
       ct.Cash_Float_Given -
       NVL(SUM(CASE WHEN cv.Payment_Method = 'Cash'
                    THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0)      AS Remaining_Float
FROM   COLLECTION_TRIP ct
       JOIN STAFF st               ON st.Staff_ID   = ct.Driver_ID
       LEFT JOIN COLLECTION_REQUEST cr ON cr.Trip_ID = ct.Trip_ID
       LEFT JOIN COLLECTION_VOUCHER cv ON cv.Request_ID = cr.Request_ID
       LEFT JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
GROUP BY ct.Trip_ID, ct.Trip_Date, ct.Driver_ID, st.Full_Name,
         ct.Lorry_ID, ct.Trip_Status, ct.Cash_Float_Given;

CREATE OR REPLACE VIEW VW_TANK_FILL_STATUS AS
SELECT st.Tank_ID,
       og.Grade_ID,
       og.Grade_Name,
       og.Description,
       st.Current_Volume,
       st.Max_Capacity,
       ROUND((st.Current_Volume / st.Max_Capacity) * 100, 2) AS Fill_Pct
FROM   STORAGE_TANK st
       JOIN OIL_GRADE og ON og.Grade_ID = st.Grade_ID;


-- === Verifying Triggers, Constraints, Indexes and Views ===
SELECT trigger_name, table_name, status
FROM   user_triggers
ORDER BY table_name, trigger_name;

SELECT object_type, status, COUNT(*) AS cnt
FROM   user_objects
GROUP BY object_type, status
ORDER BY object_type, status;
