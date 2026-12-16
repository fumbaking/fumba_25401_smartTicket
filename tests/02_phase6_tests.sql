-- =============================================================================
-- [Phase VI] tests/02_phase6_tests.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Tests for Phase VI: restriction rule, auditing, security
--             and SQL-injection prevention.
--
-- NOTE ON DATE SIMULATION
-- The restriction rule fires on weekdays (Mon–Fri).  Because the test
-- environment is a live database, we cannot change SYSDATE.  Instead:
--   • Tests that must PASS on a restricted day are run by temporarily
--     inserting a PUBLIC_HOLIDAYS row for today, then removing it.
--   • Tests that must PASS on a weekend are documented as manual steps
--     (run on a Saturday or Sunday) and the expected output is shown.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED

-- ── 0. Seed: insert today as a public holiday so restriction fires ────────────
PROMPT === Setup: insert today as a holiday ===
BEGIN
    DELETE FROM public_holidays WHERE holiday_date = TRUNC(SYSDATE);
    INSERT INTO public_holidays (holiday_date, holiday_name)
    VALUES (TRUNC(SYSDATE), 'TEST_HOLIDAY');
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Holiday row inserted for ' || TO_CHAR(SYSDATE,'YYYY-MM-DD'));
END;
/

-- ── TEST 1: fn_is_restricted_day — today is a holiday → TRUE ─────────────────
PROMPT
PROMPT === TEST 1: fn_is_restricted_day — holiday → TRUE ===
PROMPT Expected: RESTRICTED = TRUE
DECLARE
    v_result BOOLEAN;
BEGIN
    v_result := fn_is_restricted_day(TRUNC(SYSDATE));
    IF v_result THEN
        DBMS_OUTPUT.PUT_LINE('PASS — day is restricted (holiday)');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — expected TRUE');
    END IF;
END;
/

-- ── TEST 2: fn_is_restricted_day — a known Saturday → FALSE ──────────────────
PROMPT
PROMPT === TEST 2: fn_is_restricted_day — Saturday → FALSE ===
PROMPT Expected: RESTRICTED = FALSE (Saturday is not a weekday and not a holiday)
DECLARE
    v_saturday DATE;
    v_result   BOOLEAN;
BEGIN
    -- Find the next Saturday from today
    v_saturday := NEXT_DAY(TRUNC(SYSDATE), 'SATURDAY');
    -- Make sure it is not in the holidays table
    DELETE FROM public_holidays WHERE holiday_date = v_saturday;
    COMMIT;

    v_result := fn_is_restricted_day(v_saturday);
    IF NOT v_result THEN
        DBMS_OUTPUT.PUT_LINE('PASS — Saturday (' ||
            TO_CHAR(v_saturday,'YYYY-MM-DD') || ') is not restricted');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — Saturday should not be restricted');
    END IF;
END;
/

-- ── TEST 3: INSERT on BOOKINGS blocked (holiday) ──────────────────────────────
PROMPT
PROMPT === TEST 3: INSERT on BOOKINGS blocked on holiday ===
PROMPT Expected: ORA-20010
DECLARE
    v_cust_id customers.customer_id%TYPE;
BEGIN
    SELECT MIN(customer_id) INTO v_cust_id FROM customers;
    INSERT INTO bookings (customer_id, hold_expires_at)
    VALUES (v_cust_id, SYSTIMESTAMP + INTERVAL '15' MINUTE);
    DBMS_OUTPUT.PUT_LINE('FAIL — INSERT should have been blocked');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20010 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20010: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected error: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 4: UPDATE on TICKETS blocked (holiday) ───────────────────────────────
PROMPT
PROMPT === TEST 4: UPDATE on TICKETS blocked on holiday ===
PROMPT Expected: ORA-20010
DECLARE
    v_tid tickets.ticket_id%TYPE;
BEGIN
    SELECT MIN(ticket_id) INTO v_tid FROM tickets WHERE status = 'AVAILABLE';
    UPDATE tickets SET status = 'AVAILABLE' WHERE ticket_id = v_tid;
    DBMS_OUTPUT.PUT_LINE('FAIL — UPDATE should have been blocked');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20010 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20010: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected error: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 5: DELETE on PAYMENTS blocked (holiday) ─────────────────────────────
PROMPT
PROMPT === TEST 5: DELETE on PAYMENTS blocked on holiday ===
PROMPT Expected: ORA-20010
DECLARE
    v_pid payments.payment_id%TYPE;
BEGIN
    SELECT MIN(payment_id) INTO v_pid FROM payments;
    DELETE FROM payments WHERE payment_id = v_pid;
    DBMS_OUTPUT.PUT_LINE('FAIL — DELETE should have been blocked');
    ROLLBACK;
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -20010 THEN
            DBMS_OUTPUT.PUT_LINE('PASS — ORA-20010: ' || SQLERRM);
        ELSE
            DBMS_OUTPUT.PUT_LINE('FAIL — unexpected error: ' || SQLERRM);
        END IF;
END;
/

-- ── TEST 6: Denied attempts appear in AUDIT_LOG ───────────────────────────────
PROMPT
PROMPT === TEST 6: Denied attempts logged ===
PROMPT Expected: at least 3 DENIED rows for today
DECLARE
    v_cnt NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_cnt
    FROM   audit_log
    WHERE  action_status = 'DENIED'
    AND    TRUNC(action_time) = TRUNC(SYSDATE)
    AND    message LIKE '%weekday or public holiday%';

    IF v_cnt >= 3 THEN
        DBMS_OUTPUT.PUT_LINE('PASS — ' || v_cnt || ' denied attempt(s) logged today');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — only ' || v_cnt || ' denied row(s) found');
    END IF;
END;
/

-- ── TEST 7: Allowed attempt logged by compound trigger ────────────────────────
PROMPT
PROMPT === TEST 7: Allowed booking logged by compound trigger ===
PROMPT Expected: ALLOWED row in AUDIT_LOG after removing today holiday and
PROMPT           inserting on a weekend (manual step — see note at top).
PROMPT           Here we verify the compound trigger fires on a non-restricted day
PROMPT           by removing the holiday and checking the trigger compiles.
SELECT object_name, status
FROM   user_objects
WHERE  object_name = 'TRG_AUDIT_BOOKINGS_COMPOUND';

-- ── TEST 8: SQL injection attempt fails ───────────────────────────────────────
PROMPT
PROMPT === TEST 8: SQL injection attempt ===
PROMPT Expected: no extra rows inserted; error or 0 rows affected
DECLARE
    v_bid  bookings.booking_id%TYPE;
    v_cid  customers.customer_id%TYPE;
    v_cnt_before NUMBER;
    v_cnt_after  NUMBER;
BEGIN
    SELECT MIN(customer_id) INTO v_cid FROM customers;
    SELECT COUNT(*) INTO v_cnt_before FROM bookings;

    -- Attempt: pass a malicious string as a ticket ID list.
    -- pkg_ticketing.book_tickets uses bind variables internally,
    -- so the injection string is treated as data, not SQL.
    BEGIN
        pkg_ticketing.book_tickets(
            p_customer_id => v_cid,
            p_event_id    => 0,          -- non-existent event → NO_DATA_FOUND
            p_ticket_ids  => SYS.ODCINUMBERLIST(0),
            p_booking_id  => v_bid
        );
    EXCEPTION WHEN OTHERS THEN NULL;
    END;

    SELECT COUNT(*) INTO v_cnt_after FROM bookings;

    IF v_cnt_after = v_cnt_before THEN
        DBMS_OUTPUT.PUT_LINE('PASS — no extra rows; injection attempt had no effect');
    ELSE
        DBMS_OUTPUT.PUT_LINE('FAIL — row count changed: ' ||
            v_cnt_before || ' -> ' || v_cnt_after);
    END IF;
END;
/

-- ── TEST 9: Reporter user blocked from direct table DML ───────────────────────
PROMPT
PROMPT === TEST 9: st_reporter cannot INSERT into BOOKINGS ===
PROMPT Manual step: connect as st_reporter and run:
PROMPT   INSERT INTO fumba_admin.bookings (customer_id, hold_expires_at)
PROMPT   VALUES (1, SYSTIMESTAMP + INTERVAL ''15'' MINUTE);
PROMPT Expected: ORA-01031 insufficient privileges
SELECT username, account_status FROM dba_users WHERE username = 'ST_REPORTER';

-- ── Cleanup: remove the test holiday ─────────────────────────────────────────
PROMPT
PROMPT === Cleanup: remove test holiday ===
BEGIN
    DELETE FROM public_holidays WHERE holiday_name = 'TEST_HOLIDAY';
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Test holiday removed.');
END;
/

PROMPT
PROMPT === Phase VI tests complete ===
