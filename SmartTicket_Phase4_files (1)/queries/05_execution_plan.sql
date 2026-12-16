-- =============================================================================
-- [Phase IV] 05_execution_plan.sql : one query, before and after its index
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
SPOOL screenshots/q05_execution_plan.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

-- Search an event by name in any letter case
DROP INDEX idx_events_event_name;

EXPLAIN PLAN FOR
SELECT event_id, event_name FROM events WHERE UPPER(event_name) = 'SAMPLE: KIGALI YEAR-END CONCERT';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

CREATE INDEX idx_events_event_name ON events (UPPER(event_name)) TABLESPACE smartticket_idx;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'EVENTS', cascade => TRUE)

EXPLAIN PLAN FOR
SELECT event_id, event_name FROM events WHERE UPPER(event_name) = 'SAMPLE: KIGALI YEAR-END CONCERT';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

SPOOL OFF
