-- =============================================================================
-- [Phase IV] 04_views.sql : reporting, summary and protected views
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- =============================================================================

SET ECHO ON

-- 1. Reporting view: one readable row per event, with the local start time
CREATE OR REPLACE VIEW vw_event_catalogue AS
SELECT e.event_id,
       e.event_name,
       c.category_name,
       v.venue_name,
       v.city,
       v.country,
       CAST(FROM_TZ(CAST(e.start_datetime_utc AS TIMESTAMP), 'UTC')
            AT TIME ZONE v.time_zone AS TIMESTAMP(0)) AS local_start,
       e.status
FROM   events e
JOIN   venues v     ON v.venue_id = e.venue_id
JOIN   categories c ON c.category_id = e.category_id;

-- 2. Summary view (GROUP BY): seats and confirmed revenue per event
CREATE OR REPLACE VIEW vw_event_sales AS
SELECT e.event_id,
       e.event_name,
       COUNT(t.ticket_id)                                            AS total_seats,
       SUM(CASE WHEN t.status IN ('SOLD','USED') THEN 1 ELSE 0 END)  AS seats_sold,
       SUM(CASE WHEN t.status = 'HELD' THEN 1 ELSE 0 END)            AS seats_held,
       NVL(SUM(s.price_paid_rwf), 0)                                 AS revenue_rwf
FROM   events e
JOIN   tickets t ON t.event_id = e.event_id
LEFT JOIN (SELECT bi.ticket_id, bi.price_paid_rwf
           FROM   booking_items bi
           JOIN   bookings b ON b.booking_id = bi.booking_id
           WHERE  b.status = 'CONFIRMED') s ON s.ticket_id = t.ticket_id
GROUP  BY e.event_id, e.event_name;

-- 3. Protected view, WITH READ ONLY: the box office may look at free seats
--    but must book them through the booking logic, never by editing the view
CREATE OR REPLACE VIEW vw_available_tickets AS
SELECT t.ticket_id, t.event_id, e.event_name, s.section_name, t.row_label,
       t.seat_no, p.tier_code, ep.price_rwf
FROM   tickets t
JOIN   events e       ON e.event_id = t.event_id
JOIN   sections s     ON s.section_id = t.section_id
JOIN   price_tiers p  ON p.tier_id = s.tier_id
JOIN   event_prices ep ON ep.event_id = t.event_id AND ep.tier_id = s.tier_id
WHERE  t.status = 'AVAILABLE'
AND    e.status = 'SCHEDULED'
WITH READ ONLY;

-- 4. Protected view, WITH CHECK OPTION: Rwanda event staff can edit upcoming
--    events, but cannot change a row so that it drops out of the view
CREATE OR REPLACE VIEW vw_rwanda_scheduled_events AS
SELECT event_id, category_id, venue_id, event_name, short_name,
       start_datetime_utc, end_datetime_utc, sales_open_at, sales_close_at, status
FROM   events
WHERE  status = 'SCHEDULED'
AND    venue_id IN (SELECT venue_id FROM venues WHERE country = 'RW')
WITH CHECK OPTION CONSTRAINT ck_vw_rwanda_events;
