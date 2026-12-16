-- =============================================================================
-- [Phase V] analytics/02_daily_sales_trend.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Business question: Are daily ticket sales growing or shrinking compared
--   to the previous day?
-- Decision: Trigger a promotion if sales drop two days in a row.
-- Window function: LAG(daily_sales) OVER (ORDER BY sale_date)
-- =============================================================================

SELECT sale_date,
       daily_sales,
       LAG(daily_sales) OVER (ORDER BY sale_date)                          AS prev_day_sales,
       daily_sales - LAG(daily_sales) OVER (ORDER BY sale_date)            AS day_change,
       ROUND(
           (daily_sales - LAG(daily_sales) OVER (ORDER BY sale_date))
           / NULLIF(LAG(daily_sales) OVER (ORDER BY sale_date), 0) * 100
       , 1)                                                                 AS change_pct
FROM (
    SELECT TRUNC(paid_at) AS sale_date,
           COUNT(*)       AS daily_sales
    FROM   payments
    WHERE  status = 'COMPLETED'
    GROUP  BY TRUNC(paid_at)
)
ORDER BY sale_date;
