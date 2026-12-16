-- =============================================================================
-- [Phase IV] 02_constraints.sql : primary key, unique, check and foreign key constraints
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- Note      : Oracle writes NO ACTION by leaving out the ON DELETE clause.
-- =============================================================================

SET ECHO ON
SET DEFINE OFF
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- 1. Primary keys
ALTER TABLE categories ADD CONSTRAINT pk_categories PRIMARY KEY (category_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE venues ADD CONSTRAINT pk_venues PRIMARY KEY (venue_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE price_tiers ADD CONSTRAINT pk_price_tiers PRIMARY KEY (tier_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE sections ADD CONSTRAINT pk_sections PRIMARY KEY (section_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE performers ADD CONSTRAINT pk_performers PRIMARY KEY (performer_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE events ADD CONSTRAINT pk_events PRIMARY KEY (event_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE event_performers ADD CONSTRAINT pk_event_performers PRIMARY KEY (event_id, performer_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE event_prices ADD CONSTRAINT pk_event_prices PRIMARY KEY (event_id, tier_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE tickets ADD CONSTRAINT pk_tickets PRIMARY KEY (ticket_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE customers ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE bookings ADD CONSTRAINT pk_bookings PRIMARY KEY (booking_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE booking_items ADD CONSTRAINT pk_booking_items PRIMARY KEY (booking_item_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE payments ADD CONSTRAINT pk_payments PRIMARY KEY (payment_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE gate_scans ADD CONSTRAINT pk_gate_scans PRIMARY KEY (scan_id)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE public_holidays ADD CONSTRAINT pk_public_holidays PRIMARY KEY (holiday_date)
  USING INDEX TABLESPACE smartticket_idx;
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (audit_id)
  USING INDEX TABLESPACE smartticket_idx;

-- 2. Unique constraints
-- One row per code
ALTER TABLE categories ADD CONSTRAINT uq_categories_category_code UNIQUE (category_code)
  USING INDEX TABLESPACE smartticket_idx;
-- One row per tier
ALTER TABLE price_tiers ADD CONSTRAINT uq_price_tiers_tier_code UNIQUE (tier_code)
  USING INDEX TABLESPACE smartticket_idx;
-- No two tiers share a rank
ALTER TABLE price_tiers ADD CONSTRAINT uq_price_tiers_tier_rank UNIQUE (tier_rank)
  USING INDEX TABLESPACE smartticket_idx;
-- No section listed twice in a venue
ALTER TABLE sections ADD CONSTRAINT uq_sections_venue_id_code UNIQUE (venue_id, section_code)
  USING INDEX TABLESPACE smartticket_idx;
-- A seat exists once per event, so it cannot be sold twice
ALTER TABLE tickets ADD CONSTRAINT uq_tickets_seat UNIQUE (event_id, section_id, row_label, seat_no)
  USING INDEX TABLESPACE smartticket_idx;
-- One account per code
ALTER TABLE customers ADD CONSTRAINT uq_customers_customer_code UNIQUE (customer_code)
  USING INDEX TABLESPACE smartticket_idx;
-- The same seat is not charged twice
ALTER TABLE booking_items ADD CONSTRAINT uq_booking_items_booking_id_ticket_id UNIQUE (booking_id, ticket_id)
  USING INDEX TABLESPACE smartticket_idx;
-- One transaction cannot pay twice
ALTER TABLE payments ADD CONSTRAINT uq_payments_reference UNIQUE (payment_reference)
  USING INDEX TABLESPACE smartticket_idx;

-- 3. Check constraints
-- Codes are stored in one spelling
ALTER TABLE categories ADD CONSTRAINT ck_categories_category_code
  CHECK (category_code = LOWER(category_code));
-- Two capital letters
ALTER TABLE venues ADD CONSTRAINT ck_venues_country
  CHECK (country = UPPER(country) AND LENGTH(TRIM(country)) = 2);
-- Valid latitude
ALTER TABLE venues ADD CONSTRAINT ck_venues_latitude
  CHECK (latitude BETWEEN -90 AND 90);
-- Valid longitude
ALTER TABLE venues ADD CONSTRAINT ck_venues_longitude
  CHECK (longitude BETWEEN -180 AND 180);
-- A known capacity is positive
ALTER TABLE venues ADD CONSTRAINT ck_venues_capacity
  CHECK (capacity > 0);
-- The four tiers of the design
ALTER TABLE price_tiers ADD CONSTRAINT ck_price_tiers_tier_code
  CHECK (tier_code IN ('VIP','PREMIUM','SILVER','BRONZE'));
-- A ticket is never free by mistake
ALTER TABLE price_tiers ADD CONSTRAINT ck_price_tiers_default_price_rwf
  CHECK (default_price_rwf > 0);
-- Rank starts at 1
ALTER TABLE price_tiers ADD CONSTRAINT ck_price_tiers_tier_rank
  CHECK (tier_rank > 0);
-- Flag is only yes or no
ALTER TABLE events ADD CONSTRAINT ck_events_date_tbd
  CHECK (date_tbd IN ('Y','N'));
-- Flag is only yes or no
ALTER TABLE events ADD CONSTRAINT ck_events_time_tbd
  CHECK (time_tbd IN ('Y','N'));
-- Flag is only yes or no
ALTER TABLE events ADD CONSTRAINT ck_events_is_general_admission
  CHECK (is_general_admission IN ('Y','N'));
-- Flag is only yes or no
ALTER TABLE events ADD CONSTRAINT ck_events_is_rescheduled
  CHECK (is_rescheduled IN ('Y','N'));
-- Only known states
ALTER TABLE events ADD CONSTRAINT ck_events_status
  CHECK (status IN ('SCHEDULED','POSTPONED','CANCELLED','COMPLETED'));
-- An event cannot end before it starts
ALTER TABLE events ADD CONSTRAINT ck_events_end_datetime_utc
  CHECK (end_datetime_utc >= start_datetime_utc);
-- The sales window must have length
ALTER TABLE events ADD CONSTRAINT ck_events_sales_close_at
  CHECK (sales_close_at > sales_open_at);
-- Price must be positive
ALTER TABLE event_prices ADD CONSTRAINT ck_event_prices_price_rwf
  CHECK (price_rwf > 0);
-- Seat numbers start at 1
ALTER TABLE tickets ADD CONSTRAINT ck_tickets_seat_no
  CHECK (seat_no > 0);
-- Supported delivery methods
ALTER TABLE tickets ADD CONSTRAINT ck_tickets_delivery_type
  CHECK (delivery_type IN ('APP','MOBILE_TRANSFER'));
-- Only known states
ALTER TABLE tickets ADD CONSTRAINT ck_tickets_status
  CHECK (status IN ('AVAILABLE','HELD','SOLD','USED','CANCELLED'));
-- Rwanda's provinces and Kigali City
ALTER TABLE customers ADD CONSTRAINT ck_customers_region
  CHECK (region IN ('Kigali City','Northern','Southern','Eastern','Western'));
-- Only known states
ALTER TABLE bookings ADD CONSTRAINT ck_bookings_status
  CHECK (status IN ('PENDING','CONFIRMED','CANCELLED','EXPIRED'));
-- A hold must end after it starts
ALTER TABLE bookings ADD CONSTRAINT ck_bookings_hold_expires_at
  CHECK (hold_expires_at > booked_at);
-- No negative price; 0 allows a free invitation
ALTER TABLE booking_items ADD CONSTRAINT ck_booking_items_price_paid_rwf
  CHECK (price_paid_rwf >= 0);
-- Accepted methods
ALTER TABLE payments ADD CONSTRAINT ck_payments_method
  CHECK (method IN ('MOMO','CARD','CASH'));
-- A payment has a positive amount
ALTER TABLE payments ADD CONSTRAINT ck_payments_amount_rwf
  CHECK (amount_rwf > 0);
-- Only known states
ALTER TABLE payments ADD CONSTRAINT ck_payments_status
  CHECK (status IN ('PENDING','COMPLETED','FAILED','REFUND_PENDING','REFUNDED'));
-- Only two results
ALTER TABLE gate_scans ADD CONSTRAINT ck_gate_scans_scan_result
  CHECK (scan_result IN ('ADMITTED','DENIED'));
-- A refusal always has a reason
ALTER TABLE gate_scans ADD CONSTRAINT ck_gate_scans_denial_reason
  CHECK ((scan_result = 'DENIED' AND denial_reason IS NOT NULL) OR (scan_result = 'ADMITTED' AND denial_reason IS NULL));
-- Date only, so lookups match
ALTER TABLE public_holidays ADD CONSTRAINT ck_public_holidays_holiday_date
  CHECK (holiday_date = TRUNC(holiday_date));
-- Only two outcomes
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_action_status
  CHECK (action_status IN ('ALLOWED','DENIED'));

-- 4. Foreign keys
-- Sub-categories stay and move to the top level
ALTER TABLE categories ADD CONSTRAINT fk_categories_categories
  FOREIGN KEY (parent_category_id) REFERENCES categories (category_id)
  ON DELETE SET NULL;
-- A section cannot exist without its venue
ALTER TABLE sections ADD CONSTRAINT fk_sections_venues
  FOREIGN KEY (venue_id) REFERENCES venues (venue_id)
  ON DELETE CASCADE;
-- A tier in use must not disappear
ALTER TABLE sections ADD CONSTRAINT fk_sections_price_tiers
  FOREIGN KEY (tier_id) REFERENCES price_tiers (tier_id);
-- A category in use must not disappear
ALTER TABLE performers ADD CONSTRAINT fk_performers_categories
  FOREIGN KEY (category_id) REFERENCES categories (category_id);
-- The team remains if its home venue is removed
ALTER TABLE performers ADD CONSTRAINT fk_performers_venues
  FOREIGN KEY (home_venue_id) REFERENCES venues (venue_id)
  ON DELETE SET NULL;
-- A category in use must not disappear
ALTER TABLE events ADD CONSTRAINT fk_events_categories
  FOREIGN KEY (category_id) REFERENCES categories (category_id);
-- A venue with events must be kept
ALTER TABLE events ADD CONSTRAINT fk_events_venues
  FOREIGN KEY (venue_id) REFERENCES venues (venue_id);
-- The link means nothing without the event
ALTER TABLE event_performers ADD CONSTRAINT fk_event_performers_events
  FOREIGN KEY (event_id) REFERENCES events (event_id)
  ON DELETE CASCADE;
-- A booked performer must not be deleted
ALTER TABLE event_performers ADD CONSTRAINT fk_event_performers_performers
  FOREIGN KEY (performer_id) REFERENCES performers (performer_id);
-- Prices go when the event goes
ALTER TABLE event_prices ADD CONSTRAINT fk_event_prices_events
  FOREIGN KEY (event_id) REFERENCES events (event_id)
  ON DELETE CASCADE;
-- A priced tier must not disappear
ALTER TABLE event_prices ADD CONSTRAINT fk_event_prices_price_tiers
  FOREIGN KEY (tier_id) REFERENCES price_tiers (tier_id);
-- An event with tickets must be cancelled, not deleted
ALTER TABLE tickets ADD CONSTRAINT fk_tickets_events
  FOREIGN KEY (event_id) REFERENCES events (event_id);
-- A section with tickets must be kept
ALTER TABLE tickets ADD CONSTRAINT fk_tickets_sections
  FOREIGN KEY (section_id) REFERENCES sections (section_id);
-- Sales history must not be lost
ALTER TABLE bookings ADD CONSTRAINT fk_bookings_customers
  FOREIGN KEY (customer_id) REFERENCES customers (customer_id);
-- A line cannot exist without its order
ALTER TABLE booking_items ADD CONSTRAINT fk_booking_items_bookings
  FOREIGN KEY (booking_id) REFERENCES bookings (booking_id)
  ON DELETE CASCADE;
-- A sold ticket must not be deleted
ALTER TABLE booking_items ADD CONSTRAINT fk_booking_items_tickets
  FOREIGN KEY (ticket_id) REFERENCES tickets (ticket_id);
-- A paid order must not be deleted
ALTER TABLE payments ADD CONSTRAINT fk_payments_bookings
  FOREIGN KEY (booking_id) REFERENCES bookings (booking_id);
-- Entry history is evidence and is kept
ALTER TABLE gate_scans ADD CONSTRAINT fk_gate_scans_tickets
  FOREIGN KEY (ticket_id) REFERENCES tickets (ticket_id);

WHENEVER SQLERROR CONTINUE
-- Every constraint with its status
SET LINESIZE 200
SET PAGESIZE 500
COLUMN constraint_name FORMAT a45
COLUMN table_name FORMAT a20
SELECT constraint_name,
       DECODE(constraint_type, 'P','PRIMARY KEY','R','FOREIGN KEY','U','UNIQUE','C','CHECK / NOT NULL') AS type,
       table_name, status, validated
FROM   user_constraints
WHERE  table_name NOT LIKE 'STG%' AND table_name NOT LIKE 'EXT%' AND table_name NOT LIKE 'CLN%'
AND    constraint_type IN ('P','R','U','C')
ORDER  BY table_name, constraint_type, constraint_name;
