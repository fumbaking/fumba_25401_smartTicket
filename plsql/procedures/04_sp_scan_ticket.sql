SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE sp_scan_ticket (
    p_ticket_id  IN  tickets.ticket_id%TYPE,
    p_gate_code  IN  gate_scans.gate_code%TYPE,
    p_scan_id    OUT gate_scans.scan_id%TYPE
)
AS
    e_already_scanned EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_already_scanned, -20004);

    v_status tickets.status%TYPE;
BEGIN
    SELECT status INTO v_status
    FROM   tickets
    WHERE  ticket_id = p_ticket_id
    FOR UPDATE NOWAIT;

    IF v_status = 'USED' THEN
        INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
        VALUES (p_ticket_id, p_gate_code, 'DENIED', 'ALREADY_USED')
        RETURNING scan_id INTO p_scan_id;
        COMMIT;
        RAISE_APPLICATION_ERROR(-20004, 'Ticket ' || p_ticket_id || ' has already been used');
    END IF;

    IF v_status <> 'SOLD' THEN
        INSERT INTO gate_scans (ticket_id, gate_code, scan_result, denial_reason)
        VALUES (p_ticket_id, p_gate_code, 'DENIED', 'NOT_SOLD')
        RETURNING scan_id INTO p_scan_id;
        COMMIT;
        RAISE_APPLICATION_ERROR(-20004,
            'Ticket ' || p_ticket_id || ' cannot be admitted (status: ' || v_status || ')');
    END IF;

    UPDATE tickets SET status = 'USED' WHERE ticket_id = p_ticket_id;

    INSERT INTO gate_scans (ticket_id, gate_code, scan_result)
    VALUES (p_ticket_id, p_gate_code, 'ADMITTED')
    RETURNING scan_id INTO p_scan_id;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Ticket ' || p_ticket_id || ' admitted at gate ' || p_gate_code ||
                         '. Scan id: ' || p_scan_id);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'Ticket ' || p_ticket_id || ' not found');
    WHEN e_already_scanned THEN RAISE;
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_scan_ticket failed: ' || SQLERRM);
END sp_scan_ticket;
/
SHOW ERRORS PROCEDURE sp_scan_ticket
