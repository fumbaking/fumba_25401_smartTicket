SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_occupancy_pct (
    p_event_id IN events.event_id%TYPE
) RETURN NUMBER
AS
    v_sold  NUMBER;
    v_total NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_total
    FROM   tickets
    WHERE  event_id = p_event_id;

    IF v_total = 0 THEN RETURN 0; END IF;

    SELECT COUNT(*) INTO v_sold
    FROM   tickets
    WHERE  event_id = p_event_id
    AND    status IN ('SOLD','USED');

    RETURN ROUND(v_sold / v_total * 100, 2);

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_occupancy_pct failed: ' || SQLERRM);
END fn_occupancy_pct;
/
SHOW ERRORS FUNCTION fn_occupancy_pct
