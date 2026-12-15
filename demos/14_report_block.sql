-- File: demos/14_report_block.sql
-- Part: f
-- Owner: Member 5
-- Account: USER1 (FREEPDB1)
-- Depends on: 10_user2_inserts.sql

SET SERVEROUTPUT ON;

DECLARE
    CURSOR c_bookings_report IS
        SELECT 
            p.Name AS PassengerName,
            f.FlightNumber,
            f.Destination,
            TO_CHAR(b.BookingDate, 'YYYY-MM-DD') AS BookDate,
            b.Fare,
            b.Status
        FROM Bookings b
        JOIN Passengers p ON b.PassengerID = p.PassengerID
        JOIN Flights f    ON b.FlightID = f.FlightID
        ORDER BY b.BookingID;

    v_status_label VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================================================================');
    DBMS_OUTPUT.PUT_LINE('PASSENGER       | FLIGHT  | DESTINATION | BOOKING DATE | FARE       | RAW STATUS | LABEL');
    DBMS_OUTPUT.PUT_LINE('==============================================================================================');

    FOR rec IN c_bookings_report LOOP
        IF rec.Status = 'CONFIRMED' THEN
            v_status_label := 'Seat reserved';
        ELSIF rec.Status = 'CANCELLED' THEN
            v_status_label := 'Cancelled';
        ELSE
            v_status_label := 'Unknown';
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(rec.PassengerName, 15) || ' | ' ||
            RPAD(rec.FlightNumber, 7)   || ' | ' ||
            RPAD(rec.Destination, 11)   || ' | ' ||
            RPAD(rec.BookDate, 12)      || ' | ' ||
            TO_CHAR(rec.Fare, '99,990.00') || ' | ' ||
            RPAD(rec.Status, 10)        || ' | ' ||
            v_status_label
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================================================================');
END;
/