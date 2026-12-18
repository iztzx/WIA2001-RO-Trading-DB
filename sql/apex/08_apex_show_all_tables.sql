-- [APEX-READY] Upload to Oracle APEX -> SQL Workshop -> SQL Scripts (or paste into SQL Commands)
-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 08_show_all_tables.sql
-- Purpose      : Clean, formatted SELECT display of all 12 populated tables
--                for Section 10 (Screenshots of Tables from the Developed System).
-- Run As       : RO_TRADING
-- =============================================================================



-- === TABLE 1/12 : STAFF ===
SELECT Staff_ID, Full_Name, IC_No, Phone_No, Role,
       TO_CHAR(GDL_Expiry_Date, 'YYYY-MM-DD') AS GDL_Expiry, Supervisor_ID
FROM   STAFF ORDER BY Staff_ID;

-- === TABLE 2/12 : LORRY ===
SELECT * FROM LORRY ORDER BY Lorry_ID;

-- === TABLE 3/12 : OIL_GRADE ===
SELECT * FROM OIL_GRADE ORDER BY Grade_ID;

-- === TABLE 4/12 : STORAGE_TANK ===
SELECT * FROM STORAGE_TANK ORDER BY Tank_ID;

-- === TABLE 5/12 : WORKSHOP ===
SELECT * FROM WORKSHOP ORDER BY Workshop_ID;

-- === TABLE 6/12 : BUYER ===
SELECT * FROM BUYER ORDER BY Buyer_ID;

-- === TABLE 7/12 : COLLECTION_TRIP ===
SELECT Trip_ID, Driver_ID, Lorry_ID, TO_CHAR(Trip_Date, 'YYYY-MM-DD') AS Trip_Date,
       Cash_Float_Given, Trip_Status
FROM   COLLECTION_TRIP ORDER BY Trip_ID;

-- === TABLE 8/12 : COLLECTION_REQUEST ===
SELECT Request_ID, Workshop_ID, Logged_By, Trip_ID,
       TO_CHAR(Request_Date, 'YYYY-MM-DD') AS Request_Date, Request_Status
FROM   COLLECTION_REQUEST ORDER BY Request_ID;

-- === TABLE 9/12 : COLLECTION_VOUCHER ===
SELECT Voucher_ID, Request_ID, TO_CHAR(Collection_Date, 'YYYY-MM-DD') AS Collection_Date,
       Payment_Method, Payment_Ref
FROM   COLLECTION_VOUCHER ORDER BY Voucher_ID;

-- === TABLE 10/12 : VOUCHER_ITEM ===
SELECT * FROM VOUCHER_ITEM ORDER BY Voucher_ID, Grade_ID;

-- === TABLE 11/12 : SALES_INVOICE ===
SELECT Invoice_ID, Buyer_ID, Staff_ID,
       TO_CHAR(Invoice_Date, 'YYYY-MM-DD') AS Invoice_Date,
       TO_CHAR(Due_Date, 'YYYY-MM-DD') AS Due_Date,
       Amount_Paid, Payment_Status
FROM   SALES_INVOICE ORDER BY Invoice_ID;

-- === TABLE 12/12 : SALES_ITEM ===
SELECT * FROM SALES_ITEM ORDER BY Invoice_ID, Tank_ID;
