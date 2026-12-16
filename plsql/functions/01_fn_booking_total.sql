SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_booking_total (
    p_booking_id IN bookings.booking_id%TYPE
) RETURN NUMBER
AS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(price_paid_rwf), 0)
    INTO   v_total
    FROM   booking_items
    WHERE  booking_id = p_booking_id;

    RETURN v_total;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099,
            'fn_booking_total failed for booking ' || p_booking_id || ': ' || SQLERRM);
END fn_booking_total;
/
SHOW ERRORS FUNCTION fn_booking_total
