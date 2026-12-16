-- =============================================================================
-- [Phase V] run_phase5.sql — master script, runs everything in order
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Usage     : sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase5.sql
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Phase V: Functions ===
@plsql/functions/01_fn_booking_total.sql
@plsql/functions/02_fn_available_seats.sql
@plsql/functions/03_fn_occupancy_pct.sql
@plsql/functions/04_fn_customer_ticket_count.sql

PROMPT === Phase V: Procedures ===
@plsql/procedures/01_sp_book_tickets.sql
@plsql/procedures/02_sp_record_payment.sql
@plsql/procedures/03_sp_cancel_booking.sql
@plsql/procedures/04_sp_scan_ticket.sql
@plsql/procedures/05_sp_release_expired_holds.sql

PROMPT === Phase V: Packages ===
@plsql/packages/01_pkg_ticketing.sql
@plsql/packages/02_pkg_gate.sql
@plsql/packages/03_pkg_reports.sql

WHENEVER SQLERROR CONTINUE

PROMPT === Phase V: Tests ===
@tests/01_plsql_tests.sql

PROMPT === Phase V: Analytics ===
@plsql/analytics/01_revenue_rank_per_venue.sql
@plsql/analytics/02_daily_sales_trend.sql
@plsql/analytics/03_running_revenue.sql
@plsql/analytics/04_ticket_status_share.sql
@plsql/analytics/05_top_buyers_per_event.sql

PROMPT === Phase V complete ===
