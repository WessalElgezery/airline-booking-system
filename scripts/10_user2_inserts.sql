-- File: scripts/10_user2_inserts.sql
-- Part: a (Step 5: 5 valid rows) & k (Trigger Firing)
-- Owner: Member 5
-- Account: USER2 (FREEPDB1)
-- Depends on: 09_user1_grants.sql

-- Insert 5 valid bookings into user1.Bookings (fires AFTER INSERT trigger 5 times)
INSERT INTO user1.Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
VALUES (user1.seq_booking.NEXTVAL, 1, 4, SYSDATE, 8500.00, 'CONFIRMED');

INSERT INTO user1.Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
VALUES (user1.seq_booking.NEXTVAL, 3, 5, SYSDATE, 12000.00, 'CONFIRMED');

INSERT INTO user1.Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
VALUES (user1.seq_booking.NEXTVAL, 4, 6, SYSDATE, 11000.00, 'CONFIRMED');

INSERT INTO user1.Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
VALUES (user1.seq_booking.NEXTVAL, 3, 1, SYSDATE, 12000.00, 'CONFIRMED');

-- 5th valid booking fills Flight 5 (SeatCapacity = 2; 1 more seat left for demo or fills capacity)
INSERT INTO user1.Bookings (BookingID, FlightID, PassengerID, BookingDate, Fare, Status)
VALUES (user1.seq_booking.NEXTVAL, 5, 7, SYSDATE, 5000.00, 'CONFIRMED');

-- Update 1 booking status to trigger an UPDATE entry in Bookings_LOG (Part k)
UPDATE user1.Bookings
SET Status = 'CANCELLED'
WHERE BookingID = 6;

COMMIT;