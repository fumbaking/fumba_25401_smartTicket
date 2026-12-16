-- =============================================================================
-- [Phase V] tests/01_plsql_tests.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Test every procedure and function: normal, edge-case and
--             invalid inputs. Expected vs actual results are printed.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED

-- ── 0. Verify all objects compiled ───────────────────────────────────────────
PROMPT === Object compilation status ===
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name IN (
    'SP_BOOK_TICKETS','SP_RECORD_PAYMENT','SP_CANCEL_BOOKING',
    'SP_SCAN_TICKET','SP_RELEASE_EXPIRED_HOLDS',
    'FN_BOOKING_TOTAL','FN_AVAILABLE_SEATS',
    'FN_OCCUPANCY_PCT','FN_CUSTOMER_TICKET_COUNT',
    'PKG_TICKETING','PKG_GATE','PKG_REPORTS'
)
ORDER BY object_type, object_name;

-- ── Helper: pick a real AVAILABLE ticket for a real event ────────────────────
VARIABLE v_event_id    NUMBER
VARIABLE v_ticket1     NUMBER
VARIABLE v_ticket2     NUMBER
VARIABLE v_customer_id NUMBER

BEGIN
    -- Use the first event that has at least 2 AVAILABLE tickets
    SELECT event_id INTO :v_event_id
    FROM (
        SELECT event_id FROM tickets WHERE status = 'AVAILABLE'
        GROUP BY event_id HAVING COUNT(*) >= 2
        ORDER BY event_id
    ) WHERE ROWNUM = 1;

    SELECT ticket_id INTO :v_ticket1
    FROM (SELECT ticket_id FROM tickets
          WHERE event_id = :v_event_id AND status = 'AVAILABLE'
          ORDER BY ticket_id)
    WHERE ROWNUM = 1;

    SELECT ticket_id INTO :v_ticket2
    FROM (SELECT ticket_id FROM tickets
          WHERE event_id = :v_event_id AND status = 'AVAILABLE'
          AND ticket_id <> :v_ticket1
          ORDER BY ticket_id)
    WHERE ROWNUM = 1;

    SELECT customer_id INTO :v_customer_id
    FROM (SELECT customer_id FROM customers ORDER BY customer_id)
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Test event_id   : ' || :v_event_id);
    DBMS_OUTPUT.PUT_LINE('Test ticket1    : ' || :v_ticket1);
    DBMS_OUTPUT.PUT_LINE('Test ticket2    : ' || :v_ticket2);
    DBMS_OUTPUT.PUT_LINE('Test customer_id: ' || :v_customer_id);
END;
/

-- ── TEST 1: fn_available_seats — normal input ─────────────────────────────────
PROMPT
PROMPT === TEST 1: fn_available_seats (normal) ===
PROMPT Expected: a positive number
DECLARE
    v_cnt NUMBER;
BEGIN
    v_cnt := fn_available_seats(:v_event_id);
    DBMS_OUTPUT.PUT_LINE('Available seats for event ' || :v_event_id || ': ' || v_cnt);
    IF v_cnt > 0 THEN
        DBMS_OUTPUT.PUT_LINE('PASS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — expected > 0');
    END IF;
END;
/

-- ── TEST 2: fn_occupancy_pct — normal input ───────────────────────────────────
PROMPT
PROMPT === TEST 2: fn_occupancy_pct (normal) ===
PROMPT Expected: a number between 0 and 100
DECLARE
    v_pct NUMBER;
BEGIN
    v_pct := fn_occupancy_pct(:v_event_id);
    DBMS_OUTPUT.PUT_LINE('Occupancy % for event ' || :v_event_id || ': ' || v_pct);
    IF v_pct BETWEEN 0 AND 100 THEN
        DBMS_OUTPUT.PUT_LINE('PASS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — value out of range');
    END IF;
END;
/

-- ── TEST 3: fn_customer_ticket_count — before any booking ────────────────────
PROMPT
PROMPT === TEST 3: fn_customer_ticket_count (before booking) ===
PROMPT Expected: 0 or a small number
DECLARE
    v_cnt NUMBER;
BEGIN
    v_cnt := fn_customer_ticket_count(:v_customer_id, :v_event_id);
    DBMS_OUTPUT.PUT_LINE('Existing tickets: ' || v_cnt);
    DBMS_OUTPUT.PUT_LINE('PASS');
END;
/

-- ── TEST 4: sp_book_tickets — normal (1 ticket) ───────────────────────────────
PROMPT
PROMPT === TEST 4: sp_book_tickets — normal, 1 ticket ===
PROMPT Expected: booking created, ticket status = HELD
VARIABLE v_booking_id NUMBER
DECLARE
    v_status tickets.status%TYPE;
BEGIN
    sp_book_tickets(
        p_customer_id => :v_customer_id,
        p_event_id    => :v_event_id,
        p_ticket_ids  => SYS.ODCINUMBERLIST(:v_ticket1),
        p_booking_id  => :v_booking_id
    );
    DBMS_OUTPUT.PUT_LINE('Booking id: ' || :v_booking_id);

    SELECT status INTO v_status FROM tickets WHERE ticket_id = :v_ticket1;
    IF v_status = 'HELD' THEN
        DBMS_OUTPUT.PUT_LINE('PASS — ticket is HELD');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — ticket status is ' || v_status);
    END IF;
END;
/

-- ── TEST 5: fn_booking_total — after booking ──────────────────────────────────
PROMPT
PROMPT === TEST 5: fn_booking_total ===
PROMPT Expected: positive number
DECLARE
    v_total NUMBER;
BEGIN
    v_total := fn_booking_total(:v_booking_id);
    DBMS_OUTPUT.PUT_LINE('Booking total: ' || v_total || ' RWF');
    IF v_total > 0 THEN
        DBMS_OUTPUT.PUT_LINE('PASS');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — total should be > 0');
    END IF;
END;
/

-- ── TEST 6: sp_record_payment — wrong amount (edge case) ─────────────────────
PROMPT
PROMPT === TEST 6: sp_record_payment — wrong amount ===
PROMPT Expected: ORA-20005 payment mismatch error
DECLARE
    v_pay_id payments.payment_id%TYPE;
BEGIN
    sp_record_payment(
        p_booking_id        => :v_booking_id,
        p_method            => 'MOMO',
        p_amount_rwf        => 1,   -- deliberately wrong
        p_payment_reference => 'TEST-WRONG-AMT',
        p_payment_id        => v_pay_id
    );
    DBMS_OUTPUT.PUT_LINE('FAIL — should have raised ORA-20005');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20005 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20005: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected error: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 7: sp_record_payment — correct amount ───────────────────────────────
PROMPT
PROMPT === TEST 7: sp_record_payment — correct amount ===
PROMPT Expected: booking CONFIRMED, ticket SOLD
VARIABLE v_payment_id NUMBER
DECLARE
    v_total      NUMBER;
    v_bk_status  bookings.status%TYPE;
    v_tk_status  tickets.status%TYPE;
BEGIN
    v_total := fn_booking_total(:v_booking_id);
    sp_record_payment(
        p_booking_id        => :v_booking_id,
        p_method            => 'MOMO',
        p_amount_rwf        => v_total,
        p_payment_reference => 'TEST-PAY-' || :v_booking_id,
        p_payment_id        => :v_payment_id
    );
    SELECT status INTO v_bk_status FROM bookings WHERE booking_id = :v_booking_id;
    SELECT status INTO v_tk_status FROM tickets  WHERE ticket_id  = :v_ticket1;

    IF v_bk_status = 'CONFIRMED' AND v_tk_status = 'SOLD' THEN
        DBMS_OUTPUT.PUT_LINE('PASS — booking CONFIRMED, ticket SOLD');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — booking=' || v_bk_status || ' ticket=' || v_tk_status);
    END IF;
END;
/

-- ── TEST 8: sp_scan_ticket — normal admission ─────────────────────────────────
PROMPT
PROMPT === TEST 8: sp_scan_ticket — normal ===
PROMPT Expected: ticket USED, scan result ADMITTED
VARIABLE v_scan_id NUMBER
DECLARE
    v_tk_status  tickets.status%TYPE;
    v_result     gate_scans.scan_result%TYPE;
BEGIN
    sp_scan_ticket(
        p_ticket_id => :v_ticket1,
        p_gate_code => 'GATE-A',
        p_scan_id   => :v_scan_id
    );
    SELECT status INTO v_tk_status FROM tickets    WHERE ticket_id = :v_ticket1;
    SELECT scan_result INTO v_result FROM gate_scans WHERE scan_id = :v_scan_id;

    IF v_tk_status = 'USED' AND v_result = 'ADMITTED' THEN
        DBMS_OUTPUT.PUT_LINE('PASS — ticket USED, scan ADMITTED');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — ticket=' || v_tk_status || ' scan=' || v_result);
    END IF;
END;
/

-- ── TEST 9: sp_scan_ticket — duplicate scan (invalid) ────────────────────────
PROMPT
PROMPT === TEST 9: sp_scan_ticket — duplicate scan ===
PROMPT Expected: ORA-20004 already scanned, scan result DENIED
DECLARE
    v_scan_id2 gate_scans.scan_id%TYPE;
BEGIN
    sp_scan_ticket(
        p_ticket_id => :v_ticket1,
        p_gate_code => 'GATE-A',
        p_scan_id   => v_scan_id2
    );
    DBMS_OUTPUT.PUT_LINE('FAIL — should have raised ORA-20004');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20004 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20004: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 10: sp_cancel_booking — book a second ticket then cancel ─────────────
PROMPT
PROMPT === TEST 10: sp_cancel_booking ===
PROMPT Expected: booking CANCELLED, ticket back to AVAILABLE
VARIABLE v_booking_id2 NUMBER
DECLARE
    v_bk_status bookings.status%TYPE;
    v_tk_status tickets.status%TYPE;
BEGIN
    sp_book_tickets(
        p_customer_id => :v_customer_id,
        p_event_id    => :v_event_id,
        p_ticket_ids  => SYS.ODCINUMBERLIST(:v_ticket2),
        p_booking_id  => :v_booking_id2
    );
    sp_cancel_booking(:v_booking_id2);

    SELECT status INTO v_bk_status FROM bookings WHERE booking_id = :v_booking_id2;
    SELECT status INTO v_tk_status FROM tickets  WHERE ticket_id  = :v_ticket2;

    IF v_bk_status = 'CANCELLED' AND v_tk_status = 'AVAILABLE' THEN
        DBMS_OUTPUT.PUT_LINE('PASS — booking CANCELLED, ticket AVAILABLE');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — booking=' || v_bk_status || ' ticket=' || v_tk_status);
    END IF;
END;
/

-- ── TEST 11: sp_book_tickets — event closed (invalid) ────────────────────────
PROMPT
PROMPT === TEST 11: sp_book_tickets — cancelled event ===
PROMPT Expected: ORA-20003 event closed
DECLARE
    v_bid   bookings.booking_id%TYPE;
    v_eid   events.event_id%TYPE;
    v_tid   tickets.ticket_id%TYPE;
BEGIN
    -- Find a CANCELLED event with an AVAILABLE ticket
    BEGIN
        SELECT e.event_id, t.ticket_id
        INTO   v_eid, v_tid
        FROM   events e JOIN tickets t ON t.event_id = e.event_id
        WHERE  e.status = 'CANCELLED' AND t.status = 'AVAILABLE'
        AND    ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('SKIP — no cancelled event with available ticket in dataset');
            RETURN;
    END;

    sp_book_tickets(
        p_customer_id => :v_customer_id,
        p_event_id    => v_eid,
        p_ticket_ids  => SYS.ODCINUMBERLIST(v_tid),
        p_booking_id  => v_bid
    );
    DBMS_OUTPUT.PUT_LINE('FAIL — should have raised ORA-20003');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20003 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20003: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 12: sp_release_expired_holds — runs without error ───────────────────
PROMPT
PROMPT === TEST 12: sp_release_expired_holds ===
PROMPT Expected: procedure completes without error
BEGIN
    sp_release_expired_holds;
    DBMS_OUTPUT.PUT_LINE('PASS — procedure completed');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('FAIL: ' || SQLERRM);
END;
/

-- ── TEST 13: pkg_ticketing — rollback test ────────────────────────────────────
PROMPT
PROMPT === TEST 13: transaction rollback on bad payment ===
PROMPT Expected: booking stays PENDING after failed payment attempt
DECLARE
    v_bid    bookings.booking_id%TYPE;
    v_tid    tickets.ticket_id%TYPE;
    v_pay_id payments.payment_id%TYPE;
    v_status bookings.status%TYPE;
BEGIN
    -- Find another available ticket
    SELECT ticket_id INTO v_tid
    FROM (SELECT ticket_id FROM tickets
          WHERE event_id = :v_event_id AND status = 'AVAILABLE'
          ORDER BY ticket_id)
    WHERE ROWNUM = 1;

    pkg_ticketing.book_tickets(
        p_customer_id => :v_customer_id,
        p_event_id    => :v_event_id,
        p_ticket_ids  => SYS.ODCINUMBERLIST(v_tid),
        p_booking_id  => v_bid
    );

    BEGIN
        pkg_ticketing.record_payment(
            p_booking_id        => v_bid,
            p_method            => 'CASH',
            p_amount_rwf        => 1,   -- wrong amount
            p_payment_reference => 'TEST-ROLLBACK',
            p_payment_id        => v_pay_id
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    SELECT status INTO v_status FROM bookings WHERE booking_id = v_bid;
    IF v_status = 'PENDING' THEN
        DBMS_OUTPUT.PUT_LINE('PASS — booking still PENDING after failed payment');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — booking status changed to ' || v_status);
    END IF;

    -- Clean up
    pkg_ticketing.cancel_booking(v_bid);
END;
/

PROMPT
PROMPT === All tests complete ===
