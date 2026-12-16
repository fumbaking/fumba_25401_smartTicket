# Phase V & VI — PL/SQL Development and Advanced Programming

**Student:** FUMBA Huriro | **ID:** 25401 | **Group:** B | **Project:** SmartTicket

---

## Phase V — What each object does

### `fn_booking_total(p_booking_id)`

Adds up `price_paid_rwf` for every item in a booking and returns the total in RWF. Returns 0 if the booking has no items. Called by `sp_record_payment` to verify the payment amount.

```sql
CREATE OR REPLACE FUNCTION fn_booking_total (
    p_booking_id IN bookings.booking_id%TYPE
) RETURN NUMBER AS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(price_paid_rwf), 0) INTO v_total
    FROM   booking_items WHERE booking_id = p_booking_id;
    RETURN v_total;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099,
            'fn_booking_total failed for booking ' || p_booking_id || ': ' || SQLERRM);
END fn_booking_total;
```

---

### `fn_available_seats(p_event_id, p_tier_id)`

Counts AVAILABLE tickets for an event. Pass `p_tier_id => NULL` to get the total across all tiers, or a specific tier id to filter by tier. Used by the booking UI and the dashboard occupancy widget.

```sql
CREATE OR REPLACE FUNCTION fn_available_seats (
    p_event_id IN events.event_id%TYPE,
    p_tier_id  IN price_tiers.tier_id%TYPE DEFAULT NULL
) RETURN NUMBER AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   tickets t JOIN sections s ON s.section_id = t.section_id
    WHERE  t.event_id = p_event_id AND t.status = 'AVAILABLE'
    AND    (p_tier_id IS NULL OR s.tier_id = p_tier_id);
    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_available_seats failed: ' || SQLERRM);
END fn_available_seats;
```

---

### `fn_occupancy_pct(p_event_id)`

Returns the percentage of seats that are SOLD or USED out of all tickets for the event. Returns 0 if the event has no tickets. Used by the dashboard to show how close an event is to selling out.

```sql
CREATE OR REPLACE FUNCTION fn_occupancy_pct (
    p_event_id IN events.event_id%TYPE
) RETURN NUMBER AS
    v_sold NUMBER; v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total FROM tickets WHERE event_id = p_event_id;
    IF v_total = 0 THEN RETURN 0; END IF;
    SELECT COUNT(*) INTO v_sold FROM tickets
    WHERE  event_id = p_event_id AND status IN ('SOLD','USED');
    RETURN ROUND(v_sold / v_total * 100, 2);
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_occupancy_pct failed: ' || SQLERRM);
END fn_occupancy_pct;
```

---

### `fn_customer_ticket_count(p_customer_id, p_event_id)`

Returns how many tickets a customer currently holds (PENDING or CONFIRMED bookings) for a specific event. Used inside `sp_book_tickets` to enforce the 6-ticket anti-scalping limit.

```sql
CREATE OR REPLACE FUNCTION fn_customer_ticket_count (
    p_customer_id IN customers.customer_id%TYPE,
    p_event_id    IN events.event_id%TYPE
) RETURN NUMBER AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   booking_items bi
    JOIN   bookings b ON b.booking_id = bi.booking_id
    JOIN   tickets  t ON t.ticket_id  = bi.ticket_id
    WHERE  b.customer_id = p_customer_id AND t.event_id = p_event_id
    AND    b.status IN ('PENDING','CONFIRMED');
    RETURN v_count;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_customer_ticket_count failed: ' || SQLERRM);
END fn_customer_ticket_count;
```

---

### `sp_book_tickets(p_customer_id, p_event_id, p_ticket_ids, p_booking_id)`

A customer picks seats and calls this procedure. It checks the event has not started or been cancelled, checks the customer is under the 6-ticket limit, creates a booking row with a 15-minute expiry, locks each requested ticket with `FOR UPDATE NOWAIT`, confirms it is AVAILABLE, looks up the price for its tier, marks it HELD and adds it to the booking. Everything commits as one unit. If any seat is already taken the whole booking rolls back.

```sql
CREATE OR REPLACE PROCEDURE sp_book_tickets (
    p_customer_id  IN  customers.customer_id%TYPE,
    p_event_id     IN  events.event_id%TYPE,
    p_ticket_ids   IN  SYS.ODCINUMBERLIST,
    p_booking_id   OUT bookings.booking_id%TYPE
) AS
    c_hold_minutes CONSTANT NUMBER := 15;
    c_max_tickets  CONSTANT NUMBER := 6;
    v_event_status events.status%TYPE;
    v_start_dt     events.start_datetime_utc%TYPE;
    v_ticket_status tickets.status%TYPE;
    v_tier_id      sections.tier_id%TYPE;
    v_price        event_prices.price_rwf%TYPE;
    v_existing_cnt NUMBER;
BEGIN
    SELECT status, start_datetime_utc INTO v_event_status, v_start_dt
    FROM   events WHERE event_id = p_event_id;

    IF v_event_status IN ('CANCELLED','COMPLETED') OR v_start_dt <= SYSTIMESTAMP THEN
        RAISE_APPLICATION_ERROR(-20003, 'Event is cancelled or has already started');
    END IF;

    SELECT COUNT(*) INTO v_existing_cnt
    FROM   booking_items bi JOIN bookings b ON b.booking_id = bi.booking_id
    JOIN   tickets t ON t.ticket_id = bi.ticket_id
    WHERE  b.customer_id = p_customer_id AND t.event_id = p_event_id
    AND    b.status IN ('PENDING','CONFIRMED');

    IF v_existing_cnt + p_ticket_ids.COUNT > c_max_tickets THEN
        RAISE_APPLICATION_ERROR(-20002, 'Ticket limit of ' || c_max_tickets || ' exceeded');
    END IF;

    INSERT INTO bookings (customer_id, hold_expires_at)
    VALUES (p_customer_id, SYSTIMESTAMP + INTERVAL '1' MINUTE * c_hold_minutes)
    RETURNING booking_id INTO p_booking_id;

    FOR i IN 1 .. p_ticket_ids.COUNT LOOP
        SELECT t.status, s.tier_id INTO v_ticket_status, v_tier_id
        FROM   tickets t JOIN sections s ON s.section_id = t.section_id
        WHERE  t.ticket_id = p_ticket_ids(i) FOR UPDATE NOWAIT;

        IF v_ticket_status <> 'AVAILABLE' THEN
            RAISE_APPLICATION_ERROR(-20001, 'Seat ' || p_ticket_ids(i) || ' is not available');
        END IF;

        SELECT price_rwf INTO v_price FROM event_prices
        WHERE  event_id = p_event_id AND tier_id = v_tier_id;

        UPDATE tickets SET status = 'HELD' WHERE ticket_id = p_ticket_ids(i);
        INSERT INTO booking_items (booking_id, ticket_id, price_paid_rwf)
        VALUES (p_booking_id, p_ticket_ids(i), v_price);
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' created.');
EXCEPTION
    WHEN OTHERS THEN ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_book_tickets failed: ' || SQLERRM);
END sp_book_tickets;
```

---

### `sp_record_payment(p_booking_id, p_method, p_amount_rwf, p_payment_reference, p_payment_id)`

Called after the customer pays. Locks the booking, checks it is still PENDING, calls `fn_booking_total` to get the exact amount owed, and rejects the payment if the amount does not match to the last franc. When correct it inserts a COMPLETED payment, flips the booking to CONFIRMED and marks every ticket SOLD. If anything fails the whole operation rolls back.

```sql
CREATE OR REPLACE PROCEDURE sp_record_payment (
    p_booking_id        IN  bookings.booking_id%TYPE,
    p_method            IN  payments.method%TYPE,
    p_amount_rwf        IN  payments.amount_rwf%TYPE,
    p_payment_reference IN  payments.payment_reference%TYPE,
    p_payment_id        OUT payments.payment_id%TYPE
) AS
    v_booking_status bookings.status%TYPE;
    v_total          NUMBER;
BEGIN
    SELECT status INTO v_booking_status FROM bookings
    WHERE  booking_id = p_booking_id FOR UPDATE NOWAIT;

    IF v_booking_status <> 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20005, 'Booking ' || p_booking_id || ' is not PENDING');
    END IF;

    v_total := fn_booking_total(p_booking_id);

    IF p_amount_rwf <> v_total THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Amount paid ' || p_amount_rwf || ' does not match total ' || v_total);
    END IF;

    INSERT INTO payments (booking_id, method, amount_rwf, payment_reference, status)
    VALUES (p_booking_id, p_method, p_amount_rwf, p_payment_reference, 'COMPLETED')
    RETURNING payment_id INTO p_payment_id;

    UPDATE bookings SET status = 'CONFIRMED' WHERE booking_id = p_booking_id;
    UPDATE tickets SET status = 'SOLD'
    WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Payment ' || p_payment_id || ' confirmed.');
EXCEPTION
    WHEN OTHERS THEN ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_record_payment failed: ' || SQLERRM);
END sp_record_payment;
```

---

### `sp_cancel_booking(p_booking_id)`

Cancels a PENDING or CONFIRMED booking. Sets every HELD or SOLD ticket back to AVAILABLE, marks the booking CANCELLED, and flags any completed payment as REFUND_PENDING. All three updates commit together.

```sql
CREATE OR REPLACE PROCEDURE sp_cancel_booking (
    p_booking_id IN bookings.booking_id%TYPE
) AS
    v_booking_status bookings.status%TYPE;
    v_released       NUMBER := 0;
BEGIN
    SELECT status INTO v_booking_status FROM bookings
    WHERE  booking_id = p_booking_id FOR UPDATE NOWAIT;

    IF v_booking_status NOT IN ('PENDING','CONFIRMED') THEN
        RAISE_APPLICATION_ERROR(-20099,
            'Booking ' || p_booking_id || ' cannot be cancelled (status: ' || v_booking_status || ')');
    END IF;

    UPDATE tickets SET status = 'AVAILABLE'
    WHERE  ticket_id IN (SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id)
    AND    status IN ('HELD','SOLD');
    v_released := SQL%ROWCOUNT;

    UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = p_booking_id;
    UPDATE payments SET status = 'REFUND_PENDING'
    WHERE  booking_id = p_booking_id AND status = 'COMPLETED';

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' cancelled. ' || v_released || ' seat(s) released.');
EXCEPTION
    WHEN OTHERS THEN ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_cancel_booking failed: ' || SQLERRM);
END sp_cancel_booking;
```

---

### `sp_scan_ticket(p_ticket_id, p_gate_code, p_scan_id)`

Used at the gate. Checks the ticket status: if USED it writes a DENIED scan with reason ALREADY_USED and raises an error, blocking re-entry. If SOLD it marks it USED and writes an ADMITTED scan. Any other status is denied with reason NOT_SOLD.

