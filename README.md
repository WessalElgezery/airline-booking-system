# Airline Booking System — Oracle Database Project

A multi-user **Airline Booking System** built on **Oracle Database (`FREEPDB1`)** using SQL and PL/SQL. The project implements role-based access control, relational schema design with domain/referential integrity constraints, analytical functions, concurrency-safe booking procedures, cursor-driven reporting, complex views, automated row-level DML auditing, and multi-session locking/deadlock demonstrations.

---

## Table of Contents
1. [System Architecture & Security Model](#1-system-architecture--security-model)
2. [Database Schema](#2-database-schema)
3. [Repository Structure](#3-repository-structure)
4. [Prerequisites & Connection Setup](#4-prerequisites--connection-setup)
5. [Execution Order](#5-execution-order)
6. [Features & Demonstration Scenarios](#6-features--demonstration-scenarios)
7. [Team Responsibilities & Grading Breakdown](#7-team-responsibilities--grading-breakdown)

---

## 1. System Architecture & Security Model

All database accounts, roles, and schema objects live inside the pluggable database **`FREEPDB1`** across a three-tier privilege separation model:

| Account / Role | Type | Responsibilities & Privileges |
| :--- | :--- | :--- |
| **`SYS`** | PDB Administrator | Initializes `FREEPDB1`, creates `manager_role` and `manager_user`, grants `SELECT` on `SYS.V_$SESSION` and `SYS.DBA_WAITERS`, and queries system-wide Data Dictionary views. |
| **`MANAGER_ROLE`** | Custom Role | Holds `CREATE SESSION`, `CREATE USER`, `ALTER USER`, `GRANT ANY PRIVILEGE`, and read access on `V_$SESSION` / `DBA_WAITERS`. |
| **`MANAGER_USER`** | Database Manager | Assigned `manager_role`; provisions `user1` and `user2`, grants direct system privileges and tablespace quota to `user1`, and manages account states (`LOCK` / `UNLOCK`). |
| **`USER1`** | Schema & Object Owner | Receives `CREATE SESSION WITH ADMIN OPTION` (delegating `CREATE SESSION` to `user2`) and direct DDL privileges (`CREATE TABLE`, `SEQUENCE`, `VIEW`, `PROCEDURE`, `TRIGGER`). Owns all project objects and grants granular object privileges to `user2`. |
| **`USER2`** | Application / Clerk User | Owns no objects; accesses `user1`'s tables, sequences, views, and stored procedure via explicit schema prefixes (`user1.<object>`). Holds `SELECT ON Flights WITH GRANT OPTION` plus `UPDATE` on `Bookings` and `Flights`. |

---

## 2. Database Schema

### Tables & Constraints
* **`Flights`** *(Reference Table)*
  * `FlightID` (`NUMBER`, `PRIMARY KEY`)
  * `FlightNumber` (`VARCHAR2(20)`, `NOT NULL`)
  * `Destination` (`VARCHAR2(50)`, `NOT NULL`)
  * `Price` (`NUMBER(10,2)`, `NOT NULL`, `CHECK (Price > 0)`)
  * `SeatCapacity` (`NUMBER(4)`, `NOT NULL`, `CHECK (SeatCapacity > 0)`)
  * `FlightDate` (`DATE`, `NOT NULL` — includes departure time)
  * `UNIQUE (FlightNumber, FlightDate)`
* **`Passengers`** *(Reference Table)*
  * `PassengerID` (`NUMBER`, `PRIMARY KEY`)
  * `Name` (`VARCHAR2(100)`, `NOT NULL`)
  * `Phone` (`VARCHAR2(20)`, `NOT NULL`, `UNIQUE`, `CHECK (REGEXP_LIKE(Phone, '^[0-9+]{8,15}$'))`)
* **`Bookings`** *(Transaction Table)*
  * `BookingID` (`NUMBER`, `PRIMARY KEY`)
  * `FlightID` (`NUMBER`, `NOT NULL`, `FOREIGN KEY -> Flights(FlightID)`)
  * `PassengerID` (`NUMBER`, `NOT NULL`, `FOREIGN KEY -> Passengers(PassengerID)`)
  * `BookingDate` (`DATE`, `DEFAULT SYSDATE`, `NOT NULL`)
  * `Fare` (`NUMBER(10,2)`, `NOT NULL`, `CHECK (Fare > 0)`)
  * `Status` (`VARCHAR2(10)`, `DEFAULT 'CONFIRMED'`, `NOT NULL`, `CHECK (Status IN ('CONFIRMED', 'CANCELLED'))`)
* **`Bookings_LOG`** *(Audit Table)*
  * `LogID` (`NUMBER`, `PRIMARY KEY`)
  * `BookingID` (`NUMBER`, `NOT NULL` — intentionally omits FK so audit records survive booking deletions)
  * `ActionType` (`VARCHAR2(10)`, `NOT NULL`, `CHECK (ActionType IN ('INSERT', 'UPDATE'))`)
  * `ActionTime` (`TIMESTAMP`, `DEFAULT SYSTIMESTAMP`, `NOT NULL`)

### Sequences & Indexes
* **Sequences (`START WITH 1 INCREMENT BY 1 NOCACHE`):** `seq_flight`, `seq_passenger`, `seq_booking`, `seq_booking_log`
* **Foreign Key Indexes:** `idx_bookings_flight` on `Bookings(FlightID)`, `idx_bookings_passenger` on `Bookings(PassengerID)`

---

## 3. Repository Structure

```text
airline-project/
├── README.md
├── scripts/
│   ├── 00_cleanup.sql                 # Drops user2, user1, manager_user, and manager_role (SYS)
│   ├── 01_dba_setup.sql               # Creates manager_role & manager_user in FREEPDB1 (SYS)
│   ├── 02_manager_setup.sql           # Creates user1 & user2, grants system privs & quota (MANAGER_USER / USER1)
│   ├── 03_user1_schema.sql            # Creates sequences, tables, constraints, and FK indexes (USER1)
│   ├── 04_user1_reference_data.sql    # Seeds 6 flights, 8 passengers, and 3 baseline bookings (USER1)
│   ├── 05_functions.sql               # Creates fn_avg_fare, fn_total_fare, fn_most_booked_flight (USER1)
│   ├── 06_procedure.sql               # Creates concurrency-safe create_booking procedure (USER1)
│   ├── 07_trigger.sql                 # Creates AFTER INSERT OR UPDATE audit trigger trg_bookings_log (USER1)
│   ├── 08_views.sql                   # Creates V_Bookings_DETAILS and V_Bookings_SUMMARY views (USER1)
│   ├── 09_user1_grants.sql            # Grants object privileges & GRANT OPTION to user2 (USER1)
│   ├── 10_user2_inserts.sql           # Inserts 5 valid bookings & updates 1 status as user2 (USER2)
│   └── run_all.sql                    # Master automated build script (SYS)
└── demos/
    ├── 11_alter_user_session.sql      # ALTER USER lock/unlock + V$SESSION SID/SERIAL# check (MANAGER_USER)
    ├── 12_function_tests.sql          # Unit tests for all 3 functions via DUAL (USER1)
    ├── 13_procedure_tests.sql         # Success & validation-failure tests (-20001..-20003) (USER1)
    ├── 14_report_block.sql            # Cursor FOR LOOP + IF/ELSIF reservation status report (USER1)
    ├── 15_extra_query.sql             # LEFT JOIN capacity & revenue summary per flight (USER1)
    ├── 16_views_demo.sql              # Queries V_Bookings_DETAILS and V_Bookings_SUMMARY (USER2)
    ├── 17_trigger_demo.sql            # Verifies INSERT and UPDATE audit entries in Bookings_LOG (USER1)
    ├── 18_blocking_demo.sql           # 3-session row-lock blocking & V$SESSION diagnosis (USER1/USER2/MANAGER)
    ├── 19_deadlock_demo.sql           # 2-session cross-table deadlock reproducing ORA-00060 (USER1/USER2)
    └── 20_dictionary_system.sql       # Data Dictionary proof of roles, privileges & options (SYS)
```

---

## 4. Prerequisites & Connection Setup

* **Database:** Oracle Database 12c / 21c / 23ai / 26ai Free (`localhost:1521/FREEPDB1`)
* **Client:** Oracle SQL Developer, SQLcl, or SQL*Plus

Configure four connections targeting **Service Name `FREEPDB1`**:

| Connection Name | Username | Password | Role |
| :--- | :--- | :--- | :--- |
| `SYS_FREEPDB1` | `sys` | `<your_sys_password>` | `SYSDBA` |
| `MANAGER_FREEPDB1` | `manager_user` | `Mgr_123` | `Default` |
| `USER1_FREEPDB1` | `user1` | `User1_123` | `Default` |
| `USER2_FREEPDB1` | `user2` | `User2_123` | `Default` |

---

## 5. Execution Order

### Option A: Automated Build (SQL*Plus / SQLcl)
From inside the `scripts/` directory, connect as `SYS` (`sys@localhost:1521/FREEPDB1 as sysdba`) and run:
```sql
@run_all.sql
```

### Option B: Step-by-Step Build (SQL Developer Worksheets)
Run the scripts in the exact sequence below using **Run Script (`F5`)**:

1. **`SYS_FREEPDB1`:** `scripts/00_cleanup.sql` *(optional reset)* $\rightarrow$ `scripts/01_dba_setup.sql`
2. **`MANAGER_FREEPDB1`:** `scripts/02_manager_setup.sql` *(user creation & `USER1` grants)*
3. **`USER1_FREEPDB1`:** `GRANT CREATE SESSION TO user2;` $\rightarrow$ `03_user1_schema.sql` $\rightarrow$ `04_user1_reference_data.sql` $\rightarrow$ `05_functions.sql` $\rightarrow$ `06_procedure.sql` $\rightarrow$ `07_trigger.sql` $\rightarrow$ `08_views.sql` $\rightarrow$ `09_user1_grants.sql`
4. **`USER2_FREEPDB1`:** `scripts/10_user2_inserts.sql`

---

## 6. Features & Demonstration Scenarios

| Criterion | Demo Script | Account(s) | What It Demonstrates |
| :--- | :--- | :--- | :--- |
| **A** | `demos/20_dictionary_system.sql` | `SYS` | Queries `DBA_SYS_PRIVS`, `DBA_ROLE_PRIVS`, `ROLE_SYS_PRIVS`, and `DBA_TAB_PRIVS` verifying `ADMIN_OPTION = 'YES'` and `GRANTABLE = 'YES'`. |
| **C** | `demos/11_alter_user_session.sql` | `MANAGER_USER` | Locks and unlocks `user2`, then displays the Manager's active `USERNAME`, `SID`, and `SERIAL#` via `V$SESSION`. |
| **D** | `demos/12_function_tests.sql` | `USER1` | Evaluates `fn_avg_fare`, `fn_total_fare` (with `NVL` zero handling), and `fn_most_booked_flight` (tie-broken by smallest `FlightID`) via `DUAL`. |
| **E** | `demos/13_procedure_tests.sql` | `USER1` | Tests `create_booking` with `SELECT ... FOR UPDATE` row locking, caller-controlled `COMMIT`/`ROLLBACK`, and custom errors `-20001` (full flight), `-20002` (invalid flight), and `-20003` (invalid passenger). |
| **F** | `demos/14_report_block.sql` | `USER1` | Uses `SET SERVEROUTPUT ON`, a `Cursor FOR LOOP` over a 3-table join, and `IF / ELSIF` to label bookings as `'Seat reserved'` or `'Cancelled'`. |
| **G** | `demos/15_extra_query.sql` | `USER1` | Uses `LEFT JOIN ... ON ... AND Status = 'CONFIRMED'` to report capacity, seats sold, remaining seats, and revenue across all flights. |
| **H** | `demos/16_views_demo.sql` | `USER2` | Queries `user1.V_Bookings_DETAILS` (3-table join) and `user1.V_Bookings_SUMMARY` (bookings & revenue grouped by `Destination`). |
| **I** | `demos/18_blocking_demo.sql` | `USER1`, `USER2`, `MANAGER_USER` | Reproduces row-level lock contention on `Bookings`, inspects `USERNAME`, `SID`, `SERIAL#`, `EVENT` (`enq: TX - row lock contention`), and `BLOCKING_SESSION`, then resolves via `COMMIT`. |
| **J** | `demos/19_deadlock_demo.sql` | `USER1`, `USER2` | Reproduces a circular cross-table lock between `Bookings` and `Flights`, triggering `ORA-00060: deadlock detected while waiting for resource`, followed by `ROLLBACK` in both sessions. |
| **K** | `demos/17_trigger_demo.sql` | `USER1` | Displays automated `'INSERT'` and `'UPDATE'` audit rows captured in `Bookings_LOG` by `trg_bookings_log`. |

---

## 7. Team Responsibilities & Grading Breakdown

| Member & Role | Assigned Files | Cover Sheet Criteria | Practical Marks (out of 12) |
| :--- | :--- | :--- | :---: |
| **Member 1**<br>*Database Security, Account Setup & Master Integration* | `00_cleanup.sql`, `01_dba_setup.sql`, `02_manager_setup.sql`, `run_all.sql`, `11_alter_user_session.sql`, `20_dictionary_system.sql` | **A** (Steps 1–3: `1.00`), **C** (`0.50`) | **1.50** |
| **Member 2**<br>*Database Schema, Seed Data & Join Query* | `03_user1_schema.sql`, `04_user1_reference_data.sql`, `15_extra_query.sql` | **B** (`1.00`), **G** (`0.50`) | **1.50** |
| **Member 3**<br>*PL/SQL Functions & Unit Testing* | `05_functions.sql`, `12_function_tests.sql` | **D** (`1.50`) | **1.50** |
| **Member 4**<br>*Stored Procedure & Concurrency-Safe Validation* | `06_procedure.sql`, `13_procedure_tests.sql` | **E** (`1.50`) | **1.50** |
| **Member 5**<br>*Object Privileges, Data Entry & Cursor Reporting* | `09_user1_grants.sql`, `10_user2_inserts.sql`, `14_report_block.sql` | **A** (Steps 4–5: `1.00`), **F** (`1.00`) | **2.00** |
| **Member 6**<br>*Views, Audit Trigger & Concurrency Demos (Blocking & Deadlock)* | `07_trigger.sql`, `08_views.sql`, `16_views_demo.sql`, `17_trigger_demo.sql`, `18_blocking_demo.sql`, `19_deadlock_demo.sql` | **H** (`1.00`), **I** (`1.00`), **J** (`1.00`), **K** (`1.00`) | **4.00** |
