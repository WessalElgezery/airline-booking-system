-- File: scripts/05_functions.sql
-- Part: d
-- Owner: Member 3
-- Account: USER1 (FREEPDB1)
-- Depends on: 04_user1_reference_data.sql

-- 1. Average Fare for a given Destination (ignores CANCELLED; returns 0 if none)
CREATE OR REPLACE FUNCTION fn_avg_fare (
    p_destination IN VARCHAR2
) RETURN NUMBER IS
    v_avg_fare NUMBER;
BEGIN
    SELECT NVL(ROUND(AVG(b.Fare), 2), 0) INTO v_avg_fare
    FROM Bookings b
    JOIN Flights f ON b.FlightID = f.FlightID
    WHERE UPPER(f.Destination) = UPPER(p_destination)
      AND b.Status = 'CONFIRMED';

    RETURN v_avg_fare;
END;
/

-- 2. Total Fare paid by a given Passenger (ignores CANCELLED; returns 0 if none)
CREATE OR REPLACE FUNCTION fn_total_fare (
    p_passenger_id IN NUMBER
) RETURN NUMBER IS
    v_total_fare NUMBER;
BEGIN
    SELECT NVL(SUM(Fare), 0) INTO v_total_fare
    FROM Bookings
    WHERE PassengerID = p_passenger_id
      AND Status = 'CONFIRMED';

    RETURN v_total_fare;
END;
/

-- 3. Most booked Flight (returns FlightNumber; tie broken by smallest FlightID; NULL if none)
CREATE OR REPLACE FUNCTION fn_most_booked_flight
RETURN VARCHAR2 IS
    v_flight_num Flights.FlightNumber%TYPE;
BEGIN
    SELECT f.FlightNumber INTO v_flight_num
    FROM Flights f
    JOIN Bookings b ON f.FlightID = b.FlightID
    WHERE b.Status = 'CONFIRMED'
    GROUP BY f.FlightID, f.FlightNumber
    ORDER BY COUNT(*) DESC, f.FlightID ASC
    FETCH FIRST 1 ROW ONLY;

    RETURN v_flight_num;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END;
/