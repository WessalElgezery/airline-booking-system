ALTER SESSION SET CONTAINER = FREEPDB1;

-- Kill any active sessions for project users before dropping them
BEGIN
    FOR s IN (
        SELECT sid, serial#
        FROM v$session
        WHERE username IN ('USER2', 'USER1', 'MANAGER_USER')
    ) LOOP
        EXECUTE IMMEDIATE 'ALTER SYSTEM KILL SESSION ''' || s.sid || ',' || s.serial# || ''' IMMEDIATE';
    END LOOP;
END;
/

DROP USER user2 CASCADE;
DROP USER user1 CASCADE;
DROP USER manager_user CASCADE;
DROP ROLE manager_role;