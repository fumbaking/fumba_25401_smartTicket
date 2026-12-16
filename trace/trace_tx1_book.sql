-- =============================================================================
-- [Phase VI] trace/trace_tx1_book.sql — Transaction 1: book_tickets
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Traced transaction for TKPROF comparison (TX1).
--             Books one available ticket on a weekend (restriction off).
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED

VARIABLE v_booking_id NUMBER

DECLARE
    v_event_id   events.event_id%TYPE;
    v_ticket_id  tickets.ticket_id%TYPE;
    v_cust_id    customers.customer_id%TYPE;
BEGIN
    SELECT MIN(customer_id) INTO v_cust_id FROM customers;

    SELECT event_id INTO v_event_id
    FROM (SELECT event_id FROM tickets WHERE status = 'AVAILABLE'
          GROUP BY event_id HAVING COUNT(*) >= 1 ORDER BY event_id)
    WHERE ROWNUM = 1;

    SELECT MIN(ticket_id) INTO v_ticket_id
    FROM tickets WHERE event_id = v_event_id AND status = 'AVAILABLE';

    pkg_ticketing.book_tickets(
        p_customer_id => v_cust_id,
        p_event_id    => v_event_id,
        p_ticket_ids  => SYS.ODCINUMBERLIST(v_ticket_id),
        p_booking_id  => :v_booking_id
    );
    DBMS_OUTPUT.PUT_LINE('TX1: booking ' || :v_booking_id || ' created.');

    -- Clean up so the test is repeatable
    pkg_ticketing.cancel_booking(:v_booking_id);
    DBMS_OUTPUT.PUT_LINE('TX1: booking cancelled (cleanup).');
END;
/
