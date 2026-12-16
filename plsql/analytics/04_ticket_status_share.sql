-- =============================================================================
-- [Phase V] analytics/04_ticket_status_share.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Business question: What percentage of seats are AVAILABLE, HELD, SOLD or
--   USED for each event?
-- Decision: Decide when to release held seats early or open more capacity.
-- Window function: RATIO_TO_REPORT(cnt) OVER (PARTITION BY event_id)
-- =============================================================================

SELECT e.event_name,
       t.status,
       COUNT(*)                                                             AS cnt,
       ROUND(
           RATIO_TO_REPORT(COUNT(*)) OVER (PARTITION BY t.event_id) * 100
       , 1)                                                                 AS pct_of_event
FROM   tickets t
JOIN   events  e ON e.event_id = t.event_id
GROUP  BY t.event_id, e.event_name, t.status
ORDER  BY e.event_name, t.status;
