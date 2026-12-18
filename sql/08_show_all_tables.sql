-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 08_show_all_tables.sql
-- Purpose      : Clean, formatted SELECT display of all 12 populated tables
--                for Section 10 (Screenshots of Tables from the Developed System).
-- Run As       : RO_TRADING
-- =============================================================================

SET DEFINE OFF
SET LINESIZE 180
SET PAGESIZE 100

COLUMN Staff_ID         FORMAT A8
COLUMN Full_Name        FORMAT A26
COLUMN IC_No            FORMAT A13
COLUMN Phone_No         FORMAT A13
COLUMN Role             FORMAT A11
COLUMN Supervisor_ID    FORMAT A10
COLUMN Lorry_ID         FORMAT A8
COLUMN Plate_No         FORMAT A10
COLUMN Lorry_Status     FORMAT A12
COLUMN Grade_ID         FORMAT A8
COLUMN Grade_Name       FORMAT A5
COLUMN Description      FORMAT A42
COLUMN Tank_ID          FORMAT A7
COLUMN Workshop_ID      FORMAT A11
COLUMN Shop_Name        FORMAT A32
COLUMN SSM_No           FORMAT A14
COLUMN Address          FORMAT A60
COLUMN PIC_Phone        FORMAT A12
COLUMN Buyer_ID         FORMAT A8
COLUMN Company_Name     FORMAT A38
COLUMN DOE_License_No   FORMAT A18
COLUMN Trip_ID          FORMAT A8
COLUMN Driver_ID        FORMAT A9
COLUMN Trip_Status      FORMAT A12
COLUMN Request_ID       FORMAT A10
COLUMN Logged_By        FORMAT A9
COLUMN Request_Status   FORMAT A14
COLUMN Voucher_ID       FORMAT A10
COLUMN Payment_Method   FORMAT A6
COLUMN Payment_Ref      FORMAT A20
COLUMN Invoice_ID       FORMAT A10
COLUMN Payment_Status   FORMAT A15

PROMPT === TABLE 1/12 : STAFF ===
SELECT Staff_ID, Full_Name, IC_No, Phone_No, Role,
       TO_CHAR(GDL_Expiry_Date, 'YYYY-MM-DD') AS GDL_Expiry, Supervisor_ID
FROM   STAFF ORDER BY Staff_ID;

PROMPT === TABLE 2/12 : LORRY ===
SELECT * FROM LORRY ORDER BY Lorry_ID;

PROMPT === TABLE 3/12 : OIL_GRADE ===
SELECT * FROM OIL_GRADE ORDER BY Grade_ID;

PROMPT === TABLE 4/12 : STORAGE_TANK ===
SELECT * FROM STORAGE_TANK ORDER BY Tank_ID;

PROMPT === TABLE 5/12 : WORKSHOP ===
SELECT * FROM WORKSHOP ORDER BY Workshop_ID;

PROMPT === TABLE 6/12 : BUYER ===
SELECT * FROM BUYER ORDER BY Buyer_ID;

PROMPT === TABLE 7/12 : COLLECTION_TRIP ===
SELECT Trip_ID, Driver_ID, Lorry_ID, TO_CHAR(Trip_Date, 'YYYY-MM-DD') AS Trip_Date,
       Cash_Float_Given, Trip_Status
FROM   COLLECTION_TRIP ORDER BY Trip_ID;

PROMPT === TABLE 8/12 : COLLECTION_REQUEST ===
SELECT Request_ID, Workshop_ID, Logged_By, Trip_ID,
       TO_CHAR(Request_Date, 'YYYY-MM-DD') AS Request_Date, Request_Status
FROM   COLLECTION_REQUEST ORDER BY Request_ID;

PROMPT === TABLE 9/12 : COLLECTION_VOUCHER ===
SELECT Voucher_ID, Request_ID, TO_CHAR(Collection_Date, 'YYYY-MM-DD') AS Collection_Date,
       Payment_Method, Payment_Ref
FROM   COLLECTION_VOUCHER ORDER BY Voucher_ID;

PROMPT === TABLE 10/12 : VOUCHER_ITEM ===
SELECT * FROM VOUCHER_ITEM ORDER BY Voucher_ID, Grade_ID;

PROMPT === TABLE 11/12 : SALES_INVOICE ===
SELECT Invoice_ID, Buyer_ID, Staff_ID,
       TO_CHAR(Invoice_Date, 'YYYY-MM-DD') AS Invoice_Date,
       TO_CHAR(Due_Date, 'YYYY-MM-DD') AS Due_Date,
       Amount_Paid, Payment_Status
FROM   SALES_INVOICE ORDER BY Invoice_ID;

PROMPT === TABLE 12/12 : SALES_ITEM ===
SELECT * FROM SALES_ITEM ORDER BY Invoice_ID, Tank_ID;
