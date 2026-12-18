-- =============================================================================
-- WIA2001 DATABASE GROUP PROJECT - OCC6 / GROUP 17
-- Organization : RO Trading Sdn. Bhd. (Kuantan, Pahang)
-- File         : 00_setup_user.sql
-- Purpose      : Verify Oracle 11g XE environment and create dedicated
--                RO_TRADING application schema with required privileges.
-- Run As       : SYS AS SYSDBA  (sqlplus / as sysdba @00_setup_user.sql)
-- =============================================================================

SET DEFINE OFF
SET SERVEROUTPUT ON
SET LINESIZE 150
SET PAGESIZE 50

PROMPT === 1. Verifying Oracle Database Version ===
SELECT banner FROM v$version;

PROMPT === 2. Creating RO_TRADING Schema User ===
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_count
    FROM   dba_users
    WHERE  username = 'RO_TRADING';

    IF v_count = 0 THEN
        EXECUTE IMMEDIATE 'CREATE USER ro_trading IDENTIFIED BY rotrading123 ' ||
                          'DEFAULT TABLESPACE users ' ||
                          'TEMPORARY TABLESPACE temp ' ||
                          'QUOTA UNLIMITED ON users';
        DBMS_OUTPUT.PUT_LINE('Created user RO_TRADING.');
    ELSE
        EXECUTE IMMEDIATE 'ALTER USER ro_trading IDENTIFIED BY rotrading123 ' ||
                          'ACCOUNT UNLOCK QUOTA UNLIMITED ON users';
        DBMS_OUTPUT.PUT_LINE('User RO_TRADING already exists; password/quota refreshed.');
    END IF;
END;
/

PROMPT === 3. Granting Least-Privilege Development Roles & System Privileges ===
GRANT CONNECT, RESOURCE TO ro_trading;
GRANT CREATE VIEW, CREATE TRIGGER, CREATE SEQUENCE, CREATE PROCEDURE TO ro_trading;

PROMPT === 4. Verifying RO_TRADING Account & Grants ===
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM   dba_users
WHERE  username = 'RO_TRADING';

SELECT grantee, granted_role
FROM   dba_role_privs
WHERE  grantee = 'RO_TRADING'
ORDER BY granted_role;

SELECT grantee, privilege
FROM   dba_sys_privs
WHERE  grantee = 'RO_TRADING'
ORDER BY privilege;

EXIT;
