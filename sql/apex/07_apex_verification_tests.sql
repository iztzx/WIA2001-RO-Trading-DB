-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 07_verification_tests.sql
-- Purpose      : Comprehensive System Verification Suite (Section 9.4)
--                - T01-T04: Positive end-to-end operational and reconciliation tests
--                - T05-T16: Negative constraint and cross-table trigger tests
--                  proving Oracle 11g rejects every invalid data attempt.
--                Rolls back all test mutations cleanly at the end.
-- Run As       : RO_TRADING
-- =============================================================================


SAVEPOINT sp_test_start;

DECLARE
    v_pass        NUMBER := 0;
    v_fail        NUMBER := 0;
    v_req_status  VARCHAR2(15);
    v_t1_before   NUMBER(10,2);
    v_t1_after    NUMBER(10,2);
    v_due         DATE;
    v_pay_status  VARCHAR2(15);
    v_mismatch    NUMBER;

    PROCEDURE expect_error(
        p_test_id   VARCHAR2,
        p_desc      VARCHAR2,
        p_sql       VARCHAR2,
        p_exp_code  NUMBER
    ) IS
    BEGIN
        SAVEPOINT sp_neg;
        EXECUTE IMMEDIATE p_sql;
        ROLLBACK TO sp_neg;
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('[FAIL] ' || p_test_id || ' - ' || p_desc ||
                             ' -> Expected ORA' || p_exp_code || ', but statement SUCCEEDED!');
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK TO sp_neg;
            IF SQLCODE = p_exp_code THEN
                v_pass := v_pass + 1;
                DBMS_OUTPUT.PUT_LINE('[PASS] ' || p_test_id || ' - ' || p_desc);
                DBMS_OUTPUT.PUT_LINE('       Rejected as expected: ' || SQLERRM);
            ELSE
                v_fail := v_fail + 1;
                DBMS_OUTPUT.PUT_LINE('[FAIL] ' || p_test_id || ' - ' || p_desc);
                DBMS_OUTPUT.PUT_LINE('       Expected ORA' || p_exp_code || ', got: ' || SQLERRM);
            END IF;
    END;
