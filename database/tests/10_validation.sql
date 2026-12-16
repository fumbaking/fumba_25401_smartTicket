-- =============================================================================
-- [Phase IV] 10_validation.sql : row counts, orphans, constraint status and business checks
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- Start from  : the repository root, so the spool file lands in screenshots/
-- =============================================================================

SET ECHO ON
SET DEFINE ON
SET LINESIZE 200
SET PAGESIZE 200
SET TRIMSPOOL ON
SPOOL screenshots/10_validation.txt

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name, USER AS username,
       TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI') AS run_at
FROM   dual;

COLUMN step_name FORMAT a65
COLUMN constraint_name FORMAT a45
COLUMN check_name FORMAT a50

-- 1. Rows in every table
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'venues' AS table_name, COUNT(*) AS row_count FROM venues
UNION ALL SELECT 'price_tiers' AS table_name, COUNT(*) AS row_count FROM price_tiers
UNION ALL SELECT 'sections' AS table_name, COUNT(*) AS row_count FROM sections
UNION ALL SELECT 'performers' AS table_name, COUNT(*) AS row_count FROM performers
UNION ALL SELECT 'events' AS table_name, COUNT(*) AS row_count FROM events
UNION ALL SELECT 'event_performers' AS table_name, COUNT(*) AS row_count FROM event_performers
UNION ALL SELECT 'event_prices' AS table_name, COUNT(*) AS row_count FROM event_prices
UNION ALL SELECT 'tickets' AS table_name, COUNT(*) AS row_count FROM tickets
UNION ALL SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL SELECT 'bookings' AS table_name, COUNT(*) AS row_count FROM bookings
UNION ALL SELECT 'booking_items' AS table_name, COUNT(*) AS row_count FROM booking_items
UNION ALL SELECT 'payments' AS table_name, COUNT(*) AS row_count FROM payments
UNION ALL SELECT 'gate_scans' AS table_name, COUNT(*) AS row_count FROM gate_scans
UNION ALL SELECT 'public_holidays' AS table_name, COUNT(*) AS row_count FROM public_holidays
UNION ALL SELECT 'audit_log' AS table_name, COUNT(*) AS row_count FROM audit_log;

-- 2. Staging against loaded rows. Differences are explained by the cleaning log.
SELECT 'venues' AS entity, (SELECT COUNT(*) FROM stg_venues) AS staging_rows,
       (SELECT COUNT(*) FROM venues WHERE venue_id < 9000000) AS loaded_rows FROM dual
UNION ALL SELECT 'performers', (SELECT COUNT(*) FROM stg_performers), (SELECT COUNT(*) FROM performers) FROM dual
UNION ALL SELECT 'events', (SELECT COUNT(*) FROM stg_events),
       (SELECT COUNT(*) FROM events WHERE event_id < 99000000) FROM dual
UNION ALL SELECT 'listings to seats', (SELECT COUNT(*) FROM stg_listings),
       (SELECT COUNT(*) FROM tickets t JOIN events e ON e.event_id = t.event_id
        WHERE e.event_id < 99000000) FROM dual;

SELECT step_no, step_name, rows_changed FROM cleaning_log ORDER BY step_no;

-- 3. No child row without a parent (every count must be 0)
SELECT 'fk_categories_categories' AS foreign_key, COUNT(*) AS orphans FROM categories c
 WHERE c.parent_category_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM categories p WHERE p.category_id = c.parent_category_id)
UNION ALL
SELECT 'fk_sections_venues' AS foreign_key, COUNT(*) AS orphans FROM sections c
 WHERE c.venue_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM venues p WHERE p.venue_id = c.venue_id)
UNION ALL
SELECT 'fk_sections_price_tiers' AS foreign_key, COUNT(*) AS orphans FROM sections c
 WHERE c.tier_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM price_tiers p WHERE p.tier_id = c.tier_id)
UNION ALL
SELECT 'fk_performers_categories' AS foreign_key, COUNT(*) AS orphans FROM performers c
 WHERE c.category_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM categories p WHERE p.category_id = c.category_id)
UNION ALL
SELECT 'fk_performers_venues' AS foreign_key, COUNT(*) AS orphans FROM performers c
 WHERE c.home_venue_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM venues p WHERE p.venue_id = c.home_venue_id)
UNION ALL
SELECT 'fk_events_categories' AS foreign_key, COUNT(*) AS orphans FROM events c
 WHERE c.category_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM categories p WHERE p.category_id = c.category_id)
UNION ALL
SELECT 'fk_events_venues' AS foreign_key, COUNT(*) AS orphans FROM events c
 WHERE c.venue_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM venues p WHERE p.venue_id = c.venue_id)
UNION ALL
SELECT 'fk_event_performers_events' AS foreign_key, COUNT(*) AS orphans FROM event_performers c
 WHERE c.event_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM events p WHERE p.event_id = c.event_id)
UNION ALL
SELECT 'fk_event_performers_performers' AS foreign_key, COUNT(*) AS orphans FROM event_performers c
 WHERE c.performer_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM performers p WHERE p.performer_id = c.performer_id)
