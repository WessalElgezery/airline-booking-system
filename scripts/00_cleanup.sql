-- File: scripts/00_cleanup.sql
-- Part: Setup / Cleanup
-- Owner: Member 1
-- Account: SYS (FREEPDB1)
-- Depends on: None

ALTER SESSION SET CONTAINER = FREEPDB1;

DROP USER user2 CASCADE;
DROP USER user1 CASCADE;
DROP USER manager_user CASCADE;
DROP ROLE manager_role;