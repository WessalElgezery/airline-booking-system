-- File: demos/11_alter_user_session.sql
-- Part: c
-- Owner: Member 1
-- Account: MANAGER_USER (FREEPDB1)
-- Depends on: 02_manager_setup.sql

ALTER USER user2 ACCOUNT LOCK;
ALTER USER user2 ACCOUNT UNLOCK;

SELECT username, sid, serial#
FROM v$session
WHERE sid = SYS_CONTEXT('USERENV', 'SID');