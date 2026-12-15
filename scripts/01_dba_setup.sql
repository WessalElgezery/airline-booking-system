-- File: scripts/01_dba_setup.sql
-- Part: a (Step 1)
-- Owner: Member 1
-- Account: SYS (FREEPDB1)
-- Depends on: 00_cleanup.sql

ALTER SESSION SET CONTAINER = FREEPDB1;

CREATE ROLE manager_role;
GRANT CREATE SESSION, CREATE USER, ALTER USER, GRANT ANY PRIVILEGE TO manager_role;
GRANT SELECT ON SYS.V_$SESSION TO manager_role;
GRANT SELECT ON SYS.DBA_WAITERS TO manager_role;

CREATE USER manager_user IDENTIFIED BY Mgr_123;
GRANT manager_role TO manager_user;