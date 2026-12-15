-- File: scripts/run_all.sql
-- Master Execution Script (Rebuilds entire Airline Booking System)
-- Owner: Member 1 (Team Leader)
-- Run from: SYS_FREEPDB1 (SQL*Plus / SQLcl / SQL Developer with default path = scripts/)

ALTER SESSION SET CONTAINER = FREEPDB1;

WHENEVER SQLERROR CONTINUE
@00_cleanup.sql

WHENEVER SQLERROR EXIT SQL.SQLCODE
@01_dba_setup.sql

CONNECT manager_user/Mgr_123@localhost:1521/FREEPDB1
@02_manager_setup.sql

CONNECT user1/User1_123@localhost:1521/FREEPDB1
@03_user1_schema.sql
@04_user1_reference_data.sql
@05_functions.sql
@06_procedure.sql
@07_trigger.sql
@08_views.sql
@09_user1_grants.sql

CONNECT user2/User2_123@localhost:1521/FREEPDB1
@10_user2_inserts.sql

PROMPT ======================================================
PROMPT Airline Booking System build completed successfully!
PROMPT ======================================================