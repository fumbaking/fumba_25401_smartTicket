-- =============================================================================
-- [Phase V] analytics/05_top_buyers_per_event.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Business question: Who are the top ticket buyers per event, and could any
--   of them be scalpers?
-- Decision: Flag customers ranked 1st with 6 tickets for fraud review.
-- Window function: DENSE_RANK() OVER (PARTITION BY event_id ORDER BY ticket_count DESC)
-- =============================================================================

SELECT e.event_name,
       c.customer_code,
       COUNT(bi.ticket_id)                                                  AS ticket_count,
       DENSE_RANK() OVER (
           PARTITION BY t.event_id
           ORDER BY COUNT(bi.ticket_id) DESC
       )                                                                    AS buyer_rank
FROM   booking_items bi
JOIN   bookings      b  ON b.booking_id  = bi.booking_id
JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
JOIN   events        e  ON e.event_id    = t.event_id
JOIN   customers     c  ON c.customer_id = b.customer_id
WHERE  b.status IN ('PENDING','CONFIRMED')
GROUP  BY t.event_id, e.event_name, b.customer_id, c.customer_code
ORDER  BY e.event_name, buyer_rank;
