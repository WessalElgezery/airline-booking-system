-- File: demos/18_blocking_demo.sql
-- Part: i (Blocking Demonstration - General Rules Section 5)
-- Owner: Member 6
-- Accounts: Session A (USER1), Session B (USER2), Session C (MANAGER_USER)
-- Depends on: 10_user2_inserts.sql

-- [STEP 1: Session A (USER1) - Updates row 1 of Bookings without committing]
UPDATE Bookings
SET Fare = 8600.00
WHERE BookingID = 1;

-- [STEP 2: Session B (USER2) - Updates the same row and blocks (waits)]
UPDATE user1.Bookings
SET Fare = 8700.00
WHERE BookingID = 1;

-- [STEP 3: Session C (MANAGER_USER) - Identifies Blocker and Waiter with EVENT]
SELECT
    w.username         AS waiting_user,
    w.sid              AS waiting_sid,
    w.serial#          AS waiting_serial,
    w.event            AS wait_event,
    w.blocking_session AS blocker_sid,
    b.username         AS blocker_user,
    b.sid              AS blocker_sid_confirm,
    b.serial#          AS blocker_serial
FROM v$session w
JOIN v$session b
    ON w.blocking_session = b.sid
WHERE w.blocking_session IS NOT NULL;

-- [STEP 4: Session A (USER1) - Issues COMMIT so Session B's update completes]
COMMIT;

-- [STEP 5: Session B (USER2) - Commits its completed update]
COMMIT;