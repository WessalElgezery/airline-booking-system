-- File: scripts/06_procedure.sql
-- Part: e
-- Owner: Member 4
-- Account: USER1 (FREEPDB1)
-- Depends on: 04_user1_reference_data.sql

CREATE OR REPLACE PROCEDURE create_booking (
    p_flight_id    IN NUMBER,
    p_passenger_id IN NUMBER
) IS
    v_price        Flights.Price%TYPE;
    v_capacity     Flights.SeatCapacity%TYPE;
    v_pass_exists  NUMBER;
    v_booked_count NUMBER;
BEGIN
    -- 1. Lock flight row & verify flight exists (-20002)
    BEGIN
        SELECT Price, SeatCapacity INTO v_price, v_capacity
        FROM Flights
        WHERE FlightID = p_flight_id
        FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20002, 'Booking failed: Flight ID ' || p_flight_id || ' does not exist.');
    END;

    -- 2. Verify passenger exists (-20003)
    SELECT COUNT(*) INTO v_pass_exists
    FROM Passengers
    WHERE PassengerID = p_passenger_id;

    IF v_pass_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Booking failed: Passenger ID ' || p_passenger_id || ' does not exist.');
    END IF;

    -- 3. Check confirmed bookings count against SeatCapacity (-20001)
    SELECT COUNT(*) INTO v_booked_count
    FROM Bookings
    WHERE FlightID = p_flight_id
      AND Status = 'CONFIRMED';

    IF v_booked_count >= v_capacity THEN
        RAISE_APPLICATION_ERROR(-20001, 'Booking failed: Flight ID ' || p_flight_id || ' has reached full seat capacity.');
    END IF;

    -- 4. Insert confirmed booking copying Flights.Price (caller handles COMMIT/ROLLBACK)
    INSERT INTO Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
    VALUES (seq_booking.NEXTVAL, p_flight_id, p_passenger_id, SYSDATE, v_price, 'CONFIRMED');
END;
/