-- File: demos/17_trigger_demo.sql
-- Part: k
-- Owner: Member 6
-- Account: USER1 (FREEPDB1)
-- Depends on: 10_user2_inserts.sql

SELECT LogID, BookingID, ActionType, TO_CHAR(ActionTime, 'YYYY-MM-DD HH24:MI:SS') AS ActionTime
FROM Bookings_LOG
ORDER BY LogID;