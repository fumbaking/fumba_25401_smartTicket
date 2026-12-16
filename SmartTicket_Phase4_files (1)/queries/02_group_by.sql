-- =============================================================================
-- [Phase IV] 02_group_by.sql : GROUP BY queries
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
SPOOL screenshots/q02_group_by.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- Revenue and orders by region
SELECT c.region, COUNT(*) AS paid_orders, SUM(p.amount_rwf) AS revenue_rwf
FROM   payments p
JOIN   bookings b  ON b.booking_id = p.booking_id
JOIN   customers c ON c.customer_id = b.customer_id
WHERE  p.status = 'COMPLETED'
GROUP  BY c.region
ORDER  BY revenue_rwf DESC;

-- Payment methods used
SELECT method, status, COUNT(*) AS payments, SUM(amount_rwf) AS total_rwf
FROM   payments
GROUP  BY method, status
ORDER  BY method, status;

-- Venues with more than 20 events
SELECT v.venue_name, v.country, COUNT(*) AS events
FROM   events e JOIN venues v ON v.venue_id = e.venue_id
GROUP  BY v.venue_name, v.country
HAVING COUNT(*) > 20
ORDER  BY events DESC;

SPOOL OFF
