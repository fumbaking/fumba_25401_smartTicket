-- =============================================================================
-- [Phase VI] triggers/01_fn_is_restricted_day.sql
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Returns TRUE when today is a weekday (Mon–Fri) OR a public
--             holiday in the upcoming month, meaning DML is forbidden.
--             "Upcoming month" = the calendar month that starts on or after
--             today's first day of the current month, i.e. TRUNC(SYSDATE,'MM')
--             through the last day of the following calendar month.
--             At month-end the window rolls forward automatically because
--             TRUNC(SYSDATE,'MM') always points to the first of the current
--             month, and ADD_MONTHS(...,1) gives the last day of next month.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE FUNCTION fn_is_restricted_day (
    p_check_date IN DATE DEFAULT TRUNC(SYSDATE)
) RETURN BOOLEAN
AS
    v_day_of_week  NUMBER;        -- 1=Sunday … 7=Saturday (NLS-independent)
    v_holiday_cnt  NUMBER;
BEGIN
    -- 1. Weekday check: TO_CHAR day number is NLS-dependent; use MOD arithmetic.
    --    Oracle: TRUNC(date) - TRUNC(date,'IW') gives 0=Mon … 6=Sun
    v_day_of_week := MOD(TRUNC(p_check_date) - TRUNC(p_check_date,'IW'), 7);
    -- 0=Mon,1=Tue,2=Wed,3=Thu,4=Fri → restricted; 5=Sat,6=Sun → allowed
    IF v_day_of_week BETWEEN 0 AND 4 THEN
        RETURN TRUE;
    END IF;

    -- 2. Holiday check: any row in PUBLIC_HOLIDAYS whose date falls within
    --    the current or next calendar month.
    SELECT COUNT(*) INTO v_holiday_cnt
    FROM   public_holidays
    WHERE  holiday_date = TRUNC(p_check_date)
    AND    holiday_date >= TRUNC(p_check_date, 'MM')
    AND    holiday_date <= LAST_DAY(ADD_MONTHS(TRUNC(p_check_date, 'MM'), 1));

    RETURN v_holiday_cnt > 0;

EXCEPTION
    WHEN OTHERS THEN
        -- Fail safe: if the function errors, treat the day as restricted
        RETURN TRUE;
END fn_is_restricted_day;
/
SHOW ERRORS FUNCTION fn_is_restricted_day
