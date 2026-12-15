-- File: demos/16_views_demo.sql
-- Part: h
-- Owner: Member 6
-- Account: USER2 (FREEPDB1)
-- Depends on: 10_user2_inserts.sql

SELECT * FROM user1.V_Bookings_DETAILS ORDER BY BookingID;

SELECT * FROM user1.V_Bookings_SUMMARY ORDER BY Destination;