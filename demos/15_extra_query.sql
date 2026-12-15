-- File: demos/15_extra_query.sql
-- Part: g
-- Owner: Member 2
-- Account: USER1 (FREEPDB1)
-- Depends on: 04_user1_reference_data.sql

SELECT 
    f.FlightID,
    f.FlightNumber,
    f.Destination,
    f.SeatCapacity,
    COUNT(b.BookingID) AS SeatsSold,
    (f.SeatCapacity - COUNT(b.BookingID)) AS SeatsRemaining,
    NVL(SUM(b.Fare), 0) AS TotalRevenue
FROM Flights f
LEFT JOIN Bookings b 
    ON f.FlightID = b.FlightID AND b.Status = 'CONFIRMED'
GROUP BY f.FlightID, f.FlightNumber, f.Destination, f.SeatCapacity
ORDER BY f.FlightID;