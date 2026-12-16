-- =============================================================================
-- [Phase IV] 08_constraint_tests.sql : each statement below must be rejected
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- Start from  : the repository root, so the spool file lands in screenshots/
-- =============================================================================

SET ECHO ON
SET DEFINE ON
SET LINESIZE 200
SET PAGESIZE 200
SET TRIMSPOOL ON
SPOOL screenshots/08_constraint_tests.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- 1. PRIMARY KEY: this date already exists (expect ORA-00001 on PK_PUBLIC_HOLIDAYS)
INSERT INTO public_holidays VALUES (DATE '2027-04-07', 'Duplicate day');

-- 2. FOREIGN KEY: venue -1 does not exist (expect ORA-02291)
INSERT INTO sections (venue_id, section_code, section_name, tier_id)
SELECT -1, 'X1', 'No venue', MIN(tier_id) FROM price_tiers;

-- 3. NOT NULL: a customer needs a code (expect ORA-01400)
INSERT INTO customers (customer_code, region) VALUES (NULL, 'Eastern');

-- 4. UNIQUE: the same seat for the same event (expect ORA-00001 on UQ_TICKETS_SEAT)
INSERT INTO tickets (event_id, section_id, row_label, seat_no)
SELECT event_id, section_id, row_label, seat_no FROM tickets
WHERE  event_id = 99000003 AND ROWNUM = 1;

-- 5. CHECK: negative price (expect ORA-02290 on CK_EVENT_PRICES_PRICE_RWF)
UPDATE event_prices SET price_rwf = -1 WHERE event_id = 99000003;

-- 6. CHECK: event ends before it starts (expect ORA-02290)
UPDATE events SET end_datetime_utc = start_datetime_utc - 1 WHERE event_id = 99000003;

-- 7. CHECK: region outside Rwanda's list (expect ORA-02290)
INSERT INTO customers (customer_code, region) VALUES ('CUST-TEST', 'Nairobi');

-- 8. CHECK: a refused scan with no reason (expect ORA-02290)
INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
SELECT MIN(ticket_id), 'GATE-A', 'DENIED' FROM tickets;

-- 9. Unique index: admit a ticket twice (expect ORA-00001)
INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
SELECT ticket_id, 'GATE-C', 'ADMITTED' FROM gate_scans
WHERE  scan_result = 'ADMITTED' AND ROWNUM = 1;

-- 10. Unique index: pay one order twice (expect ORA-00001)
INSERT INTO payments (booking_id, amount_rwf, payment_reference, status)
SELECT booking_id, 1000, 'TEST-DOUBLE', 'COMPLETED' FROM payments
WHERE  status = 'COMPLETED' AND ROWNUM = 1;

-- 11. Read-only view (expect ORA-42399)
UPDATE vw_available_tickets SET row_label = 'Z';

-- 12. Check option: the row would leave the view (expect ORA-01402)
UPDATE vw_rwanda_scheduled_events SET status = 'CANCELLED' WHERE event_id = 99000003;

-- 13. DEFAULT: country and time_zone are filled in (this one succeeds)
INSERT INTO venues (venue_id, venue_name, city, latitude, longitude)
VALUES (9999999, 'Default test hall', 'Huye', -2.6, 29.74);
SELECT venue_name, country, time_zone FROM venues WHERE venue_id = 9999999;

ROLLBACK;

SPOOL OFF