BEGIN
    DBMS_OUTPUT.PUT_LINE('================================================================================');
    DBMS_OUTPUT.PUT_LINE('RO TRADING SDN. BHD. - ORACLE 11g XE SYSTEM VERIFICATION SUITE (T01 - T16)');
    DBMS_OUTPUT.PUT_LINE('================================================================================');

    -- =========================================================================
    -- PART 1 : POSITIVE END-TO-END WORKFLOW TESTS (T01 - T04)
    -- =========================================================================

    -- T01: End-to-end inbound collection -> auto-complete request -> unload into tank
    SAVEPOINT sp_t01;
    SELECT Current_Volume INTO v_t1_before FROM STORAGE_TANK WHERE Tank_ID = 'T1';
    INSERT INTO COLLECTION_VOUCHER VALUES ('CV0018', 'RQ0019', DATE '2026-12-18', 'QR', 'DNQR-20261218-9901');
    SELECT Request_Status INTO v_req_status FROM COLLECTION_REQUEST WHERE Request_ID = 'RQ0019';
    INSERT INTO VOUCHER_ITEM VALUES ('CV0018', 'G01', 'T1', 400.00, 1.80);
    -- Completing TR0009 unloads both CV0017 (600 L into T1) and CV0018 (400 L into T1) = +1000 L
    UPDATE COLLECTION_TRIP SET Trip_Status = 'Completed' WHERE Trip_ID = 'TR0009';
    SELECT Current_Volume INTO v_t1_after FROM STORAGE_TANK WHERE Tank_ID = 'T1';

    IF v_req_status = 'Completed' AND (v_t1_after - v_t1_before) = 1000 THEN
        v_pass := v_pass + 1;
        DBMS_OUTPUT.PUT_LINE('[PASS] T01 - Inbound Voucher + Trip Completion Auto-Unload (BR10 and BR17)');
        DBMS_OUTPUT.PUT_LINE('       RQ0019 -> Completed; Tank T1 increased from ' ||
                             v_t1_before || ' L to ' || v_t1_after || ' L (+1000 L).');
    ELSE
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('[FAIL] T01 - Unexpected state: req=' || v_req_status ||
                             ', delta=' || (v_t1_after - v_t1_before));
    END IF;
    ROLLBACK TO sp_t01;

    -- T02: Outbound invoice auto-calculates Due_Date (+14d for BY02) and deducts tank stock
    SAVEPOINT sp_t02;
    SELECT Current_Volume INTO v_t1_before FROM STORAGE_TANK WHERE Tank_ID = 'T1';
    INSERT INTO SALES_INVOICE (Invoice_ID, Buyer_ID, Staff_ID, Invoice_Date, Due_Date, Amount_Paid, Payment_Status)
    VALUES ('SI0009', 'BY02', 'ST004', DATE '2026-12-18', NULL, 0, 'Unpaid');
    SELECT Due_Date INTO v_due FROM SALES_INVOICE WHERE Invoice_ID = 'SI0009';
    INSERT INTO SALES_ITEM VALUES ('SI0009', 'T1', 500.00, 2.60);
    SELECT Current_Volume INTO v_t1_after FROM STORAGE_TANK WHERE Tank_ID = 'T1';

    IF v_due = DATE '2027-01-01' AND (v_t1_before - v_t1_after) = 500 THEN
        v_pass := v_pass + 1;
        DBMS_OUTPUT.PUT_LINE('[PASS] T02 - Invoice Auto Due_Date (+14d) and Auto Tank Deduction (BR17 and BR21)');
        DBMS_OUTPUT.PUT_LINE('       SI0009 Due_Date=' || TO_CHAR(v_due, 'YYYY-MM-DD') ||
                             '; Tank T1 deducted from ' || v_t1_before || ' L to ' || v_t1_after || ' L.');
    ELSE
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('[FAIL] T02 - Unexpected due=' || v_due || ', delta=' || (v_t1_before - v_t1_after));
    END IF;

    -- T03: Partial payment -> Full payment auto-updates Payment_Status (BR22)
    UPDATE SALES_INVOICE SET Amount_Paid = 500.00 WHERE Invoice_ID = 'SI0009';
    SELECT Payment_Status INTO v_pay_status FROM SALES_INVOICE WHERE Invoice_ID = 'SI0009';
    IF v_pay_status = 'Partially Paid' THEN
        UPDATE SALES_INVOICE SET Amount_Paid = 1300.00 WHERE Invoice_ID = 'SI0009';
        SELECT Payment_Status INTO v_pay_status FROM SALES_INVOICE WHERE Invoice_ID = 'SI0009';
        IF v_pay_status = 'Paid' THEN
            v_pass := v_pass + 1;
            DBMS_OUTPUT.PUT_LINE('[PASS] T03 - Payment_Status Auto-Sync: Unpaid -> Partially Paid -> Paid (BR22)');
        ELSE
            v_fail := v_fail + 1;
            DBMS_OUTPUT.PUT_LINE('[FAIL] T03 - Expected Paid, got ' || v_pay_status);
        END IF;
    ELSE
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('[FAIL] T03 - Expected Partially Paid, got ' || v_pay_status);
    END IF;
    ROLLBACK TO sp_t02;

    -- T04: Full Stock Reconciliation Check across all 6 tanks (Completed Inflows - Sales = Current_Volume)
    SELECT COUNT(*)
    INTO   v_mismatch
    FROM (
        SELECT st.Tank_ID,
               st.Current_Volume,
               NVL((SELECT SUM(vi.Volume_Liters)
                    FROM   VOUCHER_ITEM vi
                           JOIN COLLECTION_VOUCHER cv ON cv.Voucher_ID = vi.Voucher_ID
                           JOIN COLLECTION_REQUEST cr ON cr.Request_ID = cv.Request_ID
                           JOIN COLLECTION_TRIP ct    ON ct.Trip_ID    = cr.Trip_ID
                    WHERE  vi.Tank_ID = st.Tank_ID
                    AND    ct.Trip_Status = 'Completed'), 0)
               -
               NVL((SELECT SUM(si.Sold_Liters)
                    FROM   SALES_ITEM si
                    WHERE  si.Tank_ID = st.Tank_ID), 0) AS Expected_Volume
        FROM   STORAGE_TANK st
    )
    WHERE Current_Volume <> Expected_Volume;

    IF v_mismatch = 0 THEN
        v_pass := v_pass + 1;
        DBMS_OUTPUT.PUT_LINE('[PASS] T04 - Exact Inventory Reconciliation Across All 6 Storage Tanks (0 discrepancies)');
    ELSE
        v_fail := v_fail + 1;
        DBMS_OUTPUT.PUT_LINE('[FAIL] T04 - Found ' || v_mismatch || ' tank stock mismatches!');
    END IF;

    -- =========================================================================
    -- PART 2 : NEGATIVE CONSTRAINT and TRIGGER REJECTION TESTS (T05 - T16)
    -- =========================================================================

    -- T05: Duplicate IC_No rejected by UNIQUE constraint
    expect_error(
        'T05', 'Duplicate Staff IC_No rejected (BR2 / UK_STAFF_IC)',
        q'[INSERT INTO STAFF VALUES ('ST099','Duplicate IC Test','780514065123','019-1111111','Admin',NULL,'ST002')]',
        -1
    );

    -- T06a: Second Manager rejected by function-based unique index
    expect_error(
        'T06a', 'Second Operations Manager rejected (BR1 / UQ_STAFF_SINGLE_MANAGER)',
        q'[INSERT INTO STAFF VALUES ('ST098','Second Manager','810101065999','019-2222222','Manager',NULL,NULL)]',
        -1
    );

    -- T06b: Non-manager with NULL Supervisor_ID rejected by CHECK constraint
    expect_error(
        'T06b', 'Non-manager without Supervisor_ID rejected (BR1 / CK_STAFF_SUPERVISOR)',
        q'[INSERT INTO STAFF VALUES ('ST097','No Supervisor Admin','920202065888','019-3333333','Admin',NULL,NULL)]',
        -2290
    );

    -- T07: Driver without GDL_Expiry_Date rejected by CHECK constraint
    expect_error(
        'T07', 'Driver without GDL_Expiry_Date rejected (Section 5.4 / CK_STAFF_DRIVER_GDL)',
        q'[INSERT INTO STAFF VALUES ('ST096','Driver No GDL','930303065777','019-4444444','Driver',NULL,'ST002')]',
        -2290
    );

    -- T08: Sell rate <= Buy rate rejected by CHECK constraint
    expect_error(
        'T08', 'Sell rate <= Buy rate rejected (BR14 / CK_GRADE_MARGIN)',
        q'[UPDATE OIL_GRADE SET Current_Sell_Rate = 1.50 WHERE Grade_ID = 'G01']',
        -2290
    );

    -- T09a: Pending request with Trip_ID rejected by CHECK constraint
    expect_error(
        'T09a', 'Pending request linked to a Trip_ID rejected (BR9 / CK_REQ_TRIP_RULE)',
        q'[INSERT INTO COLLECTION_REQUEST VALUES ('RQ0099','WS001','ST004','TR0010',DATE '2026-12-18','Pending')]',
        -2290
    );

    -- T09b: QR payment without Payment_Ref rejected by CHECK constraint
    expect_error(
        'T09b', 'QR voucher without Payment_Ref rejected (BR12 / CK_VCH_QR_REF)',
        q'[INSERT INTO COLLECTION_VOUCHER VALUES ('CV0099','RQ0019',DATE '2026-12-18','QR',NULL)]',
        -2290
    );

    -- T10: Deleting parent Workshop referenced by requests rejected by FK
    expect_error(
        'T10', 'Deleting parent WORKSHOP with requests rejected (Referential Integrity / FK)',
        q'[DELETE FROM WORKSHOP WHERE Workshop_ID = 'WS001']',
        -2292
    );

    -- T11a: Dispatching Driver with expired GDL rejected by trigger
    expect_error(
        'T11a', 'Dispatching driver ST012 with expired GDL rejected (BR4 / TRG_TRIP_VALIDATE)',
        q'[INSERT INTO COLLECTION_TRIP VALUES ('TR0099','ST012','LR01',DATE '2026-12-20',2000.00,'Scheduled')]',
        -20002
    );

    -- T11b: Dispatching Lorry in Maintenance rejected by trigger
    expect_error(
        'T11b', 'Dispatching Maintenance lorry LR08 rejected (BR4 / TRG_TRIP_VALIDATE)',
        q'[INSERT INTO COLLECTION_TRIP VALUES ('TR0098','ST007','LR08',DATE '2026-12-20',2000.00,'Scheduled')]',
        -20003
    );

    -- T12a: Driver trying to log a collection request rejected by trigger
    expect_error(
        'T12a', 'Non-Admin (Driver ST007) logging request rejected (BR8 / TRG_REQ_ADMIN_CHECK)',
        q'[INSERT INTO COLLECTION_REQUEST VALUES ('RQ0098','WS001','ST007',NULL,DATE '2026-12-18','Pending')]',
        -20005
    );

    -- T12b: Driver trying to issue a sales invoice rejected by trigger
    expect_error(
        'T12b', 'Non-Admin (Driver ST007) issuing invoice rejected (BR19 / TRG_INV_ADMIN_AND_DUE)',
        q'[INSERT INTO SALES_INVOICE VALUES ('SI0099','BY01','ST007',DATE '2026-12-18',NULL,0,'Unpaid')]',
        -20009
    );

    -- T13: Issuing voucher for Pending (unassigned) request rejected by trigger
    expect_error(
        'T13', 'Voucher on Pending request RQ0021 rejected (BR10 / TRG_VCH_REQ_SYNC)',
        q'[INSERT INTO COLLECTION_VOUCHER VALUES ('CV0098','RQ0021',DATE '2026-12-18','Cash',NULL)]',
        -20006
    );

    -- T14: Allocating Grade C oil into Grade A tank T1 rejected by compound trigger
    expect_error(
        'T14', 'Grade mismatch (G03 into Grade A tank T1) rejected (BR16 / TRG_VI_GRADE_AND_FLOAT)',
        q'[INSERT INTO VOUCHER_ITEM VALUES ('CV0017','G03','T1',100.00,0.85)]',
        -20007
    );

    -- T15: Cash payout exceeding trip Cash_Float_Given rejected by compound trigger
    -- TR0009 has float RM 3000, already spent RM 1470 Cash -> adding RM 1700 (2000 L * 0.85) = RM 3170 > 3000!
    expect_error(
        'T15', 'Cash payout exceeding Cash_Float_Given rejected (BR13 / TRG_VI_GRADE_AND_FLOAT)',
        q'[INSERT INTO VOUCHER_ITEM VALUES ('CV0017','G03','T5',2000.00,0.85)]',
        -20008
    );

    -- T16a: Selling more litres than tank holds rejected by compound trigger
    expect_error(
        'T16a', 'Overselling tank T6 stock (9999 L > 500 L) rejected (BR17 / TRG_SI_STOCK_AND_STATUS)',
        q'[INSERT INTO SALES_ITEM VALUES ('SI0007','T6',9999.00,1.40)]',
        -20012
    );

    -- T16b: Paying more than invoice total rejected by trigger
    expect_error(
        'T16b', 'Overpayment on SI0007 (RM 99999 > RM 6620) rejected (BR22 / TRG_INV_ADMIN_AND_DUE)',
        q'[UPDATE SALES_INVOICE SET Amount_Paid = 99999.00 WHERE Invoice_ID = 'SI0007']',
        -20011
    );

    DBMS_OUTPUT.PUT_LINE('================================================================================');
    DBMS_OUTPUT.PUT_LINE('VERIFICATION SUMMARY: ' || v_pass || ' PASSED, ' || v_fail || ' FAILED');
    DBMS_OUTPUT.PUT_LINE('================================================================================');
END;
/

ROLLBACK TO sp_test_start;
