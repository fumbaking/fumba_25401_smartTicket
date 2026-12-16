-- =============================================================================
-- [Phase IV] 01_create_tables.sql : the 16 SmartTicket tables
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin/fumba@//localhost:1521/b_25401_fumba_smartticket_db
-- =============================================================================
-- Tables are created parent first, child last, in tablespace smartticket_data.
-- This script holds data types, DEFAULT values and NOT NULL constraints.
-- PRIMARY KEY, UNIQUE, FOREIGN KEY and CHECK constraints are in 02_constraints.sql.
--
-- Naming: every constraint has a name (no SYS_C...). NOT NULL constraints are
-- named nn_<table>_<column>. Surrogate keys take their value from a sequence
-- (DEFAULT seq_<table>.NEXTVAL) instead of an IDENTITY column, because Oracle
-- gives an identity column an extra unnamed SYS_C NOT NULL constraint.
-- Natural keys (venue_id, performer_id, event_id) keep the SeatGeek ids.

SET ECHO ON
SET SERVEROUTPUT ON

-- -----------------------------------------------------------------------------
-- 0. Clean start: drop the tables and sequences if they exist (child first)
-- -----------------------------------------------------------------------------
BEGIN
  FOR t IN (SELECT table_name FROM user_tables
            WHERE table_name IN ('AUDIT_LOG','PUBLIC_HOLIDAYS','GATE_SCANS','PAYMENTS',
                                 'BOOKING_ITEMS','BOOKINGS','CUSTOMERS','TICKETS',
                                 'EVENT_PRICES','EVENT_PERFORMERS','EVENTS','PERFORMERS',
                                 'SECTIONS','PRICE_TIERS','VENUES','CATEGORIES')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
  FOR s IN (SELECT sequence_name FROM user_sequences WHERE sequence_name LIKE 'SEQ\_%' ESCAPE '\') LOOP
    EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
  END LOOP;
END;
/

-- -----------------------------------------------------------------------------
-- 1. Sequences for surrogate keys
-- -----------------------------------------------------------------------------
CREATE SEQUENCE seq_categories    START WITH 1 NOCACHE;
CREATE SEQUENCE seq_sections      START WITH 1 NOCACHE;
CREATE SEQUENCE seq_tickets       START WITH 1 CACHE 100;
CREATE SEQUENCE seq_customers     START WITH 1 NOCACHE;
CREATE SEQUENCE seq_bookings      START WITH 1 NOCACHE;
CREATE SEQUENCE seq_booking_items START WITH 1 CACHE 100;
CREATE SEQUENCE seq_payments      START WITH 1 NOCACHE;
CREATE SEQUENCE seq_gate_scans    START WITH 1 NOCACHE;
CREATE SEQUENCE seq_audit_log     START WITH 1 NOCACHE;

-- -----------------------------------------------------------------------------
-- 2. Parent tables (no foreign keys to other tables)
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
  category_id        NUMBER(6)     DEFAULT seq_categories.NEXTVAL CONSTRAINT nn_categories_category_id   NOT NULL,
  category_code      VARCHAR2(40)  CONSTRAINT nn_categories_category_code NOT NULL,
  category_name      VARCHAR2(80)  CONSTRAINT nn_categories_category_name NOT NULL,
  parent_category_id NUMBER(6)
) TABLESPACE smartticket_data;

CREATE TABLE venues (
  venue_id      NUMBER(10)    CONSTRAINT nn_venues_venue_id   NOT NULL,
  venue_name    VARCHAR2(120) CONSTRAINT nn_venues_venue_name NOT NULL,
  street        VARCHAR2(150),
  city          VARCHAR2(80)  CONSTRAINT nn_venues_city       NOT NULL,
  state_region  VARCHAR2(60),
  country       CHAR(2),
  postal_code   VARCHAR2(15),
  time_zone     VARCHAR2(40)  CONSTRAINT nn_venues_time_zone  NOT NULL,
  latitude      NUMBER(9,6)   CONSTRAINT nn_venues_latitude   NOT NULL,
  longitude     NUMBER(9,6)   CONSTRAINT nn_venues_longitude  NOT NULL,
  capacity      NUMBER(7)
) TABLESPACE smartticket_data;

CREATE TABLE price_tiers (
  tier_id           NUMBER(2)    CONSTRAINT nn_price_tiers_tier_id           NOT NULL,
  tier_code         VARCHAR2(10) CONSTRAINT nn_price_tiers_tier_code         NOT NULL,
  tier_name         VARCHAR2(30) CONSTRAINT nn_price_tiers_tier_name         NOT NULL,
  default_price_rwf NUMBER(10)   CONSTRAINT nn_price_tiers_default_price_rwf NOT NULL,
  tier_rank         NUMBER(1)    CONSTRAINT nn_price_tiers_tier_rank         NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE customers (
  customer_id   NUMBER(10)   DEFAULT seq_customers.NEXTVAL CONSTRAINT nn_customers_customer_id   NOT NULL,
  customer_code VARCHAR2(12) CONSTRAINT nn_customers_customer_code NOT NULL,
  region        VARCHAR2(20),
  registered_at TIMESTAMP    DEFAULT SYSTIMESTAMP CONSTRAINT nn_customers_registered_at NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE public_holidays (
  holiday_date DATE         CONSTRAINT nn_public_holidays_holiday_date NOT NULL,
  holiday_name VARCHAR2(80) CONSTRAINT nn_public_holidays_holiday_name NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE audit_log (
  audit_id      NUMBER(12)     DEFAULT seq_audit_log.NEXTVAL CONSTRAINT nn_audit_log_audit_id      NOT NULL,
  db_user       VARCHAR2(128)  DEFAULT USER                  CONSTRAINT nn_audit_log_db_user       NOT NULL,
  action_type   VARCHAR2(20)   CONSTRAINT nn_audit_log_action_type   NOT NULL,
  table_name    VARCHAR2(30)   CONSTRAINT nn_audit_log_table_name    NOT NULL,
  record_key    VARCHAR2(100),
  action_time   TIMESTAMP      DEFAULT SYSTIMESTAMP          CONSTRAINT nn_audit_log_action_time   NOT NULL,
  action_status VARCHAR2(7)    DEFAULT 'ALLOWED'             CONSTRAINT nn_audit_log_action_status NOT NULL,
  message       VARCHAR2(4000)
) TABLESPACE smartticket_data;

-- -----------------------------------------------------------------------------
-- 3. Tables that depend on the parents above
-- -----------------------------------------------------------------------------
CREATE TABLE sections (
  section_id   NUMBER(10)   DEFAULT seq_sections.NEXTVAL CONSTRAINT nn_sections_section_id   NOT NULL,
  venue_id     NUMBER(10)   CONSTRAINT nn_sections_venue_id     NOT NULL,
  section_code VARCHAR2(20) CONSTRAINT nn_sections_section_code NOT NULL,
  section_name VARCHAR2(80) CONSTRAINT nn_sections_section_name NOT NULL,
  tier_id      NUMBER(2)    CONSTRAINT nn_sections_tier_id      NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE performers (
  performer_id   NUMBER(10)    CONSTRAINT nn_performers_performer_id   NOT NULL,
  performer_name VARCHAR2(120) CONSTRAINT nn_performers_performer_name NOT NULL,
  short_name     VARCHAR2(60)  CONSTRAINT nn_performers_short_name     NOT NULL,
  category_id    NUMBER(6)     CONSTRAINT nn_performers_category_id    NOT NULL,
  home_venue_id  NUMBER(10)
) TABLESPACE smartticket_data;

CREATE TABLE events (
  event_id             NUMBER(10)    CONSTRAINT nn_events_event_id           NOT NULL,
  category_id          NUMBER(6)     CONSTRAINT nn_events_category_id        NOT NULL,
  venue_id             NUMBER(10)    CONSTRAINT nn_events_venue_id           NOT NULL,
  event_name           VARCHAR2(200) CONSTRAINT nn_events_event_name         NOT NULL,
  short_name           VARCHAR2(120) CONSTRAINT nn_events_short_name         NOT NULL,
  start_datetime_utc   TIMESTAMP     CONSTRAINT nn_events_start_datetime_utc NOT NULL,
  end_datetime_utc     TIMESTAMP,
  date_tbd             CHAR(1)       DEFAULT 'N' CONSTRAINT nn_events_date_tbd       NOT NULL,
  time_tbd             CHAR(1)       DEFAULT 'N' CONSTRAINT nn_events_time_tbd       NOT NULL,
  is_general_admission CHAR(1)       DEFAULT 'N' CONSTRAINT nn_events_is_general_adm NOT NULL,
  announced_on         DATE,
  sales_open_at        TIMESTAMP     CONSTRAINT nn_events_sales_open_at      NOT NULL,
  sales_close_at       TIMESTAMP     CONSTRAINT nn_events_sales_close_at     NOT NULL,
  status               VARCHAR2(10)  DEFAULT 'SCHEDULED' CONSTRAINT nn_events_status NOT NULL,
  is_rescheduled       CHAR(1)       DEFAULT 'N' CONSTRAINT nn_events_is_rescheduled NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE event_performers (
  event_id     NUMBER(10) CONSTRAINT nn_event_performers_event_id     NOT NULL,
  performer_id NUMBER(10) CONSTRAINT nn_event_performers_performer_id NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE event_prices (
  event_id  NUMBER(10) CONSTRAINT nn_event_prices_event_id  NOT NULL,
  tier_id   NUMBER(2)  CONSTRAINT nn_event_prices_tier_id   NOT NULL,
  price_rwf NUMBER(10) CONSTRAINT nn_event_prices_price_rwf NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE tickets (
  ticket_id     NUMBER(12)   DEFAULT seq_tickets.NEXTVAL CONSTRAINT nn_tickets_ticket_id NOT NULL,
  event_id      NUMBER(10)   CONSTRAINT nn_tickets_event_id      NOT NULL,
  section_id    NUMBER(10)   CONSTRAINT nn_tickets_section_id    NOT NULL,
  row_label     VARCHAR2(10) CONSTRAINT nn_tickets_row_label     NOT NULL,
  seat_no       NUMBER(5)    CONSTRAINT nn_tickets_seat_no       NOT NULL,
  delivery_type VARCHAR2(16) DEFAULT 'APP'       CONSTRAINT nn_tickets_delivery_type NOT NULL,
  status        VARCHAR2(10) DEFAULT 'AVAILABLE' CONSTRAINT nn_tickets_status        NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE bookings (
  booking_id      NUMBER(12)   DEFAULT seq_bookings.NEXTVAL CONSTRAINT nn_bookings_booking_id NOT NULL,
  customer_id     NUMBER(10)   CONSTRAINT nn_bookings_customer_id     NOT NULL,
  booked_at       TIMESTAMP    DEFAULT SYSTIMESTAMP CONSTRAINT nn_bookings_booked_at NOT NULL,
  hold_expires_at TIMESTAMP    CONSTRAINT nn_bookings_hold_expires_at NOT NULL,
  status          VARCHAR2(10) DEFAULT 'PENDING' CONSTRAINT nn_bookings_status NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE booking_items (
  booking_item_id NUMBER(12) DEFAULT seq_booking_items.NEXTVAL CONSTRAINT nn_booking_items_item_id NOT NULL,
  booking_id      NUMBER(12) CONSTRAINT nn_booking_items_booking_id NOT NULL,
  ticket_id       NUMBER(12) CONSTRAINT nn_booking_items_ticket_id  NOT NULL,
  price_paid_rwf  NUMBER(10) CONSTRAINT nn_booking_items_price_paid NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE payments (
  payment_id        NUMBER(12)   DEFAULT seq_payments.NEXTVAL CONSTRAINT nn_payments_payment_id NOT NULL,
  booking_id        NUMBER(12)   CONSTRAINT nn_payments_booking_id        NOT NULL,
  method            VARCHAR2(5)  CONSTRAINT nn_payments_method            NOT NULL,
  amount_rwf        NUMBER(12)   CONSTRAINT nn_payments_amount_rwf        NOT NULL,
  payment_reference VARCHAR2(30) CONSTRAINT nn_payments_payment_reference NOT NULL,
  status            VARCHAR2(15) DEFAULT 'PENDING'    CONSTRAINT nn_payments_status  NOT NULL,
  paid_at           TIMESTAMP    DEFAULT SYSTIMESTAMP CONSTRAINT nn_payments_paid_at NOT NULL
) TABLESPACE smartticket_data;

CREATE TABLE gate_scans (
  scan_id       NUMBER(12)   DEFAULT seq_gate_scans.NEXTVAL CONSTRAINT nn_gate_scans_scan_id NOT NULL,
  ticket_id     NUMBER(12)   CONSTRAINT nn_gate_scans_ticket_id   NOT NULL,
  gate_code     VARCHAR2(10) CONSTRAINT nn_gate_scans_gate_code   NOT NULL,
  scanned_at    TIMESTAMP    DEFAULT SYSTIMESTAMP CONSTRAINT nn_gate_scans_scanned_at NOT NULL,
  scan_result   VARCHAR2(8)  CONSTRAINT nn_gate_scans_scan_result NOT NULL,
  denial_reason VARCHAR2(30)
) TABLESPACE smartticket_data;

-- Check: 16 tables in smartticket_data
SELECT table_name, tablespace_name FROM user_tables ORDER BY table_name;
