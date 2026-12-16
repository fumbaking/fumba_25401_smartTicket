-- =============================================================================
-- [Phase V] packages/02_pkg_gate.sql  — spec + body
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Gate scanning and entry validation.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE pkg_gate AS

    e_already_scanned EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_already_scanned, -20004);

    PROCEDURE scan_ticket (
        p_ticket_id IN  tickets.ticket_id%TYPE,
        p_gate_code IN  gate_scans.gate_code%TYPE,
        p_scan_id   OUT gate_scans.scan_id%TYPE
    );

    FUNCTION last_scan_result (
        p_ticket_id IN tickets.ticket_id%TYPE
    ) RETURN gate_scans.scan_result%TYPE;

END pkg_gate;
/
SHOW ERRORS PACKAGE pkg_gate

CREATE OR REPLACE PACKAGE BODY pkg_gate AS

    PROCEDURE scan_ticket (
        p_ticket_id IN  tickets.ticket_id%TYPE,
        p_gate_code IN  gate_scans.gate_code%TYPE,
        p_scan_id   OUT gate_scans.scan_id%TYPE
    ) AS
        v_status tickets.status%TYPE;
    BEGIN
        SELECT status INTO v_status FROM tickets
        WHERE ticket_id = p_ticket_id FOR UPDATE NOWAIT;

        IF v_status = 'USED' THEN
            INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
            VALUES (p_ticket_id, p_gate_code, 'DENIED', 'ALREADY_USED')
            RETURNING scan_id INTO p_scan_id;
            COMMIT;
            RAISE_APPLICATION_ERROR(-20004, 'Ticket ' || p_ticket_id || ' already used');
        END IF;

        IF v_status <> 'SOLD' THEN
            INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
            VALUES (p_ticket_id, p_gate_code, 'DENIED', 'NOT_SOLD')
            RETURNING scan_id INTO p_scan_id;
            COMMIT;
            RAISE_APPLICATION_ERROR(-20004,
                'Ticket ' || p_ticket_id || ' status is ' || v_status);
        END IF;

        UPDATE tickets SET status = 'USED' WHERE ticket_id = p_ticket_id;

        INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
        VALUES (p_ticket_id, p_gate_code, 'ADMITTED')
        RETURNING scan_id INTO p_scan_id;

        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Ticket ' || p_ticket_id || ' ADMITTED at ' || p_gate_code);

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'Ticket ' || p_ticket_id || ' not found');
        WHEN e_already_scanned THEN RAISE;
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20099, 'scan_ticket failed: ' || SQLERRM);
    END scan_ticket;

    FUNCTION last_scan_result (
        p_ticket_id IN tickets.ticket_id%TYPE
    ) RETURN gate_scans.scan_result%TYPE AS
        v_result gate_scans.scan_result%TYPE;
    BEGIN
        SELECT scan_result INTO v_result
        FROM   gate_scans
        WHERE  ticket_id = p_ticket_id
        AND    scanned_at = (SELECT MAX(scanned_at) FROM gate_scans WHERE ticket_id = p_ticket_id);
        RETURN v_result;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(-20099, 'last_scan_result failed: ' || SQLERRM);
    END last_scan_result;

END pkg_gate;
/
SHOW ERRORS PACKAGE BODY pkg_gate