UNION ALL
SELECT 'fk_event_prices_events' AS foreign_key, COUNT(*) AS orphans FROM event_prices c
 WHERE c.event_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM events p WHERE p.event_id = c.event_id)
UNION ALL
SELECT 'fk_event_prices_price_tiers' AS foreign_key, COUNT(*) AS orphans FROM event_prices c
 WHERE c.tier_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM price_tiers p WHERE p.tier_id = c.tier_id)
UNION ALL
SELECT 'fk_tickets_events' AS foreign_key, COUNT(*) AS orphans FROM tickets c
 WHERE c.event_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM events p WHERE p.event_id = c.event_id)
UNION ALL
SELECT 'fk_tickets_sections' AS foreign_key, COUNT(*) AS orphans FROM tickets c
 WHERE c.section_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM sections p WHERE p.section_id = c.section_id)
UNION ALL
SELECT 'fk_bookings_customers' AS foreign_key, COUNT(*) AS orphans FROM bookings c
 WHERE c.customer_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM customers p WHERE p.customer_id = c.customer_id)
UNION ALL
SELECT 'fk_booking_items_bookings' AS foreign_key, COUNT(*) AS orphans FROM booking_items c
 WHERE c.booking_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM bookings p WHERE p.booking_id = c.booking_id)
UNION ALL
SELECT 'fk_booking_items_tickets' AS foreign_key, COUNT(*) AS orphans FROM booking_items c
 WHERE c.ticket_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM tickets p WHERE p.ticket_id = c.ticket_id)
UNION ALL
SELECT 'fk_payments_bookings' AS foreign_key, COUNT(*) AS orphans FROM payments c
 WHERE c.booking_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM bookings p WHERE p.booking_id = c.booking_id)
UNION ALL
SELECT 'fk_gate_scans_tickets' AS foreign_key, COUNT(*) AS orphans FROM gate_scans c
 WHERE c.ticket_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM tickets p WHERE p.ticket_id = c.ticket_id);

-- 4. Constraint status summary (all must be ENABLED and VALIDATED)
SELECT constraint_type, status, validated, COUNT(*) AS how_many
FROM   user_constraints
WHERE  table_name IN ('CATEGORIES','VENUES','PRICE_TIERS','SECTIONS','PERFORMERS','EVENTS','EVENT_PERFORMERS','EVENT_PRICES','TICKETS','CUSTOMERS','BOOKINGS','BOOKING_ITEMS','PAYMENTS','GATE_SCANS','PUBLIC_HOLIDAYS','AUDIT_LOG')
GROUP  BY constraint_type, status, validated
ORDER  BY 1;

-- 5. System-named constraints (expect no rows)
SELECT table_name, constraint_name FROM user_constraints
WHERE  table_name IN ('CATEGORIES','VENUES','PRICE_TIERS','SECTIONS','PERFORMERS','EVENTS','EVENT_PERFORMERS','EVENT_PRICES','TICKETS','CUSTOMERS','BOOKINGS','BOOKING_ITEMS','PAYMENTS','GATE_SCANS','PUBLIC_HOLIDAYS','AUDIT_LOG') AND constraint_name LIKE 'SYS\_C%' ESCAPE '\';

-- 6. Foreign keys without an index (expect no rows)
SELECT c.constraint_name, c.table_name, cc.column_name
FROM   user_constraints c
JOIN   user_cons_columns cc ON cc.constraint_name = c.constraint_name
WHERE  c.constraint_type = 'R'
AND    NOT EXISTS (SELECT 1 FROM user_ind_columns i
                   WHERE i.table_name = c.table_name AND i.column_name = cc.column_name
                   AND   i.column_position = 1);

-- 7. Business checks (every count must be 0)
SELECT 'Customer with more than 6 tickets for one event' AS check_name, COUNT(*) AS problems
FROM  (SELECT b.customer_id, t.event_id
       FROM bookings b
       JOIN booking_items i ON i.booking_id = b.booking_id
       JOIN tickets t       ON t.ticket_id = i.ticket_id
       WHERE b.status IN ('PENDING','CONFIRMED')
       GROUP BY b.customer_id, t.event_id HAVING COUNT(*) > 6)
UNION ALL
SELECT 'Payment amount differs from order total', COUNT(*)
FROM   payments p
WHERE  p.amount_rwf <> (SELECT SUM(price_paid_rwf) FROM booking_items i WHERE i.booking_id = p.booking_id)
UNION ALL
SELECT 'Seat in more than one active order', COUNT(*)
FROM  (SELECT i.ticket_id FROM booking_items i JOIN bookings b ON b.booking_id = i.booking_id
       WHERE b.status IN ('PENDING','CONFIRMED') GROUP BY i.ticket_id HAVING COUNT(*) > 1)
UNION ALL
SELECT 'Ticket section belongs to another venue', COUNT(*)
FROM   tickets t
JOIN   events e   ON e.event_id = t.event_id
JOIN   sections s ON s.section_id = t.section_id
WHERE  s.venue_id <> e.venue_id;

SPOOL OFF
