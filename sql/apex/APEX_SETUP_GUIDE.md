# Oracle APEX Collaborative Setup Guide (OCC6 / Group 17)

Use this folder (`sql/apex/`) to share one live **RO Trading Sdn. Bhd.** Oracle database across all 5 group members in the browser via **Oracle APEX** (`https://apex.oracle.com`) — zero local Oracle installation required for teammates.

> **Important:** All scripts in `sql/apex/` have SQL\*Plus-only commands (`SET`, `PROMPT`, `COLUMN`, `SPOOL`, `EXIT`) removed so they run cleanly in **APEX → SQL Workshop → SQL Scripts** and **SQL Commands**. Do **not** run `00_setup_user.sql` in APEX (APEX creates your workspace schema automatically).

---

## Step 1 — One-Time Workspace Setup (Role 1: Group Leader)

1. Go to [https://apex.oracle.com](https://apex.oracle.com) → **Request a Free Workspace** (or sign in to your existing workspace).
2. Create developer accounts for teammates inside **Manage Users and Groups** (or share workspace credentials within the group).
3. Open **SQL Workshop → SQL Scripts → Upload**, then upload and **Run** these scripts in exact order:
   1. `01_apex_drop_schema.sql` *(optional on brand-new workspace; use anytime to reset cleanly)*
   2. `02_apex_create_tables.sql` → Verify **12 tables** created with 0 errors.
   3. `03_apex_alter_triggers_views.sql` → Verify **7 triggers**, **25 indexes**, and **4 views** created with 0 errors.
   4. `04_apex_seed_data.sql` → Verify **155 rows** inserted and all 6 storage tanks auto-reconciled (`T1` 2,200 L → `T6` 500 L).

---

## Step 2 — Role Workflow Inside APEX

- **Role 1 (Lead DBA):**
  - Open **SQL Workshop → Object Browser → Tables / Triggers / Views** or **SQL Scripts → Results** to capture DDL screenshots into `screenshots/9.1_ddl/`.
- **Role 2 (DML & Data Engineer):**
  - Run `05_apex_dml_demo.sql` in **SQL Scripts** (runs inside one transaction and rolls back at the end so the baseline dataset stays clean) and capture DML screenshots into `screenshots/9.2_dml/`.
  - Open **Object Browser → Tables → `<Table Name>` → Data** (or run `08_apex_show_all_tables.sql`) to capture crisp grid screenshots of all **12 populated tables** into `screenshots/10_tables/`.
- **Role 3 (Queries & QA Testing Lead):**
  - Paste individual queries (`Q1`–`Q14`) from `06_apex_queries_reports.sql` into **SQL Workshop → SQL Commands** (or run the full script in **SQL Scripts**) and save output screenshots into `screenshots/9.3_queries/`.
  - Upload and run `07_apex_verification_tests.sql` in **SQL Scripts** → confirm `VERIFICATION SUMMARY: 21 PASSED, 0 FAILED` and save screenshots into `screenshots/9.4_testing/`.
- **Role 5 (Video & Demo Producer):**
  - Remember the rubric: **≤ 7 minutes, live Oracle demo, few tables + max 4 Best SQL statements (`Q11`, `Q12`, `Q8`, `Q13`)**. Do **not** build an APEX web app UI for the demo.

---

## Tip for APEX SQL Commands (Single-Query Execution)

- In **SQL Commands**, paste **one** query at a time (e.g., `Q11` for Monthly Profit) and click **Run** — APEX renders a clean tabular grid ideal for report screenshots and video recording.
- Avoid running `05_apex_dml_demo.sql` line-by-line with *Autocommit* enabled unless you re-run `01` → `04` afterward to restore the canonical seed data.
