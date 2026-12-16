-- =============================================================================
-- [Phase V] packages/01_pkg_ticketing.sql  — spec + body
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Groups all booking, payment and cancellation logic.
--             Private helper p_log_audit is hidden from other users.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

-- ── Package spec ─────────────────────────────────────────────────────────────
CREATE OR REPLACE PACKAGE pkg_ticketing AS

    -- Public constants
    c_max_tickets   CONSTANT NUMBER := 6;
    c_hold_minutes  CONSTANT NUMBER := 15;

    -- Public exceptions
    e_seat_unavailable  EXCEPTION;
    e_limit_exceeded    EXCEPTION;
    e_event_closed      EXCEPTION;
    e_payment_mismatch  EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_seat_unavailable, -20001);
    PRAGMA EXCEPTION_INIT(e_limit_exceeded,   -20002);
    PRAGMA EXCEPTION_INIT(e_event_closed,     -20003);
    PRAGMA EXCEPTION_INIT(e_payment_mismatch, -20005);

    -- Public subprograms
    PROCEDURE book_tickets (
        p_customer_id  IN  customers.customer_id%TYPE,
        p_event_id     IN  events.event_id%TYPE,
        p_ticket_ids   IN  SYS.ODCINUMBERLIST,
        p_booking_id   OUT bookings.booking_id%TYPE
    );

    PROCEDURE record_payment (
        p_booking_id        IN  bookings.booking_id%TYPE,
        p_method            IN  payments.method%TYPE,
        p_amount_rwf        IN  payments.amount_rwf%TYPE,
        p_payment_reference IN  payments.payment_reference%TYPE,
        p_payment_id        OUT payments.payment_id%TYPE
    );

    PROCEDURE cancel_booking (
        p_booking_id IN bookings.booking_id%TYPE
    );

    FUNCTION booking_total (
        p_booking_id IN bookings.booking_id%TYPE
    ) RETURN NUMBER;

    FUNCTION customer_ticket_count (
        p_customer_id IN customers.customer_id%TYPE,
        p_event_id    IN events.event_id%TYPE
    ) RETURN NUMBER;

END pkg_ticketing;
/
SHOW ERRORS PACKAGE pkg_ticketing

