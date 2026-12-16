-- =============================================================================
-- [Phase IV] 01_joins.sql : join queries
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
SPOOL screenshots/q01_joins.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- Upcoming events in Rwanda, in Kigali time
SELECT event_name, venue_name, TO_CHAR(local_start,'DD-Mon-YYYY HH24:MI') AS kigali_time
FROM   vw_event_catalogue
WHERE  country = 'RW' AND status = 'SCHEDULED'
ORDER  BY local_start;

-- Recent confirmed orders with their payment method
SELECT b.booking_id, c.customer_code, c.region, e.event_name, p.method, p.amount_rwf
FROM   bookings b
JOIN   customers c ON c.customer_id = b.customer_id
JOIN   payments p  ON p.booking_id = b.booking_id AND p.status = 'COMPLETED'
JOIN   (SELECT DISTINCT i.booking_id, t.event_id FROM booking_items i
        JOIN tickets t ON t.ticket_id = i.ticket_id) x ON x.booking_id = b.booking_id
JOIN   events e    ON e.event_id = x.event_id
ORDER  BY b.booked_at DESC, b.booking_id
FETCH FIRST 15 ROWS ONLY;

SPOOL OFF
