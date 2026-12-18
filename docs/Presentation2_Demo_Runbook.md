# WIA2001 Presentation 2 — Live Oracle Demo Runbook (OCC6 / Group 17)

**Organization:** RO Trading Sdn. Bhd. (Kuantan, Pahang)  
**Environment:** Oracle Database 11g Express Edition (11.2.0.2.0) — Schema `RO_TRADING`  
**Rubric Limits (`DB_Assignment 2026.doc`):**
- Recorded video **NOT exceeding 7 minutes** (target: **6 min 15 sec – 6 min 30 sec**)
- **Mandatory live demonstration** directly inside the Oracle environment (Oracle SQL Developer or SQL\*Plus)
- *"Present only the system – show a few tables and a **maximum of FOUR** of the best SQL statements"*

---

## Pre-Recording Setup (2 Minutes Before Recording)

1. Reset the database cleanly so every table and number is fresh:
   ```cmd
   sqlplus ro_trading/rotrading123@localhost:1521/xe @C:\PROJECTS\WIA2001DB\sql\run_all.sql
   ```
2. Open **Oracle SQL Developer** (connected as `RO_TRADING`, Host `localhost`, Port `1521`, SID `XE`) **or SQL\*Plus**, increase font size (14–16 pt) so queries and tables are crisp on video.
3. Have **only** the demo script tabs open — avoid scrolling through long setup files on camera.

---

## Timed 5-Member Script (~6 min 20 sec Total)

### Segment 1 (0:00 – 1:15) — System Overview, Schema & Key Tables
**Presenter:** Teo Zheng Xi (Leader — 25006885)  
**Goal:** Establish live Oracle 11g XE environment, show all 12 normalized 3NF tables and 7 business-rule triggers exist, and inspect 3 core tables.

**Run live:**
```sql
-- Verify 12 tables and 7 active triggers in RO_TRADING
SELECT table_name FROM user_tables ORDER BY table_name;
SELECT trigger_name, table_name, status FROM user_triggers ORDER BY table_name;

-- Show 3 representative tables (Staff hierarchy, Inventory tanks, Inbound vouchers)
SELECT Staff_ID, Full_Name, Role, GDL_Expiry_Date, Supervisor_ID FROM STAFF ORDER BY Staff_ID;
SELECT * FROM STORAGE_TANK ORDER BY Tank_ID;
SELECT * FROM COLLECTION_VOUCHER ORDER BY Voucher_ID;
```
**Key talking points:**
- *"Welcome to Group 17's Oracle 11g XE implementation for RO Trading Sdn. Bhd. All 12 tables from our Assignment 1 3NF ERD are deployed under a dedicated `RO_TRADING` schema, supported by named PK/FK/UK/CHECK constraints and 7 PL/SQL triggers enforcing cross-table business rules."*
- Point out `STAFF`'s recursive `Supervisor_ID` (only Manager `ST001` is `NULL`), `STORAGE_TANK`'s live volumes reconciled automatically by triggers, and `COLLECTION_VOUCHER`'s Cash vs. DuitNow QR references.

---

### Segment 2 (1:15 – 2:30) — Live DML & Business-Rule Enforcement Demo
**Presenter:** Chong Pohyi (25006780)  
**Goal:** Show live `UPDATE` DML triggering automatic status sync (BR22) AND a live negative constraint/trigger rejection proving data integrity (BR4 or BR16).

