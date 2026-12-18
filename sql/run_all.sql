-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : run_all.sql
-- Purpose      : Master rebuild & full verification script for RO_TRADING.
--                Run from SQL*Plus:
--                  sqlplus ro_trading/rotrading123@localhost:1521/xe @C:\PROJECTS\WIA2001DB\sql\run_all.sql
-- =============================================================================

SET DEFINE OFF
SET LINESIZE 180
SET PAGESIZE 100

@C:\PROJECTS\WIA2001DB\sql\01_drop_schema.sql
@C:\PROJECTS\WIA2001DB\sql\02_create_tables.sql
@C:\PROJECTS\WIA2001DB\sql\03_alter_and_triggers.sql
@C:\PROJECTS\WIA2001DB\sql\04_seed_data.sql
@C:\PROJECTS\WIA2001DB\sql\05_dml_operations.sql
@C:\PROJECTS\WIA2001DB\sql\06_queries_and_reports.sql
@C:\PROJECTS\WIA2001DB\sql\07_verification_tests.sql
@C:\PROJECTS\WIA2001DB\sql\08_show_all_tables.sql
