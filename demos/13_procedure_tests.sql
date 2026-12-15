-- File: demos/13_procedure_tests.sql
-- Part: e
-- Owner: Member 4
-- Account: USER1 (FREEPDB1)
-- Depends on: 06_procedure.sql

SET SERVEROUTPUT ON;

-- 1. Successful calls filling Flight 5 (SeatCapacity = 2) + caller COMMIT
BEGIN
    create_booking(5, 4);
    DBMS_OUTPUT.PUT_LINE('Success 1: Booked Passenger 4 on Flight 5.');

    create_booking(5, 5);
    DBMS_OUTPUT.PUT_LINE('Success 2: Booked Passenger 5 on Flight 5 (Flight 5 now full).');

    COMMIT;
END;
/

-- 2. Failing call — Rule 1: Flight full (-20001)
BEGIN
    create_booking(5, 6);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected Failure (-20001 Full Flight) -> ' || SQLERRM);
END;
/

-- 3. Failing call — Rule 2: Non-existent Flight (-20002)
BEGIN
    create_booking(999, 4);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected Failure (-20002 Invalid Flight) -> ' || SQLERRM);
END;
/

-- 4. Failing call — Rule 3: Non-existent Passenger (-20003)
BEGIN
    create_booking(1, 999);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Expected Failure (-20003 Invalid Passenger) -> ' || SQLERRM);
END;
/

-- Cleanup test rows on Flight 5 so seed state stays clean before Member 5 runs 10_user2_inserts.sql
DELETE FROM Bookings WHERE FlightID = 5;
DROP SEQUENCE seq_booking;
CREATE SEQUENCE seq_booking START WITH 4 INCREMENT BY 1 NOCACHE;
COMMIT;