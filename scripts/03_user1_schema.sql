-- File: scripts/03_user1_schema.sql
-- Part: b
-- Owner: Member 2
-- Account: USER1 (FREEPDB1)
-- Depends on: 02_manager_setup.sql

-- 1. Sequences
CREATE SEQUENCE seq_flight START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_passenger START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_booking START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_booking_log START WITH 1 INCREMENT BY 1 NOCACHE;

-- 2. Tables
CREATE TABLE Flights (
    FlightID NUMBER PRIMARY KEY,
    FlightNumber VARCHAR2(20) NOT NULL,
    Destination VARCHAR2(50) NOT NULL,
    Price NUMBER(10,2) NOT NULL CHECK (Price > 0),
    SeatCapacity NUMBER(4) NOT NULL CHECK (SeatCapacity > 0),
    FlightDate DATE NOT NULL,
    CONSTRAINT uq_flight_num_date UNIQUE (FlightNumber, FlightDate)
);

CREATE TABLE Passengers (
    PassengerID NUMBER PRIMARY KEY,
    Name VARCHAR2(100) NOT NULL,
    Phone VARCHAR2(20) NOT NULL UNIQUE,
    CONSTRAINT chk_passenger_phone CHECK (REGEXP_LIKE(Phone, '^[0-9+]{8,15}$'))
);

CREATE TABLE Bookings (
    BookingID NUMBER PRIMARY KEY,
    FlightID NUMBER NOT NULL,
    PassengerID NUMBER NOT NULL,
    BookingDate DATE DEFAULT SYSDATE NOT NULL,
    Fare NUMBER(10,2) NOT NULL CHECK (Fare > 0),
    Status VARCHAR2(10) DEFAULT 'CONFIRMED' NOT NULL CHECK (Status IN ('CONFIRMED', 'CANCELLED')),
    CONSTRAINT fk_bookings_flight FOREIGN KEY (FlightID) REFERENCES Flights(FlightID),
    CONSTRAINT fk_bookings_passenger FOREIGN KEY (PassengerID) REFERENCES Passengers(PassengerID)
);

CREATE TABLE Bookings_LOG (
    LogID NUMBER PRIMARY KEY,
    BookingID NUMBER NOT NULL,
    ActionType VARCHAR2(10) NOT NULL CHECK (ActionType IN ('INSERT', 'UPDATE')),
    ActionTime TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
);

-- 3. Indexes on Foreign Keys
CREATE INDEX idx_bookings_flight ON Bookings(FlightID);
CREATE INDEX idx_bookings_passenger ON Bookings(PassengerID);