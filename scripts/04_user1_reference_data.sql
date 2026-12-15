-- File: scripts/04_user1_reference_data.sql
-- Part: b
-- Owner: Member 2
-- Account: USER1 (FREEPDB1)
-- Depends on: 03_user1_schema.sql

-- 1. Flights (IDs 1 to 6)
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS701', 'Dubai',  8500.00,  4, TO_DATE('2026-12-10 09:30', 'YYYY-MM-DD HH24:MI'));
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS702', 'Dubai',  9200.00,  5, TO_DATE('2026-12-15 14:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS805', 'London', 12000.00, 4, TO_DATE('2026-12-12 08:15', 'YYYY-MM-DD HH24:MI'));
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS910', 'Paris',  11000.00, 5, TO_DATE('2026-12-18 16:45', 'YYYY-MM-DD HH24:MI'));
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS115', 'Jeddah', 5000.00,  2, TO_DATE('2026-12-20 07:00', 'YYYY-MM-DD HH24:MI'));
INSERT INTO Flights VALUES (seq_flight.NEXTVAL, 'MS220', 'Rome',   10500.00, 6, TO_DATE('2026-12-22 11:20', 'YYYY-MM-DD HH24:MI'));

-- 2. Passengers (IDs 1 to 8)
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Omar Hassan',   '01012345601');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Mona Adel',     '01012345602');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Ali Samir',     '01012345603');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Sara Khaled',   '01012345604');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Ahmed Fawzy',   '01012345605');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Nour Ibrahim',  '01012345606');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Hoda Mostafa',  '01012345607');
INSERT INTO Passengers VALUES (seq_passenger.NEXTVAL, 'Youssef Tarek', '01012345608');

-- 3. Bookings 1 to 3 (Loaded by USER1)
INSERT INTO Bookings VALUES (seq_booking.NEXTVAL, 1, 1, TO_DATE('2026-11-01 10:00', 'YYYY-MM-DD HH24:MI'), 8500.00, 'CONFIRMED');
INSERT INTO Bookings VALUES (seq_booking.NEXTVAL, 1, 2, TO_DATE('2026-11-02 11:30', 'YYYY-MM-DD HH24:MI'), 8500.00, 'CONFIRMED');
INSERT INTO Bookings VALUES (seq_booking.NEXTVAL, 2, 3, TO_DATE('2026-11-03 15:00', 'YYYY-MM-DD HH24:MI'), 9200.00, 'CANCELLED');

COMMIT;