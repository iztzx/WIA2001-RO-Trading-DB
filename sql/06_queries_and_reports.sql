-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 06_queries_and_reports.sql
-- Purpose      : Complete SQL Query Suite covering every User Requirement in
--                Section 4.2 (Search), Section 4.3 (Track), and Section 4.4
--                (Report), featuring multi-table JOINs, aggregate functions
--                (COUNT, SUM, AVG), CASE logic, and nested subqueries.
--
--                NOTE FOR PRESENTATION 2 (Max 4 Best SQL Statements):
--                  * BEST SQL #1 -> Q11 (Monthly Profit: Sales vs Payouts)
--                  * BEST SQL #2 -> Q12 (Top 10 Workshops + % Share Subquery)
--                  * BEST SQL #3 -> Q8  (Remaining Cash Float per Trip)
--                  * BEST SQL #4 -> Q13 (Driver Performance vs Team Average)
-- Run As       : RO_TRADING
-- =============================================================================

SET DEFINE OFF
SET LINESIZE 180
SET PAGESIZE 80

COLUMN Shop_Name       FORMAT A32
COLUMN Driver_Name     FORMAT A25
COLUMN Company_Name    FORMAT A38
COLUMN Description     FORMAT A43
COLUMN Logged_By_Admin FORMAT A26
COLUMN Payment_Ref     FORMAT A20
COLUMN Payment_Status  FORMAT A15
COLUMN Request_Status  FORMAT A14
COLUMN Trip_Status     FORMAT A13
COLUMN Lorry_Status    FORMAT A12
COLUMN Stock_Alert     FORMAT A14
COLUMN Overdue_Flag    FORMAT A12
COLUMN Performance_Tag FORMAT A16
COLUMN Float_Flag      FORMAT A16

-- =============================================================================
-- SECTION 4.2 : SEARCHING DATA AND RECORDS (Q1 - Q5)
-- =============================================================================

PROMPT =========================================================================
PROMPT Q1 (Search 4.2.1): Collection Records by Workshop Name (contains 'Kuantan')
PROMPT =========================================================================
SELECT w.Workshop_ID,
       w.Shop_Name,
       cv.Voucher_ID,
       TO_CHAR(cv.Collection_Date, 'YYYY-MM-DD') AS Collect_Date,
       og.Grade_Name                             AS Grade,
       vi.Tank_ID,
       vi.Volume_Liters,
       vi.Unit_Buy_Price,
       (vi.Volume_Liters * vi.Unit_Buy_Price)    AS Line_Total_RM,
       cv.Payment_Method
FROM   WORKSHOP w
       JOIN COLLECTION_REQUEST cr ON cr.Workshop_ID = w.Workshop_ID
       JOIN COLLECTION_VOUCHER cv ON cv.Request_ID  = cr.Request_ID
       JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID  = cv.Voucher_ID
       JOIN OIL_GRADE og          ON og.Grade_ID    = vi.Grade_ID
WHERE  UPPER(w.Shop_Name) LIKE '%KUANTAN%'
ORDER BY cv.Collection_Date, cv.Voucher_ID, og.Grade_Name;

PROMPT =========================================================================
PROMPT Q2 (Search 4.2.2): Collection Records by Driver (ST007 - Mohd Hafiz)
PROMPT =========================================================================
SELECT st.Staff_ID,
       st.Full_Name                              AS Driver_Name,
       ct.Trip_ID,
       l.Plate_No,
       TO_CHAR(cv.Collection_Date, 'YYYY-MM-DD') AS Collect_Date,
       w.Shop_Name,
       cv.Voucher_ID,
       SUM(vi.Volume_Liters)                     AS Total_Liters,
       SUM(vi.Volume_Liters * vi.Unit_Buy_Price) AS Voucher_Total_RM
FROM   STAFF st
       JOIN COLLECTION_TRIP ct    ON ct.Driver_ID   = st.Staff_ID
       JOIN LORRY l               ON l.Lorry_ID     = ct.Lorry_ID
       JOIN COLLECTION_REQUEST cr ON cr.Trip_ID     = ct.Trip_ID
       JOIN WORKSHOP w            ON w.Workshop_ID  = cr.Workshop_ID
       JOIN COLLECTION_VOUCHER cv ON cv.Request_ID  = cr.Request_ID
       JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID  = cv.Voucher_ID
WHERE  st.Staff_ID = 'ST007'
GROUP BY st.Staff_ID, st.Full_Name, ct.Trip_ID, l.Plate_No,
         cv.Collection_Date, w.Shop_Name, cv.Voucher_ID
ORDER BY cv.Collection_Date, cv.Voucher_ID;

PROMPT =========================================================================
PROMPT Q3 (Search 4.2.3): Collection Vouchers by Date Range (November 2026)
PROMPT =========================================================================
SELECT cv.Voucher_ID,
       TO_CHAR(cv.Collection_Date, 'YYYY-MM-DD') AS Collect_Date,
       w.Shop_Name,
       cv.Payment_Method,
       NVL(cv.Payment_Ref, '-')                  AS Payment_Ref,
       COUNT(vi.Grade_ID)                        AS Grade_Lines,
       SUM(vi.Volume_Liters)                     AS Total_Liters,
       SUM(vi.Volume_Liters * vi.Unit_Buy_Price) AS Voucher_Total_RM
FROM   COLLECTION_VOUCHER cv
       JOIN COLLECTION_REQUEST cr ON cr.Request_ID = cv.Request_ID
       JOIN WORKSHOP w            ON w.Workshop_ID = cr.Workshop_ID
       JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
WHERE  cv.Collection_Date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
GROUP BY cv.Voucher_ID, cv.Collection_Date, w.Shop_Name,
         cv.Payment_Method, cv.Payment_Ref
ORDER BY cv.Collection_Date, cv.Voucher_ID;

PROMPT =========================================================================
PROMPT Q4 (Search 4.2.4): Collection Records by Oil Grade (Grade A)
PROMPT =========================================================================
SELECT og.Grade_Name                             AS Grade,
       cv.Voucher_ID,
       TO_CHAR(cv.Collection_Date, 'YYYY-MM-DD') AS Collect_Date,
       w.Shop_Name,
       vi.Tank_ID,
       vi.Volume_Liters,
       vi.Unit_Buy_Price,
       (vi.Volume_Liters * vi.Unit_Buy_Price)    AS Line_Total_RM
FROM   OIL_GRADE og
       JOIN VOUCHER_ITEM vi       ON vi.Grade_ID    = og.Grade_ID
       JOIN COLLECTION_VOUCHER cv ON cv.Voucher_ID  = vi.Voucher_ID
       JOIN COLLECTION_REQUEST cr ON cr.Request_ID  = cv.Request_ID
       JOIN WORKSHOP w            ON w.Workshop_ID  = cr.Workshop_ID
WHERE  og.Grade_Name = 'A'
ORDER BY cv.Collection_Date, cv.Voucher_ID;

PROMPT =========================================================================
PROMPT Q5 (Search 4.2.5): Sales Invoices by Buyer Name ('EcoLube%') or Invoice ID
PROMPT =========================================================================
SELECT si.Invoice_ID,
       b.Company_Name,
       TO_CHAR(si.Invoice_Date, 'YYYY-MM-DD')      AS Inv_Date,
       TO_CHAR(si.Due_Date, 'YYYY-MM-DD')          AS Due_Date,
       SUM(s.Sold_Liters)                          AS Sold_Liters,
       SUM(s.Sold_Liters * s.Unit_Sell_Price)      AS Invoice_Total_RM,
       si.Amount_Paid                              AS Paid_RM,
       SUM(s.Sold_Liters * s.Unit_Sell_Price) - si.Amount_Paid AS Balance_RM,
       si.Payment_Status
FROM   SALES_INVOICE si
       JOIN BUYER b      ON b.Buyer_ID    = si.Buyer_ID
       JOIN SALES_ITEM s ON s.Invoice_ID  = si.Invoice_ID
WHERE  UPPER(b.Company_Name) LIKE '%ECOLUBE%'
   OR  si.Invoice_ID = 'SI0006'
GROUP BY si.Invoice_ID, b.Company_Name, si.Invoice_Date, si.Due_Date,
         si.Amount_Paid, si.Payment_Status
ORDER BY si.Invoice_Date;

-- =============================================================================
-- SECTION 4.3 : TRACKING DATA AND RECORDS (Q6 - Q10)
-- =============================================================================

PROMPT =========================================================================
PROMPT Q6 (Track 4.3.1): Pickup Request Status Breakdown & Open Requests Queue
PROMPT =========================================================================
SELECT Request_Status,
       COUNT(*) AS Request_Count
FROM   COLLECTION_REQUEST
GROUP BY Request_Status
ORDER BY Request_Count DESC;

SELECT cr.Request_ID,
       TO_CHAR(cr.Request_Date, 'YYYY-MM-DD') AS Req_Date,
       w.Shop_Name,
       adm.Full_Name                          AS Logged_By_Admin,
       NVL(cr.Trip_ID, 'Unassigned')          AS Trip_ID,
       cr.Request_Status
FROM   COLLECTION_REQUEST cr
       JOIN WORKSHOP w ON w.Workshop_ID = cr.Workshop_ID
       JOIN STAFF adm  ON adm.Staff_ID  = cr.Logged_By
WHERE  cr.Request_Status IN ('Pending', 'Assigned')
ORDER BY cr.Request_Status DESC, cr.Request_Date, cr.Request_ID;

PROMPT =========================================================================
PROMPT Q7 (Track 4.3.2): Collection Trip Status & Operational Progress
PROMPT =========================================================================
SELECT ct.Trip_ID,
       TO_CHAR(ct.Trip_Date, 'YYYY-MM-DD') AS Trip_Date,
       st.Full_Name                        AS Driver_Name,
       l.Plate_No,
       l.Lorry_Status,
       ct.Trip_Status,
       COUNT(DISTINCT cr.Request_ID)       AS Assigned_Reqs,
       COUNT(DISTINCT cv.Voucher_ID)       AS Completed_Vchs,
       NVL(SUM(vi.Volume_Liters), 0)       AS Collected_Liters
FROM   COLLECTION_TRIP ct
       JOIN STAFF st                  ON st.Staff_ID    = ct.Driver_ID
       JOIN LORRY l                   ON l.Lorry_ID     = ct.Lorry_ID
       LEFT JOIN COLLECTION_REQUEST cr ON cr.Trip_ID    = ct.Trip_ID
       LEFT JOIN COLLECTION_VOUCHER cv ON cv.Request_ID = cr.Request_ID
       LEFT JOIN VOUCHER_ITEM vi       ON vi.Voucher_ID = cv.Voucher_ID
GROUP BY ct.Trip_ID, ct.Trip_Date, st.Full_Name, l.Plate_No,
         l.Lorry_Status, ct.Trip_Status
ORDER BY ct.Trip_Date, ct.Trip_ID;

PROMPT =========================================================================
PROMPT Q8 [BEST SQL #3] (Track 4.3.3): Remaining Cash Float per Trip
PROMPT (Multi-table LEFT JOIN + Conditional SUM + Nested Subquery Benchmark)
PROMPT =========================================================================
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

PROMPT =========================================================================
PROMPT Q9 (Track 4.3.4): Storage Tank Volume vs Capacity & Alert Status
PROMPT =========================================================================
SELECT st.Tank_ID,
       og.Grade_Name                                       AS Grade,
       st.Current_Volume                                   AS Current_L,
       st.Max_Capacity                                     AS Max_Cap_L,
       (st.Max_Capacity - st.Current_Volume)               AS Free_Cap_L,
       ROUND((st.Current_Volume / st.Max_Capacity) * 100, 2) AS Fill_Pct,
       CASE
           WHEN (st.Current_Volume / st.Max_Capacity) >= 0.80 THEN 'Near Full'
           WHEN (st.Current_Volume / st.Max_Capacity) <= 0.20 THEN 'Low Stock'
           ELSE 'Normal'
       END AS Stock_Alert
FROM   STORAGE_TANK st
       JOIN OIL_GRADE og ON og.Grade_ID = st.Grade_ID
ORDER BY st.Tank_ID;

PROMPT =========================================================================
PROMPT Q10 (Track 4.3.5): Sales Invoice Payment Status & Receivables Aging
PROMPT (Tracks Balance_Due, Payment_Status & Overdue Status across all Buyers)
PROMPT =========================================================================
SELECT si.Invoice_ID,
       b.Company_Name,
       TO_CHAR(si.Invoice_Date, 'YYYY-MM-DD')                  AS Inv_Date,
       TO_CHAR(si.Due_Date, 'YYYY-MM-DD')                      AS Due_Date,
       SUM(s.Sold_Liters * s.Unit_Sell_Price)                  AS Inv_Total_RM,
       si.Amount_Paid                                          AS Paid_RM,
       SUM(s.Sold_Liters * s.Unit_Sell_Price) - si.Amount_Paid AS Bal_Due_RM,
       si.Payment_Status,
       CASE
           WHEN si.Payment_Status = 'Paid'          THEN 'Settled'
           WHEN si.Due_Date < DATE '2026-12-18'     THEN 'OVERDUE'
           ELSE 'Within Term'
       END AS Overdue_Flag
FROM   SALES_INVOICE si
       JOIN BUYER b      ON b.Buyer_ID   = si.Buyer_ID
       JOIN SALES_ITEM s ON s.Invoice_ID = si.Invoice_ID
GROUP BY si.Invoice_ID, b.Company_Name, si.Invoice_Date, si.Due_Date,
         si.Amount_Paid, si.Payment_Status
ORDER BY CASE si.Payment_Status
             WHEN 'Unpaid' THEN 1
             WHEN 'Partially Paid' THEN 2
             ELSE 3
         END,
         si.Due_Date;

-- =============================================================================
-- SECTION 4.4 : GENERATING MANAGEMENT REPORTS (Q11 - Q14)
-- =============================================================================

PROMPT =========================================================================
PROMPT Q11 [BEST SQL #1] (Report 4.4.1): Monthly Profit Report (Sales vs Payouts)
PROMPT (FULL OUTER JOIN of two aggregated inline subqueries by YYYY-MM)
PROMPT =========================================================================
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

PROMPT =========================================================================
PROMPT Q12 [BEST SQL #2] (Report 4.4.2): Top 10 Workshops by Litres Supplied
PROMPT (Oracle 11g ROWNUM Top-N nested query + scalar subquery for % share)
PROMPT =========================================================================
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

PROMPT =========================================================================
PROMPT Q13 [BEST SQL #4] (Report 4.4.3): Driver Performance & Team Avg Benchmark
PROMPT (Multi-table LEFT JOIN + COUNT(DISTINCT) + Nested Subquery Team Average)
PROMPT =========================================================================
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

PROMPT =========================================================================
PROMPT Q14 (Report 4.4.4): Current Depot Tank Fill Levels Summarized by Oil Grade
PROMPT =========================================================================
SELECT og.Grade_ID,
       og.Grade_Name                                                    AS Grade,
       og.Description,
       COUNT(st.Tank_ID)                                                AS Tanks,
       SUM(st.Current_Volume)                                           AS Stock_L,
       SUM(st.Max_Capacity)                                             AS Total_Cap_L,
       ROUND((SUM(st.Current_Volume) / SUM(st.Max_Capacity)) * 100, 2)  AS Grade_Fill_Pct,
       SUM(st.Current_Volume) * og.Current_Sell_Rate                    AS Est_Sale_Value_RM
FROM   OIL_GRADE og
       JOIN STORAGE_TANK st ON st.Grade_ID = og.Grade_ID
GROUP BY og.Grade_ID, og.Grade_Name, og.Description, og.Current_Sell_Rate
ORDER BY og.Grade_Name;
