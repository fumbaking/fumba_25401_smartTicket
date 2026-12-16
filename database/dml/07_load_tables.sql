-- =============================================================================
-- [Phase IV] 07_load_tables.sql : move clean data into the 16 tables and add Rwanda sample data
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- =============================================================================

SET ECHO ON
SET DEFINE OFF
-- Run once after 01-06. To load again, start from 01.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

-- ===== A. Reference data =====
INSERT INTO price_tiers (tier_code, tier_name, default_price_rwf, tier_rank) VALUES ('VIP', 'VIP', 100000, 1);
INSERT INTO price_tiers (tier_code, tier_name, default_price_rwf, tier_rank) VALUES ('PREMIUM', 'Premium', 50000, 2);
INSERT INTO price_tiers (tier_code, tier_name, default_price_rwf, tier_rank) VALUES ('SILVER', 'Silver', 30000, 3);
INSERT INTO price_tiers (tier_code, tier_name, default_price_rwf, tier_rank) VALUES ('BRONZE', 'Bronze', 15000, 4);

INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('sports', 'Sports', NULL);
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('concert', 'Concerts', NULL);
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('conference', 'Conferences', NULL);
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('basketball', 'Basketball', (SELECT category_id FROM categories WHERE category_code = 'sports'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('football', 'American football', (SELECT category_id FROM categories WHERE category_code = 'sports'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('baseball', 'Baseball', (SELECT category_id FROM categories WHERE category_code = 'sports'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('hockey', 'Ice hockey', (SELECT category_id FROM categories WHERE category_code = 'sports'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('soccer', 'Football (soccer)', (SELECT category_id FROM categories WHERE category_code = 'sports'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('nba', 'NBA', (SELECT category_id FROM categories WHERE category_code = 'basketball'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('nfl', 'NFL', (SELECT category_id FROM categories WHERE category_code = 'football'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('stadium_tours', 'Stadium tours', (SELECT category_id FROM categories WHERE category_code = 'football'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('nhl', 'NHL', (SELECT category_id FROM categories WHERE category_code = 'hockey'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('mlb', 'MLB', (SELECT category_id FROM categories WHERE category_code = 'baseball'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('minor_league_baseball', 'Minor league baseball', (SELECT category_id FROM categories WHERE category_code = 'baseball'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('ncaa_baseball', 'NCAA baseball', (SELECT category_id FROM categories WHERE category_code = 'baseball'));
INSERT INTO categories (category_code, category_name, parent_category_id)
  VALUES ('band', 'Bands', (SELECT category_id FROM categories WHERE category_code = 'concert'));

-- ===== B. Real data from staging, parents first =====
INSERT INTO venues (venue_id, venue_name, street, city, state_region, country, postal_code,
                    time_zone, latitude, longitude, capacity)
SELECT venue_id, venue_name, street, city, state_region, country, postal_code,
       time_zone, latitude, longitude, capacity
FROM   cln_venues;

INSERT INTO sections (venue_id, section_code, section_name, tier_id)
SELECT s.venue_id, s.section_code, s.section_name, p.tier_id
FROM   cln_sections s
JOIN   price_tiers p ON p.tier_code = s.tier_code;

INSERT INTO performers (performer_id, performer_name, short_name, category_id, home_venue_id)
SELECT p.performer_id, p.performer_name, p.short_name, c.category_id, p.home_venue_id
FROM   cln_performers p
JOIN   categories c ON c.category_code = p.category_code;

INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    end_datetime_utc, date_tbd, time_tbd, is_general_admission, announced_on,
                    sales_open_at, sales_close_at, is_rescheduled)
SELECT e.event_id, c.category_id, e.venue_id, e.event_name, e.short_name, e.start_utc,
       e.end_utc, e.date_tbd, e.time_tbd, e.is_ga, e.announced_on,
       e.sales_open_at, e.sales_close_at, e.is_rescheduled
FROM   cln_events e
JOIN   categories c ON c.category_code = e.category_code;

INSERT INTO event_performers (event_id, performer_id)
SELECT e.event_id, TO_NUMBER(x.id)
FROM   cln_events e
CROSS APPLY (SELECT REGEXP_SUBSTR(e.performerids, '[0-9]+', 1, LEVEL) AS id
             FROM   dual
             CONNECT BY LEVEL <= REGEXP_COUNT(e.performerids, '[0-9]+')) x
WHERE  x.id IS NOT NULL;

INSERT INTO tickets (event_id, section_id, row_label, seat_no, delivery_type)
SELECT t.event_id, s.section_id, t.row_label, t.seat_no, t.delivery_type
FROM   cln_seats t
JOIN   cln_sections cs ON cs.venue_id = t.venue_id AND cs.section_key = t.section_key
JOIN   sections s      ON s.venue_id = cs.venue_id AND s.section_code = cs.section_code;

-- ===== C. Rwanda sample data (invented for testing) =====
INSERT INTO venues (venue_id, venue_name, city, latitude, longitude, capacity)
  VALUES (9000001, 'BK Arena', 'Kigali', -1.951719, 30.11558, 10000);
INSERT INTO venues (venue_id, venue_name, city, latitude, longitude, capacity)
  VALUES (9000002, 'Amahoro Stadium', 'Kigali', -1.9546, 30.1141, 45000);
INSERT INTO venues (venue_id, venue_name, city, latitude, longitude, capacity)
  VALUES (9000003, 'Kigali Convention Centre', 'Kigali', -1.954722, 30.093889, 2600);

INSERT INTO sections (venue_id, section_code, section_name, tier_id)
SELECT v.venue_id, x.code, x.name, p.tier_id
FROM   venues v
CROSS JOIN (SELECT 'VIP' AS code, 'VIP Lounge' AS name, 'VIP' AS tier FROM dual
            UNION ALL SELECT '101', 'Section 101', 'PREMIUM' FROM dual
            UNION ALL SELECT '201', 'Section 201', 'SILVER' FROM dual
            UNION ALL SELECT '301', 'Section 301', 'BRONZE' FROM dual) x
JOIN   price_tiers p ON p.tier_code = x.tier
WHERE  v.venue_id >= 9000000;

INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000001, (SELECT category_id FROM categories WHERE category_code = 'basketball'), 9000001,
          'Sample: Kigali Basketball Night', 'Kigali Basketball Night', TIMESTAMP '2026-11-14 16:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2026-11-14 16:00:00', 'COMPLETED');
INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000002, (SELECT category_id FROM categories WHERE category_code = 'soccer'), 9000002,
          'Sample: Kigali Football Derby', 'Kigali Football Derby', TIMESTAMP '2026-11-28 13:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2026-11-28 13:00:00', 'COMPLETED');
INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000003, (SELECT category_id FROM categories WHERE category_code = 'concert'), 9000001,
          'Sample: Kigali Year-End Concert', 'Kigali Year-End Concert', TIMESTAMP '2026-12-31 18:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2026-12-31 18:00:00', 'SCHEDULED');
INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000004, (SELECT category_id FROM categories WHERE category_code = 'conference'), 9000003,
          'Sample: Kigali Technology Conference', 'Kigali Technology Conference', TIMESTAMP '2026-12-18 07:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2026-12-18 07:00:00', 'SCHEDULED');
INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000005, (SELECT category_id FROM categories WHERE category_code = 'soccer'), 9000002,
          'Sample: International Football Friendly', 'International Football Friendly', TIMESTAMP '2027-01-23 14:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2027-01-23 14:00:00', 'SCHEDULED');
INSERT INTO events (event_id, category_id, venue_id, event_name, short_name, start_datetime_utc,
                    sales_open_at, sales_close_at, status)
  VALUES (99000006, (SELECT category_id FROM categories WHERE category_code = 'basketball'), 9000001,
          'Sample: Kigali Basketball Finals', 'Kigali Basketball Finals', TIMESTAMP '2027-02-13 16:00:00',
          TIMESTAMP '2026-10-01 06:00:00', TIMESTAMP '2027-02-13 16:00:00', 'SCHEDULED');

-- 5 rows (A-E) of 20 seats in each of the 4 sections: 400 seats per event
INSERT INTO tickets (event_id, section_id, row_label, seat_no)
SELECT e.event_id, s.section_id, r.row_label, n.seat_no
FROM   events e
JOIN   sections s ON s.venue_id = e.venue_id
CROSS JOIN (SELECT CHR(64 + LEVEL) AS row_label FROM dual CONNECT BY LEVEL <= 5) r
CROSS JOIN (SELECT LEVEL AS seat_no FROM dual CONNECT BY LEVEL <= 20) n
WHERE  e.event_id >= 99000000;

-- Default tier price for every event
INSERT INTO event_prices (event_id, tier_id, price_rwf)
SELECT e.event_id, p.tier_id, p.default_price_rwf
FROM   events e CROSS JOIN price_tiers p;

INSERT INTO customers (customer_code, region, registered_at)
SELECT 'CUST-' || TO_CHAR(LEVEL, 'FM000000'),
       DECODE(MOD(LEVEL, 5), 0, 'Kigali City', 1, 'Northern', 2, 'Southern', 3, 'Eastern', 'Western'),
       TIMESTAMP '2026-09-01 08:00:00' + NUMTODSINTERVAL(MOD(LEVEL, 30), 'DAY')
FROM   dual CONNECT BY LEVEL <= 500;

INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-01-01', 'New Year''s Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-02-02', 'National Heroes Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-04-03', 'Good Friday');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-04-06', 'Easter Monday');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-04-07', 'Genocide against the Tutsi Memorial Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-05-01', 'Labour Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-07-01', 'Independence Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-07-04', 'Liberation Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-08-01', 'Umuganura Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-08-15', 'Assumption Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-03-26', 'Good Friday');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-03-29', 'Easter Monday');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide against the Tutsi Memorial Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-08-06', 'Umuganura Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-08-15', 'Assumption Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-25', 'Christmas Day');
INSERT INTO public_holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-26', 'Boxing Day');

-- ===== D. Sample bookings, payments and gate scans for the Kigali events =====
-- Fixed rules (no random numbers) so every run gives the same rows.
-- Each customer books at most once per event, with 1 to 4 tickets.
DECLARE
  CURSOR c_tickets (p_event events.event_id%TYPE) IS
    SELECT t.ticket_id, ep.price_rwf
    FROM   tickets t
    JOIN   sections s      ON s.section_id = t.section_id
    JOIN   event_prices ep ON ep.event_id = t.event_id AND ep.tier_id = s.tier_id
    WHERE  t.event_id = p_event
    ORDER  BY t.row_label, s.section_code, t.seat_no;

  TYPE t_ticket_tab IS TABLE OF c_tickets%ROWTYPE;
  v_tickets   t_ticket_tab;
  v_next      PLS_INTEGER;
  v_size      PLS_INTEGER;
  v_event_no  PLS_INTEGER := 0;
  v_past      BOOLEAN;
  v_customer  customers.customer_id%TYPE;
  v_booking   bookings.booking_id%TYPE;
  v_status    bookings.status%TYPE;
  v_booked    bookings.booked_at%TYPE;
  v_total     payments.amount_rwf%TYPE;
  v_ticket_st tickets.status%TYPE;
  v_scan_at   gate_scans.scanned_at%TYPE;
BEGIN
  FOR e IN (SELECT event_id, start_datetime_utc, status FROM events
            WHERE event_id >= 99000000 ORDER BY event_id)
  LOOP
    v_event_no := v_event_no + 1;
    v_past     := e.status = 'COMPLETED';
    OPEN c_tickets(e.event_id);
    FETCH c_tickets BULK COLLECT INTO v_tickets;
    CLOSE c_tickets;
    v_next := 1;

    FOR b IN 1 .. 100 LOOP
      v_size := MOD(b, 4) + 1;
      v_status := CASE
                    WHEN MOD(b, 10) = 0 THEN 'CANCELLED'
                    WHEN MOD(b, 10) = 1 THEN 'EXPIRED'
                    WHEN MOD(b, 10) = 2 AND NOT v_past THEN 'PENDING'
                    ELSE 'CONFIRMED'
                  END;
      v_booked := CASE
                    WHEN v_past THEN e.start_datetime_utc - NUMTODSINTERVAL(MOD(b, 14) + 1, 'DAY')
                    WHEN v_status = 'PENDING' THEN TIMESTAMP '2026-12-11 03:00:00' + NUMTODSINTERVAL(b, 'SECOND')
                    ELSE TIMESTAMP '2026-12-10 08:00:00' - NUMTODSINTERVAL(MOD(b, 14), 'DAY')
                         + NUMTODSINTERVAL(b, 'MINUTE')
                  END;

      SELECT customer_id INTO v_customer FROM customers
      WHERE  customer_code = 'CUST-' || TO_CHAR(MOD((v_event_no - 1) * 83 + b - 1, 500) + 1, 'FM000000');

      INSERT INTO bookings (customer_id, booked_at, hold_expires_at, status)
      VALUES (v_customer, v_booked, v_booked + NUMTODSINTERVAL(15, 'MINUTE'), v_status)
      RETURNING booking_id INTO v_booking;

      v_total := 0;
      FOR i IN v_next .. v_next + v_size - 1 LOOP
        INSERT INTO booking_items (booking_id, ticket_id, price_paid_rwf)
        VALUES (v_booking, v_tickets(i).ticket_id, v_tickets(i).price_rwf);
        v_total := v_total + v_tickets(i).price_rwf;

        v_ticket_st := CASE
                         WHEN v_status = 'PENDING' THEN 'HELD'
                         WHEN v_status IN ('CANCELLED','EXPIRED') THEN 'AVAILABLE'
                         WHEN v_past AND MOD(b, 7) <> 0 THEN 'USED'
                         ELSE 'SOLD'
                       END;
        UPDATE tickets SET status = v_ticket_st WHERE ticket_id = v_tickets(i).ticket_id;

        IF v_ticket_st = 'USED' THEN
          v_scan_at := e.start_datetime_utc - NUMTODSINTERVAL(30, 'MINUTE') + NUMTODSINTERVAL(b, 'SECOND');
          INSERT INTO gate_scans (ticket_id, gate_code, scanned_at, scan_result)
          VALUES (v_tickets(i).ticket_id, 'GATE-' || CHR(65 + MOD(b, 3)), v_scan_at, 'ADMITTED');
          -- a copied QR code tried a second time
          IF MOD(b, 20) = 3 AND i = v_next THEN
            INSERT INTO gate_scans (ticket_id, gate_code, scanned_at, scan_result, denial_reason)
            VALUES (v_tickets(i).ticket_id, 'GATE-B', v_scan_at + NUMTODSINTERVAL(5, 'MINUTE'),
                    'DENIED', 'ALREADY_USED');
          END IF;
        END IF;
      END LOOP;
      v_next := v_next + v_size;

      IF v_status IN ('CONFIRMED','CANCELLED') OR (v_status = 'EXPIRED' AND MOD(b, 20) = 1) THEN
        INSERT INTO payments (booking_id, method, amount_rwf, payment_reference, status, paid_at)
        VALUES (v_booking,
                CASE WHEN MOD(b, 10) = 9 THEN 'CASH' WHEN MOD(b, 5) = 4 THEN 'CARD' ELSE 'MOMO' END,
                v_total,
                'TEST-' || e.event_id || '-' || b,
                DECODE(v_status, 'CONFIRMED', 'COMPLETED', 'CANCELLED', 'REFUNDED', 'FAILED'),
                v_booked + NUMTODSINTERVAL(5, 'MINUTE'));
      END IF;
    END LOOP;
  END LOOP;
END;
/

COMMIT;

BEGIN
  DBMS_STATS.GATHER_SCHEMA_STATS(USER);
END;
/
WHENEVER SQLERROR CONTINUE
