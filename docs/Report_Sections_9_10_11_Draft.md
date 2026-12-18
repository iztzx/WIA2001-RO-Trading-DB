# WIA2001 Final Group Report — Ready-to-Insert Draft for Sections 9, 10 & 11

**Target Document:** `OCC6-17 WIA2001 Group Report - RO Trading Sdn. Bhd.` (final PDF: `OCC6-Group17.pdf`)  
**Required Formatting (`DB_Assignment 2026.doc`):** **Arial 11**, **Justified alignment**, all 5 member names & matric numbers on cover page.  
**Verified Output Logs:** All SQL outputs referenced below were executed live on **Oracle Database 11g Express Edition Release 11.2.0.2.0 - 64bit Production** and saved in `C:\PROJECTS\WIA2001DB\outputs\`.

---

## 9. Sample SQL Statements

The database was implemented and verified locally using **Oracle Database 11g Express Edition (Release 11.2.0.2.0, 64-bit Windows)** under a dedicated schema user (`RO_TRADING`, tablespace `USERS`, granted `CONNECT`, `RESOURCE`, `CREATE VIEW`, `CREATE TRIGGER`, `CREATE SEQUENCE`, and `CREATE PROCEDURE`). All scripts were executed and verified through **Oracle SQL\*Plus** (and can be inspected identically in **Oracle SQL Developer** connected via Hostname `localhost`, Port `1521`, SID `XE`).

### 9.1 Data Definition Language (DDL)

*Insert code excerpts + screenshots from `sql/01_drop_schema.sql`, `sql/02_create_tables.sql`, and `sql/03_alter_and_triggers.sql` (verified output in `outputs/01_03_ddl_build.log`).*

1. **Schema Reset (`DROP` — `01_drop_schema.sql`):**  
   Views and all 12 tables are dropped in reverse foreign-key dependency order (`SALES_ITEM` and `SALES_INVOICE` first, followed by `VOUCHER_ITEM`, `COLLECTION_VOUCHER`, `COLLECTION_REQUEST`, `COLLECTION_TRIP`, `STORAGE_TANK`, `OIL_GRADE`, and finally independent master tables `BUYER`, `WORKSHOP`, `LORRY`, and `STAFF`) with `CASCADE CONSTRAINTS PURGE` so the schema rebuilds cleanly without `ORA-02449` parent-key errors.

2. **Table Creation (`CREATE TABLE` — `02_create_tables.sql`):**  
   All 12 normalized 3NF tables from Section 5.2 and Section 8 were created in parent-before-child dependency order with explicitly named `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, and `CHECK` constraints (every identifier kept within Oracle 11g's 30-character limit):
   - **Entity & Unique Integrity:** Composite PKs on associative tables `VOUCHER_ITEM (Voucher_ID, Grade_ID)` and `SALES_ITEM (Invoice_ID, Tank_ID)`; `UNIQUE` constraints on `IC_No`, `Plate_No`, `SSM_No`, `DOE_License_No`, `Grade_Name`, and `COLLECTION_VOUCHER.Request_ID` (enforcing the 1:1 request-to-voucher rule).
   - **Domain & Row-Level `CHECK` Constraints:** `Role`, `Lorry_Status`, `Trip_Status`, `Request_Status`, `Payment_Method`, `Grade_Name`, `Credit_Term_Days IN (14, 30)`, `Payment_Status`, positive rates/quantities, `Current_Sell_Rate > Current_Buy_Rate`, `Current_Volume BETWEEN 0 AND Max_Capacity`, `Due_Date > Invoice_Date`, Manager-only `NULL` supervisor (`CK_STAFF_SUPERVISOR`), Driver mandatory GDL (`CK_STAFF_DRIVER_GDL`), Pending-vs-Assigned `Trip_ID` rule (`CK_REQ_TRIP_RULE`), and mandatory `Payment_Ref` for QR payments (`CK_VCH_QR_REF`).

3. **Schema Modification & Performance Objects (`ALTER TABLE`, Indexes, Triggers & Views — `03_alter_and_triggers.sql`):**
   - `ALTER TABLE STAFF ADD CONSTRAINT ck_staff_no_self_sup CHECK (Supervisor_ID IS NULL OR Supervisor_ID <> Staff_ID);` — prevents self-supervision.
   - `ALTER TABLE WORKSHOP ADD / MODIFY / DROP COLUMN Workshop_Notes` — demonstrates column evolution while preserving the finalized 3NF structure.
   - Function-based unique index `UQ_STAFF_SINGLE_MANAGER` enforces BR1 (at most one Operations Manager).
   - Six foreign-key indexes (`idx_trip_driver`, `idx_trip_lorry`, `idx_req_workshop`, `idx_req_trip`, `idx_tank_grade`, `idx_inv_buyer`) support fast joins and searches.
   - **Seven Oracle 11g PL/SQL Triggers** enforce every cross-table rule from Section 5.4:
     - `TRG_TRIP_VALIDATE` (BR4: Driver role, valid GDL on trip date, lorry not in `Maintenance` / must be `Available`)
     - `TRG_TRIP_COMPLETE_UNLOAD` (BR6 & BR17: adds unloaded `VOUCHER_ITEM` litres to `STORAGE_TANK` upon trip completion)
     - `TRG_REQ_ADMIN_CHECK` (BR8: only `Admin` staff log requests)
     - `TRG_VCH_REQ_SYNC` (BR10: only `Assigned` requests generate vouchers, and auto-marks them `Completed`)
     - `TRG_VI_GRADE_AND_FLOAT` (Oracle 11g **Compound Trigger** — BR16 grade-matched tank check in `BEFORE EACH ROW`, BR13 trip cash-float limit check in `AFTER STATEMENT` to prevent `ORA-04091`)
     - `TRG_INV_ADMIN_AND_DUE` (BR19 Admin-only invoicing, BR21 automatic `Due_Date = Invoice_Date + Credit_Term_Days`, BR22 `Amount_Paid` cap & automatic `Payment_Status` sync)
     - `TRG_SI_STOCK_AND_STATUS` (Oracle 11g **Compound Trigger** — BR17 tank stock validation & deduction/restoration, BR22 invoice status re-sync)
   - **Four Derived-Value Views** (`VW_VOUCHER_SUMMARY`, `VW_INVOICE_SUMMARY`, `VW_TRIP_CASH_FLOAT`, `VW_TANK_FILL_STATUS`) compute totals, remaining cash float, and tank fill percentage dynamically rather than storing redundant derived columns.

> **Verification Result (`01_03_ddl_build.log`):** 12 `VALID` tables, 7 `ENABLED` triggers, 25 `VALID` indexes, 4 `VALID` views, and **0 compilation errors** in `USER_ERRORS`.

---

### 9.2 Data Manipulation Language (DML)

*Insert representative `INSERT` statements from `sql/04_seed_data.sql` and all 6 live workflow demos (`DML 1`–`DML 6`) from `sql/05_dml_operations.sql` (verified output in `outputs/04_seed_data.log` and `outputs/05_dml_operations.log`).*

- **Initial Seeding (`04_seed_data.sql`):** Populated **155 cohesive rows** across all 12 tables covering October–December 2026 operations in Kuantan and across Pahang (12 staff, 8 Pahang lorries, 3 oil grades, 6 tanks, 12 workshops, 6 DOE-licensed buyers, 10 collection trips, 22 requests, 17 vouchers, 33 voucher items, 8 sales invoices, and 18 sales items). All 6 tank balances (`T1`: 2,200 L, `T2`: 1,050 L, `T3`: 1,200 L, `T4`: 1,000 L, `T5`: 700 L, `T6`: 500 L) were calculated automatically by our triggers as trips completed and invoices were issued.
- **Operational DML Demonstrations (`05_dml_operations.sql`):**
  - `DML 1 (INSERT)`: Registered workshop `WS013` (`Maran Express Motor Works`) and logged a `Pending` pickup request `RQ0023`.
  - `DML 2 (UPDATE)`: Dispatched `RQ0023` by assigning `Trip_ID = 'TR0010'` and changing `Request_Status` to `'Assigned'`.
  - `DML 3 (UPDATE)`: Updated `OIL_GRADE` `G01` rates (`1.85 / 2.65`) and confirmed historical `VOUCHER_ITEM.Unit_Buy_Price` rows remained unchanged at `1.70` (Oct) and `1.80` (Nov–Dec), proving BR15.
  - `DML 4 (UPDATE)`: Updated `SALES_INVOICE` `SI0005` `Amount_Paid` from `RM 1,500.00` to `RM 2,380.00`; `TRG_INV_ADMIN_AND_DUE` automatically updated `Payment_Status` from `'Partially Paid'` to `'Paid'`.
  - `DML 5 (UPDATE)`: Returned lorry `LR08` from `'Maintenance'` to `'Available'`.
  - `DML 6 (DELETE)`: Removed test request `RQ0023` (child) before test workshop `WS013` (parent), respecting referential integrity.

---

### 9.3 Complex Queries

*Insert the 14 SQL queries from `sql/06_queries_and_reports.sql` with output screenshots from `outputs/06_queries_and_reports.log`. Every requirement from Section 4 is directly fulfilled:*

| Section 4 Requirement | Query ID | SQL Techniques Used | Key Verified Output Highlight |
|---|---|---|---|
| 4.2 Search by workshop name | **Q1** | 5-table `JOIN`, `UPPER()` + `LIKE` | 6 voucher lines for `WS001 Kuantan Jaya Auto Services` |
| 4.2 Search by driver | **Q2** | 7-table `JOIN`, `SUM`, `GROUP BY` | 4 vouchers for `ST007 Mohd Hafiz bin Ismail` across `TR0001` & `TR0007` |
| 4.2 Search by date range | **Q3** | 4-table `JOIN`, `BETWEEN`, `COUNT`, `SUM` | 6 November 2026 vouchers totaling `12,100 L` (`RM 18,040.00`) |
| 4.2 Search by oil grade | **Q4** | 5-table `JOIN`, filter `Grade_Name = 'A'` | 14 Grade A collection lines across `T1` & `T2` |
| 4.2 Search invoices by buyer / ID | **Q5** | 3-table `JOIN`, `SUM`, derived `Balance_RM` | `SI0001` (Paid), `SI0006` (Partially Paid), `SI0007` (Unpaid) |
| 4.3 Track pickup request status | **Q6** | `GROUP BY`, `COUNT`, 3-table `JOIN` | 17 Completed, 2 Assigned, 2 Pending (`RQ0021`, `RQ0022`), 1 Cancelled |
| 4.3 Track collection trip status | **Q7** | 6-table `LEFT JOIN`, `COUNT(DISTINCT)`, `SUM` | 8 Completed, 1 In Progress (`TR0009`), 1 Scheduled (`TR0010`) |
| 4.3 Track remaining cash float | **Q8 ★** | `LEFT JOIN`, conditional `SUM(CASE ...)`, nested `AVG` subquery | Active trip `TR0009`: `RM 3,000` float − `RM 1,470` cash = `RM 1,530` left |
| 4.3 Track tank volume vs. capacity | **Q9** | `JOIN`, `ROUND`, `CASE` alert threshold | 6 tanks (`12.5%`–`27.5%` full) flagged `Normal` or `Low Stock` |
| 4.3 Track invoice payment status | **Q10** | 3-table `JOIN`, `SUM`, `CASE` aging check | 4 Paid, 2 Partially Paid (`SI0005`, `SI0006`), 2 Unpaid (`SI0007`, `SI0008`) |
| 4.4 Report: Monthly profit | **Q11 ★** | `FULL OUTER JOIN` of 2 inline subqueries, `TO_CHAR`, `SUM` | Oct `+RM 1,720` (`12.76%`), Nov `+RM 1,440` (`7.39%`), Dec `+RM 3,257.50` (`16.30%`) |
| 4.4 Report: Top 10 workshops | **Q12 ★** | Oracle 11g `ROWNUM <= 10` inline view + scalar `% share` subquery | #1 `WS001` (`6,500 L`, `20.63%`) through #10 `WS011` (`1,600 L`, `5.08%`) |
| 4.4 Report: Driver performance | **Q13 ★** | 5-table `LEFT JOIN`, `COUNT(DISTINCT)`, nested `AVG` subquery | 3 `Above Average` (`ST008` 9,250 L, `ST007` 5,700 L, `ST011` 5,600 L) vs. 3 `Below Average` |
| 4.4 Report: Tank fill by grade | **Q14** | `JOIN`, `GROUP BY`, `SUM`, estimated sale value | Grade A `3,250/14,000 L` (`RM 8,450`), B `2,200/10,000 L` (`RM 4,400`), C `1,200/8,000 L` (`RM 1,680`) |

*(★ = The 4 Best SQL Statements demonstrated live in Presentation 2.)*

---

### 9.4 System Testing

All 21 automated verification checks in `sql/07_verification_tests.sql` were executed against Oracle 11g XE (`outputs/07_verification_tests.log`) with **21 PASSED, 0 FAILED**:

| Test ID | Purpose / Rule Tested | Type | Expected Result | Actual Oracle 11g XE Result | Status |
|---|---|---|---|---|---|
| **T01** | Voucher issue + trip completion auto-unloads tank stock (BR10, BR17) | Positive | `RQ0019` → `Completed`; `T1` +1,000 L | `RQ0019` → `Completed`; `T1` increased `2200 L → 3200 L` | **PASS** |
| **T02** | Auto `Due_Date` (+14d for `BY02`) & auto tank deduction (BR17, BR21) | Positive | `Due_Date = 2027-01-01`; `T1` −500 L | `Due_Date = 2027-01-01`; `T1` decreased `2200 L → 1700 L` | **PASS** |
| **T03** | `Payment_Status` auto-sync on partial & full payment (BR22) | Positive | `Unpaid → Partially Paid → Paid` | Status transitioned cleanly on both updates | **PASS** |
| **T04** | Exact inventory reconciliation across all 6 tanks (BR17) | Positive | 0 discrepancies (`Inflows − Sales = Current_Volume`) | `0 discrepancies` across `T1`–`T6` | **PASS** |
| **T05** | Duplicate `IC_No` in `STAFF` (BR2) | Negative | Reject (`ORA-00001`) | `ORA-00001: unique constraint (RO_TRADING.UK_STAFF_IC) violated` | **PASS** |
| **T06a** | Insert 2nd Operations Manager (BR1) | Negative | Reject (`ORA-00001`) | `ORA-00001: unique constraint (RO_TRADING.UQ_STAFF_SINGLE_MANAGER) violated` | **PASS** |
| **T06b** | Non-Manager with `NULL` `Supervisor_ID` (BR1) | Negative | Reject (`ORA-02290`) | `ORA-02290: check constraint (RO_TRADING.CK_STAFF_SUPERVISOR) violated` | **PASS** |
| **T07** | Driver without `GDL_Expiry_Date` (Sec 5.4) | Negative | Reject (`ORA-02290`) | `ORA-02290: check constraint (RO_TRADING.CK_STAFF_DRIVER_GDL) violated` | **PASS** |
| **T08** | Oil grade `Current_Sell_Rate <= Current_Buy_Rate` (BR14) | Negative | Reject (`ORA-02290`) | `ORA-02290: check constraint (RO_TRADING.CK_GRADE_MARGIN) violated` | **PASS** |
| **T09a** | `Pending` request linked to a `Trip_ID` (BR9) | Negative | Reject (`ORA-02290`) | `ORA-02290: check constraint (RO_TRADING.CK_REQ_TRIP_RULE) violated` | **PASS** |
| **T09b** | `QR` voucher without `Payment_Ref` (BR12) | Negative | Reject (`ORA-02290`) | `ORA-02290: check constraint (RO_TRADING.CK_VCH_QR_REF) violated` | **PASS** |
| **T10** | Deleting parent `WORKSHOP` (`WS001`) with child requests | Negative | Reject (`ORA-02292`) | `ORA-02292: integrity constraint (RO_TRADING.FK_REQ_WORKSHOP) violated - child record found` | **PASS** |
| **T11a** | Dispatching driver `ST012` with expired GDL (`2026-10-31`) on Dec 20 (BR4) | Negative | Reject (`ORA-20002`) | `ORA-20002: BR4 Violation: Driver ST012 GDL expired on 2026-10-31` | **PASS** |
| **T11b** | Dispatching `Maintenance` lorry `LR08` (BR4) | Negative | Reject (`ORA-20003`) | `ORA-20003: BR4 Violation: Lorry LR08 is in Maintenance and cannot be dispatched.` | **PASS** |
| **T12a** | Non-Admin (`ST007`, Driver) logging pickup request (BR8) | Negative | Reject (`ORA-20005`) | `ORA-20005: BR8 Violation: Staff ST007 has role Driver (must be Admin).` | **PASS** |
| **T12b** | Non-Admin (`ST007`, Driver) issuing sales invoice (BR19) | Negative | Reject (`ORA-20009`) | `ORA-20009: BR19 Violation: Staff ST007 has role Driver (must be Admin).` | **PASS** |
| **T13** | Issuing voucher on `Pending` request `RQ0021` (BR10) | Negative | Reject (`ORA-20006`) | `ORA-20006: BR10 Violation: Request RQ0021 is Pending (must be Assigned before issuing a voucher).` | **PASS** |
| **T14** | Grade mismatch (`G03` oil into Grade A tank `T1`) (BR16) | Negative | Reject (`ORA-20007`) | `ORA-20007: BR16 Violation: Tank T1 holds grade G01, cannot receive grade G03.` | **PASS** |
| **T15** | Cash payout exceeding `TR0009` float (`RM 3,170 > RM 3,000`) (BR13) | Negative | Reject (`ORA-20008`) | `ORA-20008: BR13 Violation: Total cash payouts (RM 3,170.00) on trip TR0009 exceed Cash_Float_Given (RM 3,000.00).` | **PASS** |
| **T16a** | Overselling tank `T6` (`9,999 L > 500 L` stock) (BR17) | Negative | Reject (`ORA-20012`) | `ORA-20012: BR17 Violation: Sold_Liters (9999 L) exceeds available stock (500 L) in tank T6.` | **PASS** |
| **T16b** | Overpaying `SI0007` (`RM 99,999 > RM 6,620`) (BR22) | Negative | Reject (`ORA-20011`) | `ORA-20011: BR22 Violation: Amount_Paid (RM 99,999.00) exceeds invoice total (RM 6,620.00).` | **PASS** |

---

## 10. Screenshots of Tables from the Developed System

Run `sql/08_show_all_tables.sql` in Oracle SQL\*Plus or view each table's **Data** tab in Oracle SQL Developer to capture all 12 screenshots:

| # | Table Name | Verified Row Count | Screenshot Caption |
|---|---|---|---|
| 1 | `STAFF` | 12 | Figure 10.1: Populated `STAFF` table (Manager, Supervisors, Admins, Drivers) |
| 2 | `LORRY` | 8 | Figure 10.2: Populated `LORRY` table (Available, On Trip, Maintenance) |
| 3 | `OIL_GRADE` | 3 | Figure 10.3: Populated `OIL_GRADE` table (Grades A, B, C with current rates) |
| 4 | `STORAGE_TANK` | 6 | Figure 10.4: Populated `STORAGE_TANK` table (auto-reconciled stock volumes) |
| 5 | `WORKSHOP` | 12 | Figure 10.5: Populated `WORKSHOP` table (registered Pahang partner workshops) |
| 6 | `BUYER` | 6 | Figure 10.6: Populated `BUYER` table (DOE-licensed recycling plants) |
| 7 | `COLLECTION_TRIP` | 10 | Figure 10.7: Populated `COLLECTION_TRIP` table (Oct–Dec 2026 routes) |
| 8 | `COLLECTION_REQUEST` | 22 | Figure 10.8: Populated `COLLECTION_REQUEST` table (Completed, Assigned, Pending, Cancelled) |
| 9 | `COLLECTION_VOUCHER` | 17 | Figure 10.9: Populated `COLLECTION_VOUCHER` table (Cash and DuitNow QR vouchers) |
| 10 | `VOUCHER_ITEM` | 33 | Figure 10.10: Populated `VOUCHER_ITEM` table (grade-allocated pickup line items) |
| 11 | `SALES_INVOICE` | 8 | Figure 10.11: Populated `SALES_INVOICE` table (Paid, Partially Paid, Unpaid) |
| 12 | `SALES_ITEM` | 18 | Figure 10.12: Populated `SALES_ITEM` table (tank-sourced bulk sale lines) |

---

## 11. Discussion

### 11.1 Problems Faced and How They Were Solved

1. **Cross-Table Business Rules Cannot Be Expressed in SQL `CHECK` Constraints:**  
   Oracle `CHECK` constraints only inspect columns within a single row of one table, so rules such as checking a driver's GDL expiry against `COLLECTION_TRIP.Trip_Date` (BR4), verifying `VOUCHER_ITEM.Grade_ID` matches `STORAGE_TANK.Grade_ID` (BR16), and restricting requests/invoices to `Admin` staff (BR8, BR19) could not be written as table `CHECK` clauses.  
   *Solution:* Implemented modular `BEFORE INSERT OR UPDATE` PL/SQL triggers raising descriptive custom application errors (`ORA-20001` through `ORA-20012`).

2. **Mutating Table Error (`ORA-04091`) on Cash Float & Invoice Total Validation:**  
   Validating BR13 (sum of all `'Cash'` voucher items on a trip ≤ `Cash_Float_Given`) and BR22 (recalculating `SALES_INVOICE.Payment_Status` after line edits) requires querying `VOUCHER_ITEM` or `SALES_ITEM` while rows in that same table are being modified. A standard row-level trigger throws `ORA-04091: table is mutating`.  
   *Solution:* Used Oracle 11g **Compound Triggers** (`TRG_VI_GRADE_AND_FLOAT` and `TRG_SI_STOCK_AND_STATUS`), collecting affected IDs in `BEFORE EACH ROW` and performing cross-row aggregate verification in `AFTER STATEMENT`.

3. **Oracle 11g Syntax Differences (`ROWNUM` Top-N & 30-Character Identifier Limit):**  
   Modern SQL examples using `FETCH FIRST 10 ROWS ONLY` fail on Oracle 11g XE (introduced in Oracle 12c), and constraint or trigger names exceeding 30 characters throw `ORA-00972`.  
   *Solution:* Implemented Top-10 workshop ranking using an ordered inline subquery wrapped with `WHERE ROWNUM <= 10`, and standardized concise naming prefixes (`pk_`, `fk_`, `uk_`, `ck_`, `trg_`, `idx_`) strictly under 30 characters.

4. **Foreign-Key Dependency Ordering Across 12 Tables & Recursive `STAFF`:**  
   Creating, seeding, or dropping tables out of dependency order caused `ORA-00942` (table not found) or `ORA-02291` / `ORA-02449` integrity errors, and inserting drivers before their supervisors violated `FK_STAFF_SUPERVISOR`.  
   *Solution:* Ordered DDL and seed inserts strictly top-down (`Manager` → `Supervisors` → `Admins/Drivers`; parent tables before associative child tables) and wrote `01_drop_schema.sql` in reverse dependency order with `CASCADE CONSTRAINTS PURGE`.

5. **SQL\*Plus Substitution & Continuation Traps (`&` and Trailing `-`) & PL/SQL `DECLARE` Ordering:**  
   During script testing, an ampersand (`&`) inside a `PROMPT` line paused SQL\*Plus waiting for a substitution variable, trailing hyphens (`---`) on a `PROMPT` line swallowed the next `SELECT` statement as a line continuation, and placing variable declarations after a local procedure in PL/SQL raised `PLS-00103`.  
   *Solution:* Added `SET DEFINE OFF` to the header of every SQL script, removed trailing hyphens from `PROMPT` lines, and placed all variable declarations before nested subprograms in `07_verification_tests.sql`.

6. **Avoiding the `SYSDBA` Schema Pitfall During Local Setup:**  
   Connecting `AS SYSDBA` in Oracle logs into the internal `SYS` schema rather than the project user's schema.  
   *Solution:* Created a dedicated `RO_TRADING` account with least-privilege development grants (`CONNECT`, `RESOURCE`, `CREATE VIEW/TRIGGER/SEQUENCE/PROCEDURE`) and verified connectivity cleanly via SID `XE` on port `1521`.

### 11.2 Lessons Learnt (Starter Reflections — Personalize Per Member)

- **Teo Zheng Xi (Leader — 25006885):** Translating real operational pain points gathered in an interview into a normalized 12-table Oracle schema showed how strongly clean 3NF design simplifies downstream queries and prevents duplicate-data anomalies.
- **Chong Pohyi (25006780):** Implementing DDL and DML constraints directly in Oracle 11g highlighted the practical boundary between single-row `CHECK` constraints and cross-table PL/SQL triggers, as well as the discipline required for parent-child FK ordering.
- **Teoh Xi Xian (25006498):** Building the monthly profit query taught me why aggregating child tables inside separate inline subqueries before a `FULL OUTER JOIN` prevents subtle row-multiplication errors in financial reporting.
- **Eugene Ngai Kai Qing (25006875):** Writing Oracle 11g Top-N (`ROWNUM`) and conditional aggregation (`SUM(CASE WHEN ...)`) queries reinforced how derived metrics like remaining cash float and workshop share stay accurate automatically when never stored redundantly.
- **Raye Chan Jun Foong (25006003):** Designing a 21-case positive and negative test suite proved that database testing must deliberately attempt invalid transactions (expired GDLs, maintenance lorries, cash-float overflows, stock overruns) to verify that business rules truly protect data integrity.

---

## Final Submission Checklist (Week 14 — Leader Submission on SPECTRUM)

- [ ] Merge Sections 9, 10, 11 + SQL Developer/SQL\*Plus screenshots into `OCC6-17 WIA2001 Group Report - RO Trading Sdn. Bhd.`
- [ ] Verify **Arial 11**, **Justified alignment**, and all 5 member names & matric numbers
- [ ] Export final comprehensive report as **`OCC6-Group17.pdf`**
- [ ] Complete and attach `submission/Appendix 2(b) - AI Use Declaration Form for Assessments (Students).docx`
- [ ] Complete and submit `submission/Peer Work Group Evaluation Forms.docx` (separately by Leader, per form instructions)
- [ ] Record live Oracle demo video (**≤ 7 minutes**, max **4 best SQL statements**) using `docs/Presentation2_Demo_Runbook.md` and submit/share Drive link with Prof. Ts. Dr. Rafidah binti Md Noor
