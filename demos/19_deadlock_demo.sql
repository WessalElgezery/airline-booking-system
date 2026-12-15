-- File: demos/19_deadlock_demo.sql
-- Part: j (Deadlock Demonstration: Transaction Table vs Reference Table - General Rules Section 5)
-- Owner: Member 6
-- Accounts: Session 1 (USER1) and Session 2 (USER2)
-- Depends on: 10_user2_inserts.sql

-- [STEP 1: Session 1 (USER1) - Locks row A in Transaction Table (Bookings)]
UPDATE Bookings
SET Fare = 8800.00
WHERE BookingID = 2;

-- [STEP 2: Session 2 (USER2) - Locks row R in Reference Table (Flights)]
UPDATE user1.Flights
SET Price = 10600.00
WHERE FlightID = 6;

-- [STEP 3: Session 1 (USER1) - Tries to update row R in Flights -> Waits]
UPDATE Flights
SET Price = 10700.00
WHERE FlightID = 6;

-- [STEP 4: Session 2 (USER2) - Tries to update row A in Bookings -> Triggers ORA-00060]
UPDATE user1.Bookings
SET Fare = 8900.00
WHERE BookingID = 2;

-- [STEP 5: Capture ORA-00060 error, then run ROLLBACK in BOTH sessions]
ROLLBACK;