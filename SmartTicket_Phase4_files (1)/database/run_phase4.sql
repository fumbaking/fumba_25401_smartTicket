-- =============================================================================
-- [Phase IV] run_phase4.sql : run every Phase IV script in order
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- =============================================================================

-- From the repository root:
--   sqlplus fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db @database/run_phase4.sql
@database/ddl/01_create_tables.sql
@database/ddl/02_constraints.sql
@database/ddl/03_indexes.sql
@database/ddl/04_views.sql
@database/dml/05_staging_load.sql
@database/dml/06_clean.sql
@database/dml/07_load_tables.sql
@database/tests/08_constraint_tests.sql
@database/tests/09_cascade_tests.sql
@database/tests/10_validation.sql
@queries/01_joins.sql
@queries/02_group_by.sql
@queries/03_subqueries.sql
@queries/04_views.sql
@queries/05_execution_plan.sql
