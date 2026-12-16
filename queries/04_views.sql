-- =============================================================================
-- [Phase IV] 04_views.sql : query each view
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
SPOOL screenshots/q04_views.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

SELECT * FROM vw_event_catalogue WHERE country = 'RW' ORDER BY local_start;
SELECT * FROM vw_event_sales WHERE event_id > 99000000 ORDER BY event_id;
SELECT * FROM vw_available_tickets WHERE event_id = 99000003 ORDER BY ticket_id FETCH FIRST 10 ROWS ONLY;
SELECT event_id, event_name, start_datetime_utc FROM vw_rwanda_scheduled_events ORDER BY start_datetime_utc;

SPOOL OFF
