-- File: scripts/07_trigger.sql
-- Part: k
-- Owner: Member 6
-- Account: USER1 (FREEPDB1)
-- Depends on: 03_user1_schema.sql

CREATE OR REPLACE TRIGGER trg_bookings_log
AFTER INSERT OR UPDATE ON Bookings
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO Bookings_LOG (LogID, BookingID, ActionType, ActionTime)
        VALUES (seq_booking_log.NEXTVAL, :NEW.BookingID, 'INSERT', SYSTIMESTAMP);
    ELSIF UPDATING THEN
        INSERT INTO Bookings_LOG (LogID, BookingID, ActionType, ActionTime)
        VALUES (seq_booking_log.NEXTVAL, :NEW.BookingID, 'UPDATE', SYSTIMESTAMP);
    END IF;
END;
/