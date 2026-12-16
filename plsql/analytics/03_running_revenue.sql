-- =============================================================================
-- [Phase V] analytics/03_running_revenue.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Business question: What is the cumulative revenue at any point in time?
-- Decision: Compare against a sales target to decide when to open more seats.
-- Window function: SUM() OVER (ORDER BY paid_at ROWS UNBOUNDED PRECEDING)
-- =============================================================================

SELECT TRUNC(paid_at)                                                      AS sale_date,
       amount_rwf,
       SUM(amount_rwf) OVER (
           ORDER BY paid_at
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       )                                                                    AS running_total_rwf
FROM   payments
WHERE  status = 'COMPLETED'
ORDER  BY paid_at;
