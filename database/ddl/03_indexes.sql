-- =============================================================================
-- [Phase IV] 03_indexes.sql : foreign key, composite and function-based indexes
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- Covered   : sections.venue_id, booking_items.booking_id, event_performers.event_id
--             and event_prices.event_id lead a primary or unique key index.
-- =============================================================================

SET ECHO ON

-- FK: find sub-categories
CREATE INDEX idx_categories_parent_category_id ON categories (parent_category_id) TABLESPACE smartticket_idx;
-- FK: sections by price level
CREATE INDEX idx_sections_tier_id ON sections (tier_id) TABLESPACE smartticket_idx;
-- FK: performers by category
CREATE INDEX idx_performers_category_id ON performers (category_id) TABLESPACE smartticket_idx;
-- FK: SET NULL must find rows quickly
CREATE INDEX idx_performers_home_venue_id ON performers (home_venue_id) TABLESPACE smartticket_idx;
-- FK: events by category
CREATE INDEX idx_events_category_id ON events (category_id) TABLESPACE smartticket_idx;
-- FK and composite: a venue calendar in date order
CREATE INDEX idx_events_venue_id_start ON events (venue_id, start_datetime_utc) TABLESPACE smartticket_idx;
-- FK: events of one performer (the primary key starts with event_id)
CREATE INDEX idx_event_performers_performer_id ON event_performers (performer_id) TABLESPACE smartticket_idx;
-- FK: prices by tier
CREATE INDEX idx_event_prices_tier_id ON event_prices (tier_id) TABLESPACE smartticket_idx;
-- FK and composite: free seats of an event, the most common search
CREATE INDEX idx_tickets_event_id_status ON tickets (event_id, status) TABLESPACE smartticket_idx;
-- FK: seats of a section
CREATE INDEX idx_tickets_section_id ON tickets (section_id) TABLESPACE smartticket_idx;
-- FK: a customer's order history
CREATE INDEX idx_bookings_customer_id ON bookings (customer_id) TABLESPACE smartticket_idx;
-- Composite: find expired unpaid holds
CREATE INDEX idx_bookings_status_hold ON bookings (status, hold_expires_at) TABLESPACE smartticket_idx;
-- FK: which order holds a seat
CREATE INDEX idx_booking_items_ticket_id ON booking_items (ticket_id) TABLESPACE smartticket_idx;
-- FK: payments of an order
CREATE INDEX idx_payments_booking_id ON payments (booking_id) TABLESPACE smartticket_idx;
-- FK: scan history of a ticket
CREATE INDEX idx_gate_scans_ticket_id ON gate_scans (ticket_id) TABLESPACE smartticket_idx;
-- Function-based: search an event name in any letter case
CREATE INDEX idx_events_event_name ON events (UPPER(event_name)) TABLESPACE smartticket_idx;
-- Unique function-based: an order is paid only once
CREATE UNIQUE INDEX idx_payments_one_completed ON payments (CASE WHEN status = 'COMPLETED' THEN booking_id END) TABLESPACE smartticket_idx;
-- Unique function-based: a ticket is admitted only once
CREATE UNIQUE INDEX idx_gate_scans_one_admit ON gate_scans (CASE WHEN scan_result = 'ADMITTED' THEN ticket_id END) TABLESPACE smartticket_idx;

SELECT index_name, table_name, uniqueness, index_type, tablespace_name
FROM   user_indexes
WHERE  table_name NOT LIKE 'STG%' AND table_name NOT LIKE 'CLN%'
ORDER  BY table_name, index_name;
