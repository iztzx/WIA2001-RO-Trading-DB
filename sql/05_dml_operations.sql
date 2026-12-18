-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 05_dml_operations.sql
-- Purpose      : DML (INSERT, UPDATE, DELETE) demonstrations mapped to
--                Section 4.1 (Maintaining data and records) & Section 9.2.
--                Uses SAVEPOINT/ROLLBACK at the end so the canonical baseline
--                dataset remains intact for repeat demos and screenshots.
-- Run As       : RO_TRADING
-- =============================================================================

SET DEFINE OFF
SET LINESIZE 160
SET PAGESIZE 80
COLUMN Shop_Name      FORMAT A32
COLUMN Address        FORMAT A42
COLUMN Description    FORMAT A42
COLUMN Payment_Status FORMAT A16
COLUMN Request_Status FORMAT A14
COLUMN Lorry_Status   FORMAT A14

SAVEPOINT sp_before_dml_demo;

-- =============================================================================
-- DML 1 (INSERT): Register a new partner workshop & log a Pending pickup request
-- =============================================================================
PROMPT === DML 1 (INSERT): Register Workshop WS013 and Pending Request RQ0023 ===
INSERT INTO WORKSHOP (Workshop_ID, Shop_Name, SSM_No, Address, PIC_Phone)
VALUES ('WS013', 'Maran Express Motor Works', '202303019876',
        'No. 15, Jalan Besar, 26500 Maran, Pahang', '09-4771820');

INSERT INTO COLLECTION_REQUEST (Request_ID, Workshop_ID, Logged_By, Trip_ID, Request_Date, Request_Status)
VALUES ('RQ0023', 'WS013', 'ST004', NULL, DATE '2026-12-18', 'Pending');

SELECT w.Workshop_ID, w.Shop_Name, r.Request_ID, r.Logged_By, r.Trip_ID, r.Request_Status
FROM   WORKSHOP w
       JOIN COLLECTION_REQUEST r ON r.Workshop_ID = w.Workshop_ID
WHERE  w.Workshop_ID = 'WS013';

-- =============================================================================
-- DML 2 (UPDATE): Dispatch Supervisor assigns Pending RQ0023 to Trip TR0010
-- =============================================================================
PROMPT === DML 2 (UPDATE): Assign Pending Request RQ0023 to Scheduled Trip TR0010 ===
UPDATE COLLECTION_REQUEST
SET    Trip_ID        = 'TR0010',
       Request_Status = 'Assigned'
WHERE  Request_ID     = 'RQ0023';

SELECT Request_ID, Workshop_ID, Trip_ID, Request_Status
FROM   COLLECTION_REQUEST
WHERE  Request_ID = 'RQ0023';

-- =============================================================================
-- DML 3 (UPDATE): Revise Grade A Current Buy/Sell Rates (proves BR15 history)
-- =============================================================================
PROMPT === DML 3 (UPDATE): Update OIL_GRADE G01 Rates & Verify Historical Vouchers Unchanged ===
UPDATE OIL_GRADE
SET    Current_Buy_Rate  = 1.85,
       Current_Sell_Rate = 2.65
WHERE  Grade_ID = 'G01';

SELECT Grade_ID, Grade_Name, Current_Buy_Rate, Current_Sell_Rate
FROM   OIL_GRADE
WHERE  Grade_ID = 'G01';

-- Historical vouchers keep actual paid prices (1.70 in Oct, 1.80 in Nov/Dec)
SELECT DISTINCT cv.Collection_Date, vi.Grade_ID, vi.Unit_Buy_Price AS Historical_Paid_Rate
FROM   COLLECTION_VOUCHER cv
       JOIN VOUCHER_ITEM vi ON vi.Voucher_ID = cv.Voucher_ID
WHERE  vi.Grade_ID = 'G01'
ORDER BY cv.Collection_Date;

-- =============================================================================
-- DML 4 (UPDATE): Record Buyer Settlement on SI0005 (Trigger auto-updates status)
-- =============================================================================
PROMPT === DML 4 (UPDATE): Settle Remaining Balance on SI0005 (Partially Paid -> Paid) ===
PROMPT [Before Payment Update]
SELECT Invoice_ID, Invoice_Total, Amount_Paid, Balance_Due, Payment_Status
FROM   VW_INVOICE_SUMMARY
WHERE  Invoice_ID = 'SI0005';

UPDATE SALES_INVOICE
SET    Amount_Paid = 2380.00
WHERE  Invoice_ID  = 'SI0005';

PROMPT [After Payment Update - trg_inv_admin_and_due auto-updated Payment_Status]
SELECT Invoice_ID, Invoice_Total, Amount_Paid, Balance_Due, Payment_Status
FROM   VW_INVOICE_SUMMARY
WHERE  Invoice_ID = 'SI0005';

-- =============================================================================
-- DML 5 (UPDATE): Return Lorry LR08 from Maintenance to Available
-- =============================================================================
PROMPT === DML 5 (UPDATE): Mark Lorry LR08 Available After Servicing ===
UPDATE LORRY
SET    Lorry_Status = 'Available'
WHERE  Lorry_ID     = 'LR08';

SELECT Lorry_ID, Plate_No, Capacity_Liters, Lorry_Status
FROM   LORRY
WHERE  Lorry_ID = 'LR08';

-- =============================================================================
-- DML 6 (DELETE): Delete Test Request RQ0023 (child) then Workshop WS013 (parent)
-- =============================================================================
PROMPT === DML 6 (DELETE): Remove Test Request RQ0023 and Test Workshop WS013 ===
DELETE FROM COLLECTION_REQUEST
WHERE  Request_ID = 'RQ0023';

DELETE FROM WORKSHOP
WHERE  Workshop_ID = 'WS013';

SELECT COUNT(*) AS Remaining_WS013_Rows
FROM   WORKSHOP
WHERE  Workshop_ID = 'WS013';

-- Restore baseline state so subsequent reports/screenshots reflect canonical seed data
ROLLBACK TO sp_before_dml_demo;
PROMPT === Rolled back temporary DML demo changes to preserve canonical seed baseline ===
