# WIA2001 Database Group Project — OCC6 / Group 17

**Organization:** RO Trading Sdn. Bhd. (Kuantan, Pahang)  
**RDBMS:** Oracle Database 11g Express Edition (11.2.0.2.0) — Schema `RO_TRADING`  
**Group Members:** Teo Zheng Xi (Leader, 25006885) · Chong Pohyi (25006780) · Teoh Xi Xian (25006498) · Eugene Ngai Kai Qing (25006875) · Raye Chan Jun Foong (25006003)

---

## Directory Structure & Role Ownership

| Folder | Contents | Primary Owner |
|---|---|---|
| `sql/` | All executable Oracle 11g SQL scripts (`00`–`08` + `run_all.sql`) | **Role 1** (`00`–`03`), **Role 2** (`04`, `05`, `08`), **Role 3** (`06`, `07`) |
| `sql/apex/` | APEX-ready SQL bundle (`01`–`08`, SQL\*Plus commands stripped) + [APEX_SETUP_GUIDE.md](sql/apex/APEX_SETUP_GUIDE.md) | Everyone collaborating via `apex.oracle.com` |
| `outputs/` | Verified Oracle 11g XE spool logs proving every script runs cleanly (`21/21` tests passed) | **Roles 1–3** |
| `screenshots/` | Capture drop-zones mapped to report sections (`9.1_ddl`, `9.2_dml`, `9.3_queries`, `9.4_testing`, `10_tables`) | **Roles 1–3** → handed to **Role 4** |
| `docs/` | [Report_Sections_9_10_11_Draft.md](docs/Report_Sections_9_10_11_Draft.md) & [Presentation2_Demo_Runbook.md](docs/Presentation2_Demo_Runbook.md) | **Role 4** (Report Lead) & **Role 5** (Video Producer) |
| `reference/` | Assignment brief (`DB_Assignment 2026.doc`) & Week 8 poster/ERD (`DATABASE.png`) | Everyone |
| `submission/` | Official UM forms (`Appendix 2(b)` AI Declaration, `Peer Work Group Evaluation Forms`, `letter to company`) + final `OCC6-Group17.pdf` drop folder | **Role 1** (SPECTRUM & Peer Eval) & **Role 4** (Final PDF) |
| `installers/` | Local Oracle 11g XE installer archive & extracted `DISK1\` *(exclude when sharing to Drive/Git)* | Local setup only |

---

## Quick Start (Local Oracle 11g XE)

- **Connection (SQL Developer / SQL\*Plus):** User `RO_TRADING`, Password `rotrading123`, Host `localhost`, Port `1521`, **SID** `XE`
- **Full clean rebuild & 21-test verification:**
  ```cmd
  sqlplus ro_trading/rotrading123@localhost:1521/xe @C:\PROJECTS\WIA2001DB\sql\run_all.sql
  ```

## Collaboration Option (Oracle APEX Cloud — `apex.oracle.com`)

Teammates who cannot install Oracle 11g XE locally (e.g., macOS users) can share one free **Oracle APEX** workspace (`apex.oracle.com` → **SQL Workshop → SQL Scripts / SQL Commands**) to run `01`–`08` in their browser and capture screenshots:
- Skip `00_setup_user.sql` (APEX provisions the schema automatically).
- Strip SQL\*Plus-only commands (`SET`, `PROMPT`, `COLUMN`, `SPOOL`) when pasting into APEX *SQL Commands*, or upload `02`–`04` as SQL Scripts.
- **Do not** build a full APEX web app for Presentation 2 — the rubric requires showing tables + max 4 SQL statements within 7 minutes.