**Run live:**
```sql
-- 1) Live DML UPDATE: Buyer pays remaining RM 880 on SI0005 -> auto-transitions to 'Paid'
SELECT Invoice_ID, Invoice_Total, Amount_Paid, Balance_Due, Payment_Status
FROM   VW_INVOICE_SUMMARY WHERE Invoice_ID = 'SI0005';

UPDATE SALES_INVOICE SET Amount_Paid = 2380.00 WHERE Invoice_ID = 'SI0005';

SELECT Invoice_ID, Invoice_Total, Amount_Paid, Balance_Due, Payment_Status
FROM   VW_INVOICE_SUMMARY WHERE Invoice_ID = 'SI0005';

-- 2) Live Trigger Integrity Test (BR4): Attempt to dispatch lorry LR08 (in Maintenance)
INSERT INTO COLLECTION_TRIP
VALUES ('TR0098', 'ST007', 'LR08', DATE '2026-12-20', 2000.00, 'Scheduled');
-- Expected: ORA-20003: BR4 Violation: Lorry LR08 is in Maintenance and cannot be dispatched.

ROLLBACK; -- Keep canonical baseline clean
```
**Key talking points:**
- *"When admin records the final payment on `SI0005`, our trigger `TRG_INV_ADMIN_AND_DUE` validates that `Amount_Paid` does not exceed the invoice total and automatically switches `Payment_Status` from `Partially Paid` to `Paid`."*
- *"When someone mistakenly tries to dispatch lorry `LR08`, which is in `Maintenance`, Oracle immediately rejects it with custom error `ORA-20003`, enforcing Business Rule 4 directly at the database layer."*

---

### Segment 3 (2:30 – 3:45) — BEST SQL #1: Monthly Profit Report (Sales vs. Payouts)
**Presenter:** Teoh Xi Xian (25006498)  
**Requirement:** Section 4.4.1 — Replaces RO Trading's manual end-of-month Excel tallying.  
**SQL Concepts:** `FULL OUTER JOIN`, two aggregated inline subqueries, `TO_CHAR`, `SUM`, `COUNT(DISTINCT)`, `NVL`, `CASE`.

**Run live (`Q11` from `06_queries_and_reports.sql`):**
```sql
SELECT NVL(sales.Yr_Month, payouts.Yr_Month)                       AS Report_Month,
       NVL(payouts.Vouchers_Count, 0)                              AS Vouchers,
       NVL(payouts.Liters_Bought, 0)                               AS Bought_L,
       NVL(payouts.Total_Payouts_RM, 0)                            AS Payouts_RM,
       NVL(sales.Invoices_Count, 0)                                AS Invoices,
       NVL(sales.Liters_Sold, 0)                                   AS Sold_L,
       NVL(sales.Total_Sales_RM, 0)                                AS Sales_RM,
       NVL(sales.Total_Sales_RM, 0) - NVL(payouts.Total_Payouts_RM, 0) AS Net_Cash_Diff_RM,
       ROUND(
           CASE WHEN NVL(sales.Total_Sales_RM, 0) > 0
                THEN ((NVL(sales.Total_Sales_RM, 0) - NVL(payouts.Total_Payouts_RM, 0))
                      / sales.Total_Sales_RM) * 100
                ELSE 0
           END, 2)                                                 AS Margin_Pct
FROM   (
           SELECT TO_CHAR(si.Invoice_Date, 'YYYY-MM')       AS Yr_Month,
                  COUNT(DISTINCT si.Invoice_ID)             AS Invoices_Count,
                  SUM(s.Sold_Liters)                        AS Liters_Sold,
                  SUM(s.Sold_Liters * s.Unit_Sell_Price)    AS Total_Sales_RM
           FROM   SALES_INVOICE si
                  JOIN SALES_ITEM s ON s.Invoice_ID = si.Invoice_ID
           GROUP BY TO_CHAR(si.Invoice_Date, 'YYYY-MM')
       ) sales
       FULL OUTER JOIN (
           SELECT TO_CHAR(cv.Collection_Date, 'YYYY-MM')    AS Yr_Month,
                  COUNT(DISTINCT cv.Voucher_ID)             AS Vouchers_Count,
                  SUM(vi.Volume_Liters)                     AS Liters_Bought,
                  SUM(vi.Volume_Liters * vi.Unit_Buy_Price) AS Total_Payouts_RM
           FROM   COLLECTION_VOUCHER cv
                  JOIN VOUCHER_ITEM vi ON vi.Voucher_ID = cv.Voucher_ID
           GROUP BY TO_CHAR(cv.Collection_Date, 'YYYY-MM')
       ) payouts
       ON sales.Yr_Month = payouts.Yr_Month
ORDER BY Report_Month;
```
**Key talking points:**
- Explain why two separate inline subqueries are joined via `FULL OUTER JOIN`: joining invoices and vouchers directly in one query would multiply rows (fan-out error), and `FULL OUTER JOIN` ensures months with only purchases or only sales never disappear.
- Point out verified results: Oct `+RM 1,720` (`12.76%`), Nov `+RM 1,440` (`7.39%`), Dec `+RM 3,257.50` (`16.30%`).

