-- =============================================================================
-- [Phase V] analytics/01_revenue_rank_per_venue.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Business question: Which events earn the most revenue at each venue,
--   and how do they rank against other events at the same venue?
-- Decision: Schedule more of the top-ranked event type at each venue.
-- Window function: RANK() OVER (PARTITION BY venue_id ORDER BY revenue DESC)
-- =============================================================================

SELECT v.venue_name,
       e.event_name,
       SUM(bi.price_paid_rwf)                                              AS revenue_rwf,
       RANK() OVER (
           PARTITION BY e.venue_id
           ORDER BY SUM(bi.price_paid_rwf) DESC
       )                                                                    AS revenue_rank
FROM   bookings      b
JOIN   booking_items bi ON bi.booking_id = b.booking_id
JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
JOIN   events        e  ON e.event_id    = t.event_id
JOIN   venues        v  ON v.venue_id    = e.venue_id
WHERE  b.status = 'CONFIRMED'
GROUP  BY e.venue_id, v.venue_name, e.event_id, e.event_name
ORDER  BY v.venue_name, revenue_rank;
