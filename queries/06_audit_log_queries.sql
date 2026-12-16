-- =============================================================================
-- [Phase VI] queries/06_audit_log_queries.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Audit log analysis queries for Phase VI reporting.
-- =============================================================================
SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
SET SERVEROUTPUT ON

-- ── Q1: All audit entries, newest first ──────────────────────────────────────
PROMPT === Q1: Full audit log (last 50 rows) ===
SELECT audit_id,
       db_user,
       action_type,
       table_name,
       record_key,
       TO_CHAR(action_time,'YYYY-MM-DD HH24:MI:SS') AS action_time,
       action_status,
       SUBSTR(message,1,60) AS message
FROM   audit_log
ORDER  BY action_time DESC
FETCH  FIRST 50 ROWS ONLY;

-- ── Q2: Denied attempts only ──────────────────────────────────────────────────
PROMPT
PROMPT === Q2: Denied attempts ===
SELECT audit_id,
       db_user,
       action_type,
       table_name,
       record_key,
       TO_CHAR(action_time,'YYYY-MM-DD HH24:MI:SS') AS action_time,
       SUBSTR(message,1,80) AS message
FROM   audit_log
WHERE  action_status = 'DENIED'
ORDER  BY action_time DESC;

-- ── Q3: Count of allowed vs denied per table ──────────────────────────────────
PROMPT
PROMPT === Q3: Allowed vs denied per table ===
SELECT table_name,
       action_status,
       COUNT(*) AS attempts
FROM   audit_log
GROUP  BY table_name, action_status
ORDER  BY table_name, action_status;

-- ── Q4: Denied attempts per day (fraud trend) ────────────────────────────────
PROMPT
PROMPT === Q4: Denied attempts per day ===
SELECT TRUNC(action_time) AS attempt_date,
       COUNT(*)            AS denied_count
FROM   audit_log
WHERE  action_status = 'DENIED'
GROUP  BY TRUNC(action_time)
ORDER  BY attempt_date DESC;

-- ── Q5: Weekday/holiday restriction denials ───────────────────────────────────
PROMPT
PROMPT === Q5: Restriction-rule denials (ORA-20010) ===
SELECT audit_id,
       db_user,
       action_type,
       table_name,
       TO_CHAR(action_time,'YYYY-MM-DD DY HH24:MI:SS') AS action_time,
       SUBSTR(message,1,80) AS message
FROM   audit_log
WHERE  action_status = 'DENIED'
AND    message LIKE '%weekday or public holiday%'
ORDER  BY action_time DESC;

-- ── Q6: Activity by database user ────────────────────────────────────────────
PROMPT
PROMPT === Q6: Activity summary by DB user ===
SELECT db_user,
       action_status,
       COUNT(*) AS actions
FROM   audit_log
GROUP  BY db_user, action_status
ORDER  BY db_user, action_status;
