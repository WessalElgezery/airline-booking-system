-- File: scripts/08_views.sql
-- Part: h
-- Owner: Member 6
-- Account: USER1 (FREEPDB1)
-- Depends on: 04_user1_reference_data.sql

-- 1. Detailed View: Bookings with Passenger Name, Flight Number, Destination and FlightDate
CREATE OR REPLACE VIEW V_Bookings_DETAILS AS
SELECT 
    b.BookingID,
    p.Name        AS PassengerName,
    p.Phone       AS PassengerPhone,
    f.FlightNumber,
    f.Destination,
    f.FlightDate,
    b.BookingDate,
    b.Fare,
    b.Status
FROM Bookings b
JOIN Passengers p ON b.PassengerID = p.PassengerID
JOIN Flights f    ON b.FlightID = f.FlightID;

-- 2. Summary View: Number of confirmed bookings and total Fare per Destination
CREATE OR REPLACE VIEW V_Bookings_SUMMARY AS
SELECT 
    f.Destination,
    COUNT(b.BookingID) AS TotalBookings,
    NVL(SUM(b.Fare), 0) AS TotalFare
FROM Flights f
LEFT JOIN Bookings b 
    ON f.FlightID = b.FlightID AND b.Status = 'CONFIRMED'
GROUP BY f.Destination;