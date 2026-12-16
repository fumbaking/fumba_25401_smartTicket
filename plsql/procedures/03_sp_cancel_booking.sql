SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE sp_cancel_booking (
    p_booking_id IN bookings.booking_id%TYPE
)
AS
    v_booking_status bookings.status%TYPE;
    v_released       NUMBER := 0;
BEGIN
    SELECT status INTO v_booking_status
    FROM   bookings
    WHERE  booking_id = p_booking_id
    FOR UPDATE NOWAIT;

    IF v_booking_status NOT IN ('PENDING','CONFIRMED') THEN
        RAISE_APPLICATION_ERROR(-20099,
            'Booking ' || p_booking_id || ' cannot be cancelled (status: ' || v_booking_status || ')');
    END IF;

    UPDATE tickets
    SET    status = 'AVAILABLE'
    WHERE  ticket_id IN (
               SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id
           )
    AND    status IN ('HELD','SOLD');

    v_released := SQL%ROWCOUNT;

    UPDATE bookings SET status = 'CANCELLED' WHERE booking_id = p_booking_id;

    UPDATE payments
    SET    status = 'REFUND_PENDING'
    WHERE  booking_id = p_booking_id
    AND    status = 'COMPLETED';

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Booking ' || p_booking_id || ' cancelled. ' ||
                         v_released || ' seat(s) released.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'Booking ' || p_booking_id || ' not found');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_cancel_booking failed: ' || SQLERRM);
END sp_cancel_booking;
/
SHOW ERRORS PROCEDURE sp_cancel_booking
