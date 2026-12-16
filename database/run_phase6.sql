-- =============================================================================
-- [Phase VI] run_phase6.sql — master script, runs everything in order
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Usage     : sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase6.sql
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR EXIT SQL.SQLCODE

PROMPT === Phase VI: Restriction function ===
@plsql/triggers/01_fn_is_restricted_day.sql

PROMPT === Phase VI: Simple restriction triggers ===
@plsql/triggers/02_trg_restrict_bookings.sql
@plsql/triggers/03_trg_restrict_tickets.sql
@plsql/triggers/04_trg_restrict_payments.sql

PROMPT === Phase VI: Compound audit trigger ===
@plsql/triggers/05_trg_audit_compound.sql

PROMPT === Phase VI: Security roles and users ===
@plsql/triggers/06_security_roles.sql

WHENEVER SQLERROR CONTINUE

PROMPT === Phase VI: Tests ===
@tests/02_phase6_tests.sql

PROMPT === Phase VI: Audit log queries ===
@queries/06_audit_log_queries.sql

PROMPT === Phase VI complete ===