-- ── Package body ─────────────────────────────────────────────────────────────
CREATE OR REPLACE PACKAGE BODY pkg_ticketing AS

    -- Private: write one audit row using an autonomous transaction
    PROCEDURE p_log_audit (
        p_action  IN audit_log.action_type%TYPE,
        p_table   IN audit_log.table_name%TYPE,
        p_key     IN audit_log.record_key%TYPE,
        p_status  IN audit_log.action_status%TYPE,
        p_msg     IN audit_log.message%TYPE
    ) AS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
        VALUES (p_action, p_table, p_key, p_status, p_msg);
        COMMIT;
    END p_log_audit;

    -- ── book_tickets ──────────────────────────────────────────────────────────
    PROCEDURE book_tickets (
        p_customer_id  IN  customers.customer_id%TYPE,
        p_event_id     IN  events.event_id%TYPE,
        p_ticket_ids   IN  SYS.ODCINUMBERLIST,
        p_booking_id   OUT bookings.booking_id%TYPE
    ) AS
        v_event_status  events.status%TYPE;
        v_start_dt      events.start_datetime_utc%TYPE;
        v_ticket_status tickets.status%TYPE;
        v_tier_id       sections.tier_id%TYPE;
        v_price         event_prices.price_rwf%TYPE;
        v_existing_cnt  NUMBER;
    BEGIN
        SELECT status, start_datetime_utc
        INTO   v_event_status, v_start_dt
        FROM   events WHERE event_id = p_event_id;

        IF v_event_status IN ('CANCELLED','COMPLETED') OR v_start_dt <= SYSTIMESTAMP THEN
            p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_event_id), 'DENIED', 'Event closed');
            RAISE_APPLICATION_ERROR(-20003, 'Event is cancelled or has already started');
        END IF;

        SELECT COUNT(*) INTO v_existing_cnt
        FROM   booking_items bi
        JOIN   bookings b ON b.booking_id = bi.booking_id
        JOIN   tickets  t ON t.ticket_id  = bi.ticket_id
        WHERE  b.customer_id = p_customer_id
        AND    t.event_id    = p_event_id
        AND    b.status IN ('PENDING','CONFIRMED');

        IF v_existing_cnt + p_ticket_ids.COUNT > c_max_tickets THEN
            p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_customer_id), 'DENIED', 'Ticket limit exceeded');
            RAISE_APPLICATION_ERROR(-20002,
                'Adding ' || p_ticket_ids.COUNT || ' ticket(s) would exceed the limit of ' || c_max_tickets);
        END IF;

        INSERT INTO bookings (customer_id, hold_expires_at)
        VALUES (p_customer_id, SYSTIMESTAMP + INTERVAL '1' MINUTE * c_hold_minutes)
        RETURNING booking_id INTO p_booking_id;

        FOR i IN 1 .. p_ticket_ids.COUNT LOOP
            SELECT t.status, s.tier_id
            INTO   v_ticket_status, v_tier_id
            FROM   tickets t JOIN sections s ON s.section_id = t.section_id
            WHERE  t.ticket_id = p_ticket_ids(i)
            FOR UPDATE NOWAIT;

            IF v_ticket_status <> 'AVAILABLE' THEN
                p_log_audit('BOOK','TICKETS', TO_CHAR(p_ticket_ids(i)), 'DENIED', 'Seat unavailable');
                RAISE_APPLICATION_ERROR(-20001, 'Seat ' || p_ticket_ids(i) || ' is not available');
            END IF;

            SELECT price_rwf INTO v_price
            FROM   event_prices WHERE event_id = p_event_id AND tier_id = v_tier_id;

            UPDATE tickets SET status = 'HELD' WHERE ticket_id = p_ticket_ids(i);

            INSERT INTO booking_items (booking_id, ticket_id, price_paid_rwf)
            VALUES (p_booking_id, p_ticket_ids(i), v_price);
        END LOOP;

        p_log_audit('BOOK','BOOKINGS', TO_CHAR(p_booking_id), 'ALLOWED',
                    p_ticket_ids.COUNT || ' seat(s) held');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' created.');

    EXCEPTION
        WHEN e_seat_unavailable OR e_limit_exceeded OR e_event_closed THEN
            ROLLBACK; RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'book_tickets failed: ' || SQLERRM);
    END book_tickets;

    -- ── record_payment ────────────────────────────────────────────────────────
    PROCEDURE record_payment (
        p_booking_id        IN  bookings.booking_id%TYPE,
        p_method            IN  payments.method%TYPE,
        p_amount_rwf        IN  payments.amount_rwf%TYPE,
        p_payment_reference IN  payments.payment_reference%TYPE,
        p_payment_id        OUT payments.payment_id%TYPE
    ) AS
        v_status bookings.status%TYPE;
        v_total  NUMBER;
    BEGIN
        SELECT status INTO v_status FROM bookings
        WHERE booking_id = p_booking_id FOR UPDATE NOWAIT;

        IF v_status <> 'PENDING' THEN
            RAISE_APPLICATION_ERROR(-20005, 'Booking ' || p_booking_id || ' is not PENDING');
        END IF;

        v_total := booking_total(p_booking_id);

        IF p_amount_rwf <> v_total THEN
            p_log_audit('PAYMENT','PAYMENTS', TO_CHAR(p_booking_id), 'DENIED',
                        'Mismatch: paid=' || p_amount_rwf || ' total=' || v_total);
            RAISE_APPLICATION_ERROR(-20005,
                'Amount ' || p_amount_rwf || ' does not match total ' || v_total);
        END IF;

        INSERT INTO payments (booking_id, method, amount_rwf, payment_reference, status)
        VALUES (p_booking_id, p_method, p_amount_rwf, p_payment_reference, 'COMPLETED')
        RETURNING payment_id INTO p_payment_id;

        UPDATE bookings SET status = 'CONFIRMED' WHERE booking_id = p_booking_id;

        UPDATE tickets SET status = 'SOLD'
        WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id);

        p_log_audit('PAYMENT','PAYMENTS', TO_CHAR(p_payment_id), 'ALLOWED', 'Payment confirmed');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Payment ' || p_payment_id || ' confirmed.');

    EXCEPTION
        WHEN e_payment_mismatch THEN ROLLBACK; RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'record_payment failed: ' || SQLERRM);
    END record_payment;

    -- ── cancel_booking ────────────────────────────────────────────────────────
    PROCEDURE cancel_booking (
        p_booking_id IN bookings.booking_id%TYPE
    ) AS
        v_status   bookings.status%TYPE;
        v_released NUMBER;
    BEGIN
        SELECT status INTO v_status FROM bookings
        WHERE booking_id = p_booking_id FOR UPDATE NOWAIT;

        IF v_status NOT IN ('PENDING','CONFIRMED') THEN
            RAISE_APPLICATION_ERROR(-20099,
                'Booking ' || p_booking_id || ' cannot be cancelled (status: ' || v_status || ')');
        END IF;

        UPDATE tickets SET status = 'AVAILABLE'
        WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id)
        AND    status IN ('HELD','SOLD');
        v_released := SQL%ROWCOUNT;

        UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = p_booking_id;

        UPDATE payments SET status = 'REFUND_PENDING'
        WHERE  booking_id = p_booking_id AND status = 'COMPLETED';

        p_log_audit('CANCEL','BOOKINGS', TO_CHAR(p_booking_id), 'ALLOWED',
                    v_released || ' seat(s) released');
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' cancelled.');

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'cancel_booking failed: ' || SQLERRM);
    END cancel_booking;

    -- ── booking_total ─────────────────────────────────────────────────────────
    FUNCTION booking_total (
        p_booking_id IN bookings.booking_id%TYPE
    ) RETURN NUMBER AS
        v_total NUMBER;
    BEGIN
        SELECT NVL(SUM(price_paid_rwf), 0) INTO v_total
        FROM   booking_items WHERE booking_id = p_booking_id;
        RETURN v_total;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'booking_total failed: ' || SQLERRM);
    END booking_total;

    -- ── customer_ticket_count ─────────────────────────────────────────────────
    FUNCTION customer_ticket_count (
        p_customer_id IN customers.customer_id%TYPE,
        p_event_id    IN events.event_id%TYPE
    ) RETURN NUMBER AS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count
        FROM   booking_items bi
        JOIN   bookings b ON b.booking_id = bi.booking_id
        JOIN   tickets  t ON t.ticket_id  = bi.ticket_id
        WHERE  b.customer_id = p_customer_id
        AND    t.event_id    = p_event_id
        AND    b.status IN ('PENDING','CONFIRMED');
        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'customer_ticket_count failed: ' || SQLERRM);
    END customer_ticket_count;

END pkg_ticketing;
/
SHOW ERRORS PACKAGE BODY pkg_ticketing
