-- =============================================================================
-- [Phase VI] triggers/06_security_roles.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Access-control layer.
--             Creates two application roles and one read-only reporting user,
--             then grants the minimum privileges each role needs.
--             All business logic runs through packages/procedures, so
--             direct table DML is never needed by application users.
--
--   Roles
--   -----
--   st_app_role    — the ticketing application: EXECUTE on all packages and
--                    standalone procedures/functions; no direct table DML.
--   st_report_role — the Power BI / reporting layer: SELECT on views only.
--
--   SQL-injection prevention
--   ------------------------
--   All user-facing logic uses bind variables (parameter placeholders) in
--   every SQL statement inside packages and procedures.  No dynamic SQL
--   (EXECUTE IMMEDIATE) is built by concatenating user input.  The one place
--   dynamic SQL is used (sp_release_expired_holds) builds no string from
--   user input.  The read-only reporting user has no EXECUTE privilege, so
--   it cannot call any procedure that could be abused.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

-- ── 1. Application role ───────────────────────────────────────────────────────
BEGIN
    EXECUTE IMMEDIATE 'DROP ROLE st_app_role';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
CREATE ROLE st_app_role;

GRANT EXECUTE ON pkg_ticketing           TO st_app_role;
GRANT EXECUTE ON pkg_gate                TO st_app_role;
GRANT EXECUTE ON pkg_reports             TO st_app_role;
GRANT EXECUTE ON sp_book_tickets         TO st_app_role;
GRANT EXECUTE ON sp_record_payment       TO st_app_role;
GRANT EXECUTE ON sp_cancel_booking       TO st_app_role;
GRANT EXECUTE ON sp_scan_ticket          TO st_app_role;
GRANT EXECUTE ON sp_release_expired_holds TO st_app_role;
GRANT EXECUTE ON fn_booking_total        TO st_app_role;
GRANT EXECUTE ON fn_available_seats      TO st_app_role;
GRANT EXECUTE ON fn_occupancy_pct        TO st_app_role;
GRANT EXECUTE ON fn_customer_ticket_count TO st_app_role;
GRANT EXECUTE ON fn_is_restricted_day    TO st_app_role;

-- ── 2. Reporting role (SELECT on views only) ──────────────────────────────────
BEGIN
    EXECUTE IMMEDIATE 'DROP ROLE st_report_role';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
CREATE ROLE st_report_role;

-- Grant SELECT on the four views created in Phase IV
GRANT SELECT ON vw_event_summary         TO st_report_role;
GRANT SELECT ON vw_booking_summary       TO st_report_role;
GRANT SELECT ON vw_gate_summary          TO st_report_role;
GRANT SELECT ON vw_revenue_by_tier       TO st_report_role;

-- ── 3. Read-only reporting user ───────────────────────────────────────────────
BEGIN
    EXECUTE IMMEDIATE 'DROP USER st_reporter CASCADE';
EXCEPTION WHEN OTHERS THEN NULL;
END;
/
CREATE USER st_reporter
    IDENTIFIED BY "Rep0rter#2026"
    DEFAULT TABLESPACE smartticket_data
    TEMPORARY TABLESPACE smartticket_temp
    QUOTA 0 ON smartticket_data;   -- no storage: read-only

GRANT CREATE SESSION  TO st_reporter;
GRANT st_report_role  TO st_reporter;

-- ── 4. Verify ─────────────────────────────────────────────────────────────────
SELECT grantee, granted_role FROM dba_role_privs
WHERE  grantee IN ('ST_APP_ROLE','ST_REPORT_ROLE','ST_REPORTER')
ORDER  BY grantee, granted_role;

SELECT grantee, privilege, table_name FROM dba_tab_privs
WHERE  grantee IN ('ST_APP_ROLE','ST_REPORT_ROLE')
ORDER  BY grantee, table_name;
