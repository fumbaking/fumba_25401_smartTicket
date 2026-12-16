SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_available_seats (
    p_event_id IN events.event_id%TYPE,
    p_tier_id  IN price_tiers.tier_id%TYPE DEFAULT NULL
) RETURN NUMBER
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_count
    FROM   tickets  t
    JOIN   sections s ON s.section_id = t.section_id
    WHERE  t.event_id = p_event_id
    AND    t.status   = 'AVAILABLE'
    AND    (p_tier_id IS NULL OR s.tier_id = p_tier_id);

    RETURN v_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_available_seats failed: ' || SQLERRM);
END fn_available_seats;
/
SHOW ERRORS FUNCTION fn_available_seats
