-- File: demos/20_dictionary_system.sql
-- Part: a (System & Object Privileges Proof)
-- Owner: Member 1
-- Account: SYS (FREEPDB1)
-- Depends on: 09_user1_grants.sql

ALTER SESSION SET CONTAINER = FREEPDB1;

SELECT grantee, privilege, admin_option 
FROM dba_sys_privs 
WHERE grantee IN ('MANAGER_USER', 'MANAGER_ROLE', 'USER1', 'USER2')
ORDER BY grantee, privilege;

SELECT grantee, granted_role, admin_option 
FROM dba_role_privs 
WHERE grantee IN ('MANAGER_USER', 'MANAGER_ROLE', 'USER1', 'USER2');

SELECT role, privilege, admin_option 
FROM role_sys_privs 
WHERE role = 'MANAGER_ROLE';

SELECT grantee, owner, table_name, privilege, grantable 
FROM dba_tab_privs 
WHERE grantee IN ('MANAGER_ROLE', 'USER1', 'USER2')
ORDER BY grantee, table_name, privilege;