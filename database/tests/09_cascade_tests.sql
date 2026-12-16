-- =============================================================================
-- [Phase IV] 09_cascade_tests.sql : show what each delete rule does, then roll back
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
SPOOL screenshots/09_cascade_tests.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- A. ON DELETE CASCADE: an expired order with no payment, and its lines
COLUMN b NEW_VALUE v_booking
SELECT MIN(booking_id) AS b FROM bookings bk
WHERE  status = 'EXPIRED'
AND    NOT EXISTS (SELECT 1 FROM payments p WHERE p.booking_id = bk.booking_id);

SELECT COUNT(*) AS items_before FROM booking_items WHERE booking_id = &v_booking;
DELETE FROM bookings WHERE booking_id = &v_booking;
SELECT COUNT(*) AS items_after FROM booking_items WHERE booking_id = &v_booking;
ROLLBACK;

-- B. ON DELETE SET NULL: the performer stays when its home venue goes
INSERT INTO venues (venue_id, venue_name, city, latitude, longitude)
VALUES (9999999, 'Temporary hall', 'Kigali', -1.95, 30.09);
INSERT INTO performers (performer_id, performer_name, short_name, category_id, home_venue_id)
SELECT 99999999, 'Temporary band', 'Temp', category_id, 9999999
FROM   categories WHERE category_code = 'band';

SELECT performer_name, home_venue_id FROM performers WHERE performer_id = 99999999;
DELETE FROM venues WHERE venue_id = 9999999;
SELECT performer_name, home_venue_id FROM performers WHERE performer_id = 99999999;
ROLLBACK;

-- C. NO ACTION: a customer with orders cannot be deleted (expect ORA-02292)
DELETE FROM customers WHERE customer_code = 'CUST-000001';
SELECT COUNT(*) AS customer_still_there FROM customers WHERE customer_code = 'CUST-000001';

-- D. NO ACTION stops a cascade: a paid order cannot be deleted (expect ORA-02292)
DELETE FROM bookings
WHERE  booking_id = (SELECT MIN(booking_id) FROM payments WHERE status = 'COMPLETED');

-- E. No ON UPDATE CASCADE: a referenced key cannot be changed (expect ORA-02292)
UPDATE venues SET venue_id = 9000099 WHERE venue_id = 9000001;
ROLLBACK;

SPOOL OFF
