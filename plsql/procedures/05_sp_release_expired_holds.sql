SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PROCEDURE sp_release_expired_holds
AS
    CURSOR cur_expired_bookings IS
        SELECT booking_id
        FROM   bookings
        WHERE  status          = 'PENDING'
        AND    hold_expires_at < SYSTIMESTAMP
        FOR UPDATE SKIP LOCKED;

    v_released_total  NUMBER := 0;
    v_booking_count   NUMBER := 0;
BEGIN
    FOR rec IN cur_expired_bookings LOOP
        BEGIN
            UPDATE tickets
            SET    status = 'AVAILABLE'
            WHERE  ticket_id IN (
                       SELECT ticket_id
                       FROM   booking_items
                       WHERE  booking_id = rec.booking_id
                   )
            AND    status = 'HELD';

            v_released_total := v_released_total + SQL%ROWCOUNT;

            UPDATE bookings
            SET    status = 'EXPIRED'
            WHERE  booking_id = rec.booking_id;

            v_booking_count := v_booking_count + 1;
            COMMIT;

        EXCEPTION
            WHEN OTHERS THEN
                ROLLBACK;
                DBMS_OUTPUT.PUT_LINE('Could not expire booking ' ||
                                     rec.booking_id || ': ' || SQLERRM);
        END;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('sp_release_expired_holds: ' || v_booking_count ||
                         ' booking(s) expired, ' || v_released_total || ' seat(s) released.');
END sp_release_expired_holds;
/
SHOW ERRORS PROCEDURE sp_release_expired_holds
