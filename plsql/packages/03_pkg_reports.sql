-- =============================================================================
-- [Phase V] packages/03_pkg_reports.sql  — spec + body
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin@//localhost:1521/b_25401_fumba_smartticket_db
-- Purpose   : Analytics using window functions, BULK COLLECT and cursors.
-- =============================================================================
SET ECHO ON
SET SERVEROUTPUT ON

CREATE OR REPLACE PACKAGE pkg_reports AS

    TYPE t_event_sales_row IS RECORD (
        event_id    events.event_id%TYPE,
        event_name  events.event_name%TYPE,
        tickets_sold NUMBER,
        revenue_rwf  NUMBER
    );
    TYPE t_event_sales_tab IS TABLE OF t_event_sales_row;

    PROCEDURE print_event_revenue_rank (p_venue_id IN venues.venue_id%TYPE);
    PROCEDURE print_daily_sales_trend;
    PROCEDURE print_running_revenue;
    FUNCTION  get_event_sales (p_event_id IN events.event_id%TYPE)
              RETURN t_event_sales_tab PIPELINED;

END pkg_reports;
/
SHOW ERRORS PACKAGE pkg_reports

CREATE OR REPLACE PACKAGE BODY pkg_reports AS

    -- ── Revenue rank per venue ────────────────────────────────────────────────
    PROCEDURE print_event_revenue_rank (p_venue_id IN venues.venue_id%TYPE) AS
        CURSOR cur_rank IS
            SELECT e.event_name,
                   SUM(bi.price_paid_rwf)                                   AS revenue,
                   RANK() OVER (ORDER BY SUM(bi.price_paid_rwf) DESC)       AS rev_rank
            FROM   bookings      b
            JOIN   booking_items bi ON bi.booking_id = b.booking_id
            JOIN   tickets       t  ON t.ticket_id   = bi.ticket_id
            JOIN   events        e  ON e.event_id    = t.event_id
            WHERE  e.venue_id = p_venue_id
            AND    b.status   = 'CONFIRMED'
            GROUP  BY e.event_id, e.event_name
            ORDER  BY rev_rank;
    BEGIN
        DBMS_OUTPUT.PUT_LINE(RPAD('Rank',6) || RPAD('Revenue (RWF)',18) || 'Event');
        DBMS_OUTPUT.PUT_LINE(RPAD('-',6,'-') || RPAD('-',18,'-') || RPAD('-',40,'-'));
        FOR rec IN cur_rank LOOP
            DBMS_OUTPUT.PUT_LINE(RPAD(rec.rev_rank,6) ||
                                 RPAD(rec.revenue,18) ||
                                 rec.event_name);
        END LOOP;
    END print_event_revenue_rank;

    -- ── Daily sales trend with LAG ────────────────────────────────────────────
    PROCEDURE print_daily_sales_trend AS
        TYPE t_row IS RECORD (
            sale_date    DATE,
            daily_sales  NUMBER,
            prev_sales   NUMBER,
            change_pct   NUMBER
        );
        TYPE t_tab IS TABLE OF t_row;
        v_data t_tab;
    BEGIN
        SELECT TRUNC(p.paid_at)                                              AS sale_date,
               COUNT(*)                                                      AS daily_sales,
               LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at))               AS prev_sales,
               ROUND((COUNT(*) - LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at)))
                     / NULLIF(LAG(COUNT(*)) OVER (ORDER BY TRUNC(p.paid_at)),0) * 100, 1)
                                                                             AS change_pct
        BULK COLLECT INTO v_data
        FROM   payments p
        WHERE  p.status = 'COMPLETED'
        GROUP  BY TRUNC(p.paid_at)
        ORDER  BY sale_date;

        DBMS_OUTPUT.PUT_LINE(RPAD('Date',14) || RPAD('Sales',10) ||
                             RPAD('Prev',10) || 'Change %');
        FOR i IN 1 .. v_data.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(TO_CHAR(v_data(i).sale_date,'YYYY-MM-DD'),14) ||
                RPAD(v_data(i).daily_sales,10) ||
                RPAD(NVL(TO_CHAR(v_data(i).prev_sales),'—'),10) ||
                NVL(TO_CHAR(v_data(i).change_pct),'—'));
        END LOOP;
    END print_daily_sales_trend;

    -- ── Running revenue total ─────────────────────────────────────────────────
    PROCEDURE print_running_revenue AS
        TYPE t_row IS RECORD (
            paid_at      DATE,
            amount_rwf   payments.amount_rwf%TYPE,
            running_total NUMBER
        );
        TYPE t_tab IS TABLE OF t_row;
        v_data t_tab;
    BEGIN
        SELECT TRUNC(paid_at),
               amount_rwf,
               SUM(amount_rwf) OVER (ORDER BY paid_at
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
        BULK COLLECT INTO v_data
        FROM   payments
        WHERE  status = 'COMPLETED'
        ORDER  BY paid_at;

        DBMS_OUTPUT.PUT_LINE(RPAD('Date',14) || RPAD('Amount',16) || 'Running Total');
        FOR i IN 1 .. v_data.COUNT LOOP
            DBMS_OUTPUT.PUT_LINE(
                RPAD(TO_CHAR(v_data(i).paid_at,'YYYY-MM-DD'),14) ||
                RPAD(v_data(i).amount_rwf,16) ||
                v_data(i).running_total);
        END LOOP;
    END print_running_revenue;

    -- ── Pipelined event sales (BULK COLLECT) ──────────────────────────────────
    FUNCTION get_event_sales (p_event_id IN events.event_id%TYPE)
    RETURN t_event_sales_tab PIPELINED AS
        TYPE t_raw IS TABLE OF t_event_sales_row;
        v_rows t_raw;
    BEGIN
        SELECT t.event_id,
               e.event_name,
               COUNT(CASE WHEN t.status IN ('SOLD','USED') THEN 1 END),
               SUM(CASE WHEN b.status = 'CONFIRMED' THEN bi.price_paid_rwf ELSE 0 END)
        BULK COLLECT INTO v_rows
        FROM   tickets       t
        JOIN   events        e  ON e.event_id    = t.event_id
        LEFT JOIN booking_items bi ON bi.ticket_id  = t.ticket_id
        LEFT JOIN bookings      b  ON b.booking_id  = bi.booking_id
        WHERE  t.event_id = p_event_id
        GROUP  BY t.event_id, e.event_name;

        FOR i IN 1 .. v_rows.COUNT LOOP
            PIPE ROW(v_rows(i));
        END LOOP;
    END get_event_sales;

END pkg_reports;
/
SHOW ERRORS PACKAGE BODY pkg_reports
