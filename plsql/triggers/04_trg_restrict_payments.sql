-- =============================================================================
-- [Phase VI] triggers/04_trg_restrict_payments.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Simple BEFORE trigger on PAYMENTS.
--             Blocks INSERT, UPDATE and DELETE on weekdays and public holidays.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE TRIGGER trg_restrict_payments
BEFORE INSERT OR UPDATE OR DELETE ON payments
FOR EACH ROW
DECLARE
    v_op  VARCHAR2(6);
    v_key VARCHAR2(100);
BEGIN
    IF fn_is_restricted_day(TRUNC(SYSDATE)) THEN

        v_op  := CASE WHEN INSERTING THEN 'INSERT'
                      WHEN UPDATING THEN 'UPDATE'
                      ELSE 'DELETE' END;
        v_key := CASE WHEN INSERTING THEN 'new'
                      ELSE TO_CHAR(:OLD.payment_id) END;

        DECLARE
            PRAGMA AUTONOMOUS_TRANSACTION;
        BEGIN
            INSERT INTO audit_log (action_type, table_name, record_key, action_status, message)
            VALUES (v_op, 'PAYMENTS', v_key, 'DENIED',
                    'DML blocked: weekday or public holiday (' ||
                    TO_CHAR(SYSDATE,'YYYY-MM-DD DY') || ')');
            COMMIT;
        END;

        RAISE_APPLICATION_ERROR(-20010,
            'DML on PAYMENTS is not allowed on weekdays or public holidays.');
    END IF;
END trg_restrict_payments;
/
SHOW ERRORS TRIGGER trg_restrict_payments
