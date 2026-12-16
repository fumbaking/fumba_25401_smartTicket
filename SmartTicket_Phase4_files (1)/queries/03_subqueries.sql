-- =============================================================================
-- [Phase IV] 03_subqueries.sql : subquery examples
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
SPOOL screenshots/q03_subqueries.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- Customers who spent more than the average paying customer
SELECT c.customer_code, c.region, SUM(p.amount_rwf) AS spent_rwf
FROM   customers c
JOIN   bookings b ON b.customer_id = c.customer_id
JOIN   payments p ON p.booking_id = b.booking_id AND p.status = 'COMPLETED'
GROUP  BY c.customer_code, c.region
HAVING SUM(p.amount_rwf) > (SELECT AVG(SUM(p2.amount_rwf))
                            FROM payments p2 JOIN bookings b2 ON b2.booking_id = p2.booking_id
                            WHERE p2.status = 'COMPLETED'
                            GROUP BY b2.customer_id)
ORDER  BY spent_rwf DESC
FETCH FIRST 10 ROWS ONLY;

-- Kigali events where someone tried to reuse a ticket
SELECT e.event_name FROM events e
WHERE  EXISTS (SELECT 1 FROM tickets t JOIN gate_scans g ON g.ticket_id = t.ticket_id
               WHERE t.event_id = e.event_id AND g.scan_result = 'DENIED');

SPOOL OFF