```sql
CREATE OR REPLACE PROCEDURE sp_scan_ticket (
    p_ticket_id IN  tickets.ticket_id%TYPE,
    p_gate_code IN  gate_scans.gate_code%TYPE,
    p_scan_id   OUT gate_scans.scan_id%TYPE
) AS
    v_status tickets.status%TYPE;
BEGIN
    SELECT status INTO v_status FROM tickets
    WHERE  ticket_id = p_ticket_id FOR UPDATE NOWAIT;

    IF v_status = 'USED' THEN
        INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
        VALUES (p_ticket_id, p_gate_code, 'DENIED', 'ALREADY_USED') RETURNING scan_id INTO p_scan_id;
        COMMIT;
        RAISE_APPLICATION_ERROR(-20004, 'Ticket ' || p_ticket_id || ' has already been used');
    END IF;

    IF v_status <> 'SOLD' THEN
        INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
        VALUES (p_ticket_id, p_gate_code, 'DENIED', 'NOT_SOLD') RETURNING scan_id INTO p_scan_id;
        COMMIT;
        RAISE_APPLICATION_ERROR(-20004, 'Ticket ' || p_ticket_id || ' status is ' || v_status);
    END IF;

    UPDATE tickets SET status = 'USED' WHERE ticket_id = p_ticket_id;
    INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
    VALUES (p_ticket_id, p_gate_code, 'ADMITTED') RETURNING scan_id INTO p_scan_id;
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Ticket ' || p_ticket_id || ' ADMITTED at ' || p_gate_code);
EXCEPTION
    WHEN OTHERS THEN ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_scan_ticket failed: ' || SQLERRM);
END sp_scan_ticket;
```

---

### `sp_release_expired_holds`

Called by a scheduler job every few minutes. Opens an explicit cursor over every PENDING booking whose 15-minute hold has expired, and for each one releases the seats back to AVAILABLE and marks the booking EXPIRED. Commits after each booking individually so a failure on one does not undo the others.

```sql
CREATE OR REPLACE PROCEDURE sp_release_expired_holds AS
    CURSOR cur_expired_bookings IS
        SELECT booking_id FROM bookings
        WHERE  status = 'PENDING' AND hold_expires_at < SYSTIMESTAMP
        FOR UPDATE SKIP LOCKED;
    v_released_total NUMBER := 0;
    v_booking_count  NUMBER := 0;
BEGIN
    FOR rec IN cur_expired_bookings LOOP
        BEGIN
            UPDATE tickets SET status = 'AVAILABLE'
            WHERE  ticket_id IN (SELECT ticket_id FROM booking_items
                                 WHERE  booking_id = rec.booking_id)
            AND    status = 'HELD';
            v_released_total := v_released_total + SQL%ROWCOUNT;

            UPDATE bookings SET status = 'EXPIRED' WHERE booking_id = rec.booking_id;
            v_booking_count := v_booking_count + 1;
            COMMIT;
        EXCEPTION
            WHEN OTHERS THEN ROLLBACK;
                DBMS_OUTPUT.PUT_LINE('Could not expire booking ' || rec.booking_id || ': ' || SQLERRM);
        END;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(v_booking_count || ' booking(s) expired, ' || v_released_total || ' seat(s) released.');
END sp_release_expired_holds;
```

---

### `pkg_ticketing` — booking, payment and cancellation package

Groups all transactional logic. The spec exposes constants `c_max_tickets = 6` and `c_hold_minutes = 15`, four named exceptions, three procedures and two functions. The private procedure `p_log_audit` in the body writes to `AUDIT_LOG` using an autonomous transaction so denied-attempt entries survive a rollback.

| Name | Type | Purpose |
|---|---|---|
| `book_tickets` | Procedure | Validates event and limit, holds seats, creates PENDING booking |
| `record_payment` | Procedure | Verifies amount, inserts COMPLETED payment, confirms booking |
| `cancel_booking` | Procedure | Releases seats, cancels booking, flags payment for refund |
| `booking_total` | Function | Returns SUM of booking items |
| `customer_ticket_count` | Function | Returns active ticket count for anti-scalping check |

---

### `pkg_gate` — gate scanning package

Exposes `scan_ticket` (admit or deny at a named gate) and `last_scan_result` (look up the most recent scan result for a ticket). Keeping gate logic separate means gate staff permissions can be granted on `pkg_gate` alone without giving access to payment procedures.

---

### `pkg_reports` — analytics package

`print_event_revenue_rank` uses an explicit cursor with `RANK()` to list events by revenue per venue. `print_daily_sales_trend` uses `BULK COLLECT` and `LAG()` for day-on-day sales change. `print_running_revenue` uses `BULK COLLECT` with `SUM() OVER (ROWS UNBOUNDED PRECEDING)` for a running total. `get_event_sales` is a pipelined function returning a table of sales rows callable as `SELECT * FROM TABLE(pkg_reports.get_event_sales(:id))`.

---

### Analytics queries

| File | Window function | Business question |
|---|---|---|
| `01_revenue_rank_per_venue.sql` | `RANK() OVER (PARTITION BY venue_id)` | Which events earn the most at each venue? |
| `02_daily_sales_trend.sql` | `LAG(daily_sales)` | Are sales growing or shrinking day-on-day? |
| `03_running_revenue.sql` | `SUM() OVER (ROWS UNBOUNDED PRECEDING)` | What is the cumulative revenue at any point? |
| `04_ticket_status_share.sql` | `RATIO_TO_REPORT()` | What % of seats are sold, held, available? |
| `05_top_buyers_per_event.sql` | `DENSE_RANK()` | Who are the top buyers — potential scalpers? |

---

## Phase VI — Advanced Programming and Auditing

### `fn_is_restricted_day(p_check_date)`

Returns `TRUE` when the given date is Monday–Friday **or** a public holiday in `PUBLIC_HOLIDAYS`. All three restriction triggers call this before allowing any DML. The weekday check uses ISO-week arithmetic (`MOD(date - TRUNC(date,'IW'), 7)`) which is NLS-independent: 0=Mon … 4=Fri are restricted, 5=Sat and 6=Sun are allowed.

```sql
CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN BOOLEAN AS
    v_day_of_week NUMBER;
    v_holiday_cnt NUMBER;
BEGIN
    v_day_of_week := MOD(TRUNC(p_check_date) - TRUNC(p_check_date,'IW'), 7);
    IF v_day_of_week BETWEEN 0 AND 4 THEN RETURN TRUE; END IF;

    SELECT COUNT(*) INTO v_holiday_cnt FROM public_holidays
    WHERE  holiday_date = TRUNC(p_check_date)
    AND    holiday_date >= TRUNC(p_check_date,'MM')
    AND    holiday_date <= LAST_DAY(ADD_MONTHS(TRUNC(p_check_date,'MM'), 1));

    RETURN v_holiday_cnt > 0;
EXCEPTION
    WHEN OTHERS THEN RETURN TRUE;
END fn_is_restricted_day;
```

---

### `trg_restrict_bookings`, `trg_restrict_tickets`, `trg_restrict_payments`

Each is a `BEFORE INSERT OR UPDATE OR DELETE FOR EACH ROW` trigger on its table. When `fn_is_restricted_day` returns TRUE the trigger writes a DENIED row to `AUDIT_LOG` using a nested autonomous transaction (so the log entry survives the rollback), then raises `ORA-20010`.

```sql
CREATE OR REPLACE TRIGGER trg_restrict_bookings
BEFORE INSERT OR UPDATE OR DELETE ON bookings
FOR EACH ROW
DECLARE
    v_op  VARCHAR2(6);
    v_key VARCHAR2(100);
BEGIN
    IF fn_is_restricted_day(TRUNC(SYSDATE)) THEN
        v_op  := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new' ELSE TO_CHAR(:OLD.booking_id) END;
        DECLARE PRAGMA AUTONOMOUS_TRANSACTION; BEGIN
            INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
            VALUES (v_op, 'BOOKINGS', v_key, 'DENIED',
                    'DML blocked: weekday or public holiday (' || TO_CHAR(SYSDATE,'YYYY-MM-DD DY') || ')');
            COMMIT;
        END;
        RAISE_APPLICATION_ERROR(-20010, 'DML on BOOKINGS is not allowed on weekdays or public holidays.');
    END IF;
END trg_restrict_bookings;
```

*(Identical pattern for `trg_restrict_tickets` on TICKETS and `trg_restrict_payments` on PAYMENTS.)*

---

### `trg_audit_bookings_compound` — compound audit trigger