---

### Segment 4 (3:45 – 5:10) — BEST SQL #2 & #3: Top 10 Workshops + Live Trip Cash Float
**Presenter:** Eugene Ngai Kai Qing (25006875)  
**Requirements:** Section 4.4.2 (Top 10 Workshops) & Section 4.3.3 (Remaining Cash Float per Trip).  
**SQL Concepts:** 4-table `JOIN`, Oracle 11g `ROWNUM <= 10` nested Top-N query, scalar % share subquery, `LEFT JOIN`, conditional `SUM(CASE WHEN ...)`, nested `AVG` benchmark.

**Run live — BEST SQL #2 (`Q12`):**
```sql
SELECT ROWNUM AS Rank_No,
       ranked.Workshop_ID,
       ranked.Shop_Name,
       ranked.Pickups,
       ranked.Total_Liters,
       ranked.Total_Paid_RM,
       ROUND((ranked.Total_Liters / (SELECT SUM(Volume_Liters) FROM VOUCHER_ITEM)) * 100, 2) AS Share_Pct
FROM   (
           SELECT w.Workshop_ID,
                  w.Shop_Name,
                  COUNT(DISTINCT cv.Voucher_ID)             AS Pickups,
                  SUM(vi.Volume_Liters)                     AS Total_Liters,
                  SUM(vi.Volume_Liters * vi.Unit_Buy_Price) AS Total_Paid_RM
           FROM   WORKSHOP w
                  JOIN COLLECTION_REQUEST cr ON cr.Workshop_ID = w.Workshop_ID
                  JOIN COLLECTION_VOUCHER cv ON cv.Request_ID  = cr.Request_ID
                  JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID  = cv.Voucher_ID
           GROUP BY w.Workshop_ID, w.Shop_Name
           ORDER BY Total_Liters DESC, Total_Paid_RM DESC
       ) ranked
WHERE  ROWNUM <= 10;
```

