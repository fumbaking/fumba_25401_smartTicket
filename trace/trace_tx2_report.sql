-- =============================================================================
-- [Phase VI] trace/trace_tx2_report.sql — Transaction 2: revenue rank report
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Traced transaction for TKPROF comparison (TX2).
--             Runs the revenue-rank report for the first venue that has
--             confirmed bookings.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED

DECLARE
    v_venue_id venues.venue_id%TYPE;
BEGIN
    SELECT MIN(e.venue_id) INTO v_venue_id
    FROM   bookings b
    JOIN   booking_items bi ON bi.booking_id = b.booking_id
    JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
    JOIN   events        e  ON e.event_id    = t.event_id
    WHERE  b.status = 'CONFIRMED';

    DBMS_OUTPUT.PUT_LINE('TX2: revenue rank for venue ' || v_venue_id);
    pkg_reports.print_event_revenue_rank(v_venue_id);
END;
/