**Why compound?** A simple `FOR EACH ROW` trigger cannot read the table it is defined on when the same statement modifies multiple rows — Oracle raises `ORA-04091 (mutating table)`. A compound trigger solves this: the `BEFORE EACH ROW` section collects changed rows into a PL/SQL collection, and the `AFTER STATEMENT` section writes all collected rows to `AUDIT_LOG` in one autonomous transaction after the table is no longer mutating.

**How denied attempts survive a rollback:** the `AFTER STATEMENT` section uses `PRAGMA AUTONOMOUS_TRANSACTION` and issues its own `COMMIT`, independent of the main transaction.

```sql
CREATE OR REPLACE TRIGGER trg_audit_bookings_compound
FOR INSERT OR UPDATE OR DELETE ON bookings
COMPOUND TRIGGER

    TYPE t_audit_row IS RECORD (
        action_type VARCHAR2(6), record_key VARCHAR2(100),
        action_status VARCHAR2(7), message VARCHAR2(4000)
    );
    TYPE t_audit_tab IS TABLE OF t_audit_row INDEX BY PLS_INTEGER;
    g_rows t_audit_tab;
    g_idx  PLS_INTEGER := 0;

    BEFORE EACH ROW IS
        v_op VARCHAR2(6); v_key VARCHAR2(100); v_msg VARCHAR2(4000);
    BEGIN
        v_op  := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new' ELSE TO_CHAR(:OLD.booking_id) END;
        IF INSERTING THEN
            v_msg := 'Booking created for customer ' || :NEW.customer_id;
        ELSIF UPDATING THEN
            v_msg := 'Booking ' || :OLD.booking_id || ' status: ' || :OLD.status || ' -> ' || :NEW.status;
        ELSE
            v_msg := 'Booking ' || :OLD.booking_id || ' deleted';
        END IF;
        g_idx := g_idx + 1;
        g_rows(g_idx).action_type   := v_op;
        g_rows(g_idx).record_key    := v_key;
        g_rows(g_idx).action_status := 'ALLOWED';
        g_rows(g_idx).message       := v_msg;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        FOR i IN 1 .. g_idx LOOP
            INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
            VALUES (g_rows(i).action_type, 'BOOKINGS',
                    g_rows(i).record_key, g_rows(i).action_status, g_rows(i).message);
        END LOOP;
        COMMIT;
        g_rows.DELETE; g_idx := 0;
    END AFTER STATEMENT;

END trg_audit_bookings_compound;
```

---

### `06_security_roles.sql` — access control

Creates two roles and one read-only user:

| Role / User | What it can do |
|---|---|
| `st_app_role` | EXECUTE on all packages, procedures and functions — no direct table DML |
| `st_report_role` | SELECT on the four views only |
| `st_reporter` | CREATE SESSION + `st_report_role` — read-only Power BI user |

SQL-injection is prevented because all user-facing logic uses bind variables (parameter placeholders) in every SQL statement. No dynamic SQL is built by concatenating user input.

```sql
CREATE ROLE st_app_role;
GRANT EXECUTE ON pkg_ticketing            TO st_app_role;
GRANT EXECUTE ON pkg_gate                 TO st_app_role;
GRANT EXECUTE ON pkg_reports              TO st_app_role;
GRANT EXECUTE ON sp_book_tickets          TO st_app_role;
GRANT EXECUTE ON sp_record_payment        TO st_app_role;
GRANT EXECUTE ON sp_cancel_booking        TO st_app_role;
GRANT EXECUTE ON sp_scan_ticket           TO st_app_role;
GRANT EXECUTE ON sp_release_expired_holds TO st_app_role;
GRANT EXECUTE ON fn_booking_total         TO st_app_role;
GRANT EXECUTE ON fn_available_seats       TO st_app_role;
GRANT EXECUTE ON fn_occupancy_pct         TO st_app_role;
GRANT EXECUTE ON fn_customer_ticket_count TO st_app_role;

CREATE ROLE st_report_role;
GRANT SELECT ON vw_event_summary    TO st_report_role;
GRANT SELECT ON vw_booking_summary  TO st_report_role;
GRANT SELECT ON vw_gate_summary     TO st_report_role;
GRANT SELECT ON vw_revenue_by_tier  TO st_report_role;

CREATE USER st_reporter IDENTIFIED BY "Rep0rter#2026"
    DEFAULT TABLESPACE smartticket_data
    TEMPORARY TABLESPACE smartticket_temp
    QUOTA 0 ON smartticket_data;
GRANT CREATE SESSION TO st_reporter;
GRANT st_report_role TO st_reporter;
```

