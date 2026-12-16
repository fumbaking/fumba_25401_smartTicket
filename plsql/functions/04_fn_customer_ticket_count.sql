SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_customer_ticket_count (
    p_customer_id IN customers.customer_id%TYPE,
    p_event_id    IN events.event_id%TYPE
) RETURN NUMBER
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   v_count
    FROM   booking_items bi
    JOIN   bookings      b  ON b.booking_id = bi.booking_id
    JOIN   tickets       t  ON t.ticket_id  = bi.ticket_id
    WHERE  b.customer_id = p_customer_id
    AND    t.event_id    = p_event_id
    AND    b.status IN ('PENDING','CONFIRMED');

    RETURN v_count;

EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'fn_customer_ticket_count failed: ' || SQLERRM);
END fn_customer_ticket_count;
/
SHOW ERRORS FUNCTION fn_customer_ticket_count