**Run live — BEST SQL #3 (`Q8`):**
```sql
SELECT ct.Trip_ID,
       TO_CHAR(ct.Trip_Date, 'YYYY-MM-DD') AS Trip_Date,
       st.Full_Name                        AS Driver_Name,
       ct.Trip_Status,
       ct.Cash_Float_Given                 AS Float_RM,
       NVL(SUM(CASE WHEN cv.Payment_Method = 'Cash'
                    THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0) AS Cash_Paid_RM,
       NVL(SUM(CASE WHEN cv.Payment_Method = 'QR'
                    THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0) AS QR_Paid_RM,
       ct.Cash_Float_Given -
       NVL(SUM(CASE WHEN cv.Payment_Method = 'Cash'
                    THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0) AS Rem_Float_RM,
       CASE
           WHEN NVL(SUM(CASE WHEN cv.Payment_Method = 'Cash'
                             THEN vi.Volume_Liters * vi.Unit_Buy_Price ELSE 0 END), 0)
                > (SELECT AVG(trip_cash)
                   FROM (SELECT cr2.Trip_ID,
                                SUM(vi2.Volume_Liters * vi2.Unit_Buy_Price) AS trip_cash
                         FROM   COLLECTION_REQUEST cr2
                                JOIN COLLECTION_VOUCHER cv2 ON cv2.Request_ID = cr2.Request_ID
                                JOIN VOUCHER_ITEM vi2       ON vi2.Voucher_ID = cv2.Voucher_ID
                         WHERE  cv2.Payment_Method = 'Cash'
                         GROUP BY cr2.Trip_ID))
           THEN 'Above Avg Cash'
           ELSE 'Normal Cash'
       END AS Float_Flag
FROM   COLLECTION_TRIP ct
       JOIN STAFF st                  ON st.Staff_ID    = ct.Driver_ID
       LEFT JOIN COLLECTION_REQUEST cr ON cr.Trip_ID    = ct.Trip_ID
       LEFT JOIN COLLECTION_VOUCHER cv ON cv.Request_ID = cr.Request_ID
       LEFT JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
GROUP BY ct.Trip_ID, ct.Trip_Date, st.Full_Name, ct.Trip_Status, ct.Cash_Float_Given
ORDER BY ct.Trip_Date, ct.Trip_ID;
```
**Key talking points:**
- For **Q12**: Mention why Oracle 11g requires sorting inside an inline view BEFORE applying `WHERE ROWNUM <= 10` (unlike Oracle 12c's `FETCH FIRST`), and highlight `WS001 Kuantan Jaya Auto Services` leading at `6,500 L` (`20.63%` share).
- For **Q8**: Explain that only `'Cash'` vouchers deduct from `Cash_Float_Given` (QR transfers are shown separately!), and highlight active trip `TR0009` showing `RM 1,530` remaining float in real time.

---

### Segment 5 (5:10 – 6:20) — BEST SQL #4: Driver Performance + Wrap-Up
**Presenter:** Raye Chan Jun Foong (25006003)  
**Requirement:** Section 4.4.3 — Driver Performance Report compared against the fleet average.  
**SQL Concepts:** 5-table `LEFT JOIN`, `COUNT(DISTINCT CASE ...)`, nested subquery `AVG(...)` benchmark.

**Run live — BEST SQL #4 (`Q13`):**
```sql
SELECT st.Staff_ID,
       st.Full_Name                                                               AS Driver_Name,
       COUNT(DISTINCT CASE WHEN ct.Trip_Status = 'Completed' THEN ct.Trip_ID END) AS Completed_Trips,
       COUNT(DISTINCT cv.Voucher_ID)                                              AS Vouchers_Issued,
       NVL(SUM(vi.Volume_Liters), 0)                                              AS Total_Liters,
       NVL(SUM(vi.Volume_Liters * vi.Unit_Buy_Price), 0)                          AS Total_Payout_RM,
       CASE
           WHEN NVL(SUM(vi.Volume_Liters), 0) >= (
               SELECT AVG(drv_liters)
               FROM (
                   SELECT ct2.Driver_ID, SUM(vi2.Volume_Liters) AS drv_liters
                   FROM   COLLECTION_TRIP ct2
                          JOIN COLLECTION_REQUEST cr2 ON cr2.Trip_ID    = ct2.Trip_ID
                          JOIN COLLECTION_VOUCHER cv2 ON cv2.Request_ID = cr2.Request_ID
                          JOIN VOUCHER_ITEM vi2       ON vi2.Voucher_ID = cv2.Voucher_ID
                   GROUP BY ct2.Driver_ID
               )
           ) THEN 'Above Average'
           ELSE 'Below Average'
       END AS Performance_Tag
FROM   STAFF st
       LEFT JOIN COLLECTION_TRIP ct    ON ct.Driver_ID   = st.Staff_ID
       LEFT JOIN COLLECTION_REQUEST cr ON cr.Trip_ID     = ct.Trip_ID
       LEFT JOIN COLLECTION_VOUCHER cv ON cv.Request_ID  = cr.Request_ID
       LEFT JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID  = cv.Voucher_ID
WHERE  st.Role = 'Driver'
GROUP BY st.Staff_ID, st.Full_Name
ORDER BY Total_Liters DESC, Completed_Trips DESC;
```
**Closing talking points (20 sec):**
- Point out `ST008 Wong Jun Hao` (`9,250 L`), `ST007 Mohd Hafiz` (`5,700 L`), and `ST011 Lee Chee Seng` (`5,600 L`) performing `Above Average`, while `LEFT JOIN` guarantees even drivers with zero completed trips still appear.
- Conclude: *"All 21 automated verification checks — covering both valid end-to-end workflows and constraint/trigger rejections — passed with 0 errors in Oracle 11g XE. Thank you!"*