---

## Design answers

### 1. Why does this logic live in the database?

The rules — one seat per sale, 6-ticket limit, single-use entry — must hold no matter which application connects: web, mobile, Power BI, or a direct SQL*Plus session. Putting them in PL/SQL means they are enforced at the data layer and cannot be bypassed by any client.

### 2. How does the code survive a column type or size change?

Every local variable that mirrors a column is declared with `%TYPE` (e.g. `v_status tickets.status%TYPE`). Oracle recompiles dependent objects automatically when a column changes.

### 3. Which values might change, and how are they handled?

| Value | How it is handled |
|---|---|
| Hold duration (15 min) | `c_hold_minutes CONSTANT NUMBER := 15` |
| Ticket limit (6) | `c_max_tickets CONSTANT NUMBER := 6` in `pkg_ticketing` spec |
| Error codes | Named exceptions with `PRAGMA EXCEPTION_INIT` |

### 4. Which errors can each subprogram raise?

| Code | Name | Raised when |
|---|---|---|
| -20001 | `e_seat_unavailable` | A requested ticket is not AVAILABLE |
| -20002 | `e_limit_exceeded` | Adding tickets would exceed 6 per customer per event |
| -20003 | `e_event_closed` | The event is cancelled or has already started |
| -20004 | `e_already_scanned` | The ticket has already been used at the gate |
| -20005 | `e_payment_mismatch` | The amount paid does not equal the booking total |
| -20010 | `e_restricted_day` | DML attempted on a weekday or public holiday |
| -20099 | (generic) | Any unexpected Oracle error, re-raised with `SQLERRM` |

### 5. Where do COMMITs happen?

Inside every procedure. `sp_book_tickets` commits after all seats are held. `sp_record_payment` commits after payment, booking and ticket updates are all done. `sp_cancel_booking` commits after the release, cancellation and refund flag. `sp_release_expired_holds` commits after each individual booking. The caller never needs to commit.

### 6. What does each window function tell the business?

| Query | Function | Insight | Decision |
|---|---|---|---|
| Revenue rank | `RANK()` | Best-earning events per venue | Book more of the top event type |
| Daily trend | `LAG()` | Sales growing or shrinking | Launch a promotion on a downward trend |
| Running total | `SUM() OVER` | Cumulative revenue over time | Check when a target was crossed |
| Status share | `RATIO_TO_REPORT()` | % of seats sold vs held vs available | Release held seats early if needed |
| Top buyers | `DENSE_RANK()` | Customers with the most tickets | Flag potential scalpers |

### 7. How is compilation proved?

Every script ends with `SHOW ERRORS`. The test script queries `user_objects` and prints the status of every object. A status of `VALID` proves compilation succeeded.

### 8. Naming convention

| Type | Prefix | Example |
|---|---|---|
| Procedure | `sp_` | `sp_book_tickets` |
| Function | `fn_` | `fn_booking_total` |
| Package | `pkg_` | `pkg_ticketing` |
| Cursor | `cur_` | `cur_expired_bookings` |
| Exception | `e_` | `e_seat_unavailable` |
| Parameter | `p_` | `p_customer_id` |
| Local variable | `v_` | `v_total` |
| Constant | `c_` | `c_max_tickets` |
