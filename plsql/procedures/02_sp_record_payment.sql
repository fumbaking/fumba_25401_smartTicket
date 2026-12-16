SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE sp_record_payment (
    p_booking_id        IN  bookings.booking_id%TYPE,
    p_method            IN  payments.method%TYPE,
    p_amount_rwf        IN  payments.amount_rwf%TYPE,
    p_payment_reference IN  payments.payment_reference%TYPE,
    p_payment_id        OUT payments.payment_id%TYPE
)
AS
    e_payment_mismatch EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_payment_mismatch, -20005);

    v_booking_status bookings.status%TYPE;
    v_total          NUMBER;
BEGIN
    SELECT status INTO v_booking_status
    FROM   bookings
    WHERE  booking_id = p_booking_id
    FOR UPDATE NOWAIT;

    IF v_booking_status <> 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Booking ' || p_booking_id || ' is not PENDING (status: ' || v_booking_status || ')');
    END IF;

    v_total := fn_booking_total(p_booking_id);

    IF p_amount_rwf <> v_total THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Amount paid ' || p_amount_rwf || ' RWF does not match booking total ' || v_total || ' RWF');
    END IF;

    INSERT INTO payments (booking_id, method, amount_rwf, payment_reference, status)
    VALUES (p_booking_id, p_method, p_amount_rwf, p_payment_reference, 'COMPLETED')
    RETURNING payment_id INTO p_payment_id;

    UPDATE bookings SET status = 'CONFIRMED' WHERE booking_id = p_booking_id;

    UPDATE tickets
    SET    status = 'SOLD'
    WHERE  ticket_id IN (
               SELECT ticket_id FROM booking_items WHERE booking_id = p_booking_id
           );

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Payment ' || p_payment_id || ' recorded. Booking ' ||
                         p_booking_id || ' confirmed.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'Booking ' || p_booking_id || ' not found');
    WHEN e_payment_mismatch THEN
        ROLLBACK; RAISE;
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20099, 'sp_record_payment failed: ' || SQLERRM);
END sp_record_payment;
/
SHOW ERRORS PROCEDURE sp_record_payment
