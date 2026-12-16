SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE sp_book_tickets (
    p_customer_id  IN  customers.customer_id%TYPE,
    p_event_id     IN  events.event_id%TYPE,
    p_ticket_ids   IN  SYS.ODCINUMBERLIST,
    p_booking_id   OUT bookings.booking_id%TYPE
)
AS
    c_hold_minutes  CONSTANT NUMBER := 15;
    c_max_tickets   CONSTANT NUMBER := 6;

    e_seat_unavailable  EXCEPTION;
    e_limit_exceeded    EXCEPTION;
    e_event_closed      EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_seat_unavailable, -20001);
    PRAGMA EXCEPTION_INIT(e_limit_exceeded,   -20002);
    PRAGMA EXCEPTION_INIT(e_event_closed,     -20003);

    v_event_status  events.status%TYPE;
    v_start_dt      events.start_datetime_utc%TYPE;
    v_ticket_status tickets.status%TYPE;
    v_tier_id       sections.tier_id%TYPE;
    v_price         event_prices.price_rwf%TYPE;
    v_existing_cnt  NUMBER;
BEGIN
    SELECT status, start_datetime_utc
    INTO   v_event_status, v_start_dt
    FROM   events
    WHERE  event_id = p_event_id;

    IF v_event_status IN ('CANCELLED','COMPLETED') OR v_start_dt <= SYSTIMESTAMP THEN
        RAISE_APPLICATION_ERROR(-20003, 'Event is cancelled or has already started');
    END IF;

    SELECT COUNT(*)
    INTO   v_existing_cnt
    FROM   booking_items bi
    JOIN   bookings      b  ON b.booking_id  = bi.booking_id
    JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
    WHERE  b.customer_id = p_customer_id
    AND    t.event_id    = p_event_id
    AND    b.status IN ('PENDING','CONFIRMED');

    IF v_existing_cnt + p_ticket_ids.COUNT > c_max_tickets THEN
        RAISE_APPLICATION_ERROR(-20002,
            'Customer already holds ' || v_existing_cnt ||
            ' ticket(s); adding ' || p_ticket_ids.COUNT ||
            ' would exceed the limit of ' || c_max_tickets);
    END IF;

    INSERT INTO bookings (customer_id, hold_expires_at)
    VALUES (p_customer_id, SYSTIMESTAMP + INTERVAL '1' MINUTE * c_hold_minutes)
    RETURNING booking_id INTO p_booking_id;

    FOR i IN 1 .. p_ticket_ids.COUNT LOOP

        SELECT t.status, s.tier_id
        INTO   v_ticket_status, v_tier_id
        FROM   tickets  t
        JOIN   sections s ON s.section_id = t.section_id
        WHERE  t.ticket_id = p_ticket_ids(i)
        FOR UPDATE NOWAIT;

        IF v_ticket_status <> 'AVAILABLE' THEN
            RAISE_APPLICATION_ERROR(-20001,
                'Seat ' || p_ticket_ids(i) || ' is not available (status: ' || v_ticket_status || ')');
        END IF;

        SELECT price_rwf INTO v_price
        FROM   event_prices
        WHERE  event_id = p_event_id AND tier_id = v_tier_id;

        UPDATE tickets SET status = 'HELD' WHERE ticket_id = p_ticket_ids(i);

        INSERT INTO booking_items (booking_id, ticket_id, price_paid_rwf)
        VALUES (p_booking_id, p_ticket_ids(i), v_price);

    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' created with ' ||
                         p_ticket_ids.COUNT || ' seat(s) held for 15 minutes.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'Event, ticket or price not found: ' || SQLERRM);
    WHEN e_seat_unavailable OR e_limit_exceeded OR e_event_closed THEN
        ROLLBACK; RAISE;
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_book_tickets failed: ' || SQLERRM);
END sp_book_tickets;
/
SHOW ERRORS PROCEDURE sp_book_tickets
