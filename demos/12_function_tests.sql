-- File: demos/12_function_tests.sql
-- Part: d
-- Owner: Member 3
-- Account: USER1 (FREEPDB1)
-- Depends on: 05_functions.sql

-- 1. Test fn_avg_fare (valid destination vs destination with no confirmed bookings)
SELECT 
    fn_avg_fare('Dubai')  AS dubai_avg_fare,
    fn_avg_fare('Tokyo')  AS unknown_dest_avg_fare
FROM dual;

-- 2. Test fn_total_fare (passenger with confirmed booking vs passenger with only cancelled/no bookings)
SELECT 
    fn_total_fare(1) AS passenger1_total_fare,
    fn_total_fare(3) AS cancelled_only_passenger_fare,
    fn_total_fare(8) AS no_bookings_passenger_fare
FROM dual;

-- 3. Test fn_most_booked_flight
SELECT fn_most_booked_flight AS most_booked_flight_number
FROM dual;