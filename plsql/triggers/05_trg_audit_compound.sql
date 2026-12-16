-- =============================================================================
-- [Phase VI] triggers/05_trg_audit_compound.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Compound trigger on BOOKINGS that audits every DML attempt.
--
--   WHY a compound trigger?
--   A simple FOR EACH ROW trigger cannot read the mutating BOOKINGS table
--   (ORA-04091) when the same statement touches multiple rows.  A compound
--   trigger collects all changed rows in a package-level collection during
--   the BEFORE EACH ROW section and then writes the audit rows in bulk in
--   the AFTER STATEMENT section, after the table is no longer mutating.
--   This avoids ORA-04091 and keeps the audit write in one batch.
--
--   HOW denied attempts survive a rollback:
--   The AFTER STATEMENT section uses an autonomous transaction (PRAGMA
--   AUTONOMOUS_TRANSACTION) so its COMMIT is independent of the main
--   transaction.  If the main DML is rolled back, the audit row is already
--   committed and stays in AUDIT_LOG.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_audit_bookings_compound
FOR INSERT OR UPDATE OR DELETE ON bookings
COMPOUND TRIGGER

    -- ── Shared state (lives for the duration of the triggering statement) ──
    TYPE t_audit_row IS RECORD (
        action_type   VARCHAR2(6),
        record_key    VARCHAR2(100),
        action_status VARCHAR2(7),
        message       VARCHAR2(4000)
    );
    TYPE t_audit_tab IS TABLE OF t_audit_row INDEX BY PLS_INTEGER;
    g_rows   t_audit_tab;
    g_idx    PLS_INTEGER := 0;

    -- ── BEFORE EACH ROW: collect what happened ────────────────────────────
    BEFORE EACH ROW IS
        v_op  VARCHAR2(6);
        v_key VARCHAR2(100);
        v_msg VARCHAR2(4000);
        v_status VARCHAR2(7) := 'ALLOWED';
    BEGIN
        v_op  := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new'
                      ELSE TO_CHAR(:OLD.booking_id) END;

        IF INSERTING THEN
            v_msg := 'Booking created for customer ' || :NEW.customer_id;
        ELSIF UPDATING THEN
            v_msg := 'Booking ' || :OLD.booking_id ||
                     ' status: ' || :OLD.status || ' -> ' || :NEW.status;
        ELSE
            v_msg := 'Booking ' || :OLD.booking_id || ' deleted';
        END IF;

        g_idx := g_idx + 1;
        g_rows(g_idx).action_type   := v_op;
        g_rows(g_idx).record_key    := v_key;
        g_rows(g_idx).action_status := v_status;
        g_rows(g_idx).message       := v_msg;
    END BEFORE EACH ROW;

    -- ── AFTER STATEMENT: write all collected rows in one autonomous TX ────
    AFTER STATEMENT IS
    BEGIN
        DECLARE
            PRAGMA AUTONOMOUS_TRANSACTION;
        BEGIN
            FOR i IN 1 .. g_idx LOOP
                INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
                VALUES (g_rows(i).action_type, 'BOOKINGS',
                        g_rows(i).record_key,
                        g_rows(i).action_status,
                        g_rows(i).message);
            END LOOP;
            COMMIT;
        END;
        -- Reset for next statement
        g_rows.DELETE;
        g_idx := 0;
    END AFTER STATEMENT;

END trg_audit_bookings_compound;
/
SHOW ERRORS TRIGGER trg_audit_bookings_compound
