-- File: scripts/09_user1_grants.sql
-- Part: a (Step 4)
-- Owner: Member 5
-- Account: USER1 (FREEPDB1)
-- Depends on: 08_views.sql

-- SELECT on every project table + GRANT OPTION on reference table
GRANT SELECT ON Flights TO user2 WITH GRANT OPTION;
GRANT SELECT ON Passengers TO user2;
GRANT SELECT ON Bookings TO user2;
GRANT SELECT ON Bookings_LOG TO user2;

-- INSERT & UPDATE on transaction table (Bookings), UPDATE on reference table (Flights) for Part (j)
GRANT INSERT, UPDATE ON Bookings TO user2;
GRANT UPDATE ON Flights TO user2;

-- Sequence & Views access
GRANT SELECT ON seq_booking TO user2;
GRANT SELECT ON V_Bookings_DETAILS TO user2;
GRANT SELECT ON V_Bookings_SUMMARY TO user2;

-- Stored Procedure EXECUTE privilege
GRANT EXECUTE ON create_booking TO user2;