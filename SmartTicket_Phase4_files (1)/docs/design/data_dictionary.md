# Data Dictionary

**Project:** SmartTicket · **Student:** FUMBA Huriro (25401) · **Group:** B · **Phase:** IV

16 tables, built in `smartticket_data` with indexes in `smartticket_idx`. The ERD is [erd.png](erd.png) (source: [erd.svg](erd.svg)).

## Rwanda setting

SmartTicket is meant for Rwanda: prices are in RWF, MoMo is the default payment method, customer regions are the four provinces and Kigali City, holidays are Rwandan, and new venues default to country `RW` and time zone `Africa/Kigali`.

The SeatGeek dataset (mostly US events) is still loaded because it gives real venue, section and seat structures. The Kigali venues, events, seats, customers and sales are **sample data** made for testing. Sample venues have ids from 9000001 and sample events ids from 99000001, so they are easy to tell apart. Venue names and capacities are public facts; their section and seat layout is invented.

## Delete rules

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | Deleting the parent also deletes its child rows. | When a child has no meaning alone, like an order line without its order. |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The child rows stay and their FK becomes empty. | When the link is optional, like a team's home venue. |
| NO ACTION / RESTRICT | NO ACTION is the default (no clause). The RESTRICT keyword is not supported. | The delete is rejected with ORA-02292 while children exist. | When the child is history that must be kept, like sales and gate scans. |
| ON UPDATE CASCADE | Not supported | Oracle will not change child keys for you; changing a referenced key is rejected. | Not available in Oracle. |

### Key updates in Oracle

Keys are not meant to change. Most are identity numbers with no meaning, and the SeatGeek ids are fixed by the source.
Values that can change, such as `category_code` or `customer_code`, are not used as foreign keys.
If an id ever had to change, I would insert the new parent row, point the children to it, delete the old row, and commit all three steps together.

## Foreign-key decisions

| Foreign key | Child table | Parent table | Rule | Why this rule |
|---|---|---|---|---|
| fk_categories_categories | CATEGORIES | CATEGORIES | ON DELETE SET NULL | Sub-categories stay and move to the top level |
| fk_sections_venues | SECTIONS | VENUES | ON DELETE CASCADE | A section cannot exist without its venue |
| fk_sections_price_tiers | SECTIONS | PRICE_TIERS | NO ACTION | A tier in use must not disappear |
| fk_performers_categories | PERFORMERS | CATEGORIES | NO ACTION | A category in use must not disappear |
| fk_performers_venues | PERFORMERS | VENUES | ON DELETE SET NULL | The team remains if its home venue is removed |
| fk_events_categories | EVENTS | CATEGORIES | NO ACTION | A category in use must not disappear |
| fk_events_venues | EVENTS | VENUES | NO ACTION | A venue with events must be kept |
| fk_event_performers_events | EVENT_PERFORMERS | EVENTS | ON DELETE CASCADE | The link means nothing without the event |
| fk_event_performers_performers | EVENT_PERFORMERS | PERFORMERS | NO ACTION | A booked performer must not be deleted |
| fk_event_prices_events | EVENT_PRICES | EVENTS | ON DELETE CASCADE | Prices go when the event goes |
| fk_event_prices_price_tiers | EVENT_PRICES | PRICE_TIERS | NO ACTION | A priced tier must not disappear |
| fk_tickets_events | TICKETS | EVENTS | NO ACTION | An event with tickets must be cancelled, not deleted |
| fk_tickets_sections | TICKETS | SECTIONS | NO ACTION | A section with tickets must be kept |
| fk_bookings_customers | BOOKINGS | CUSTOMERS | NO ACTION | Sales history must not be lost |
| fk_booking_items_bookings | BOOKING_ITEMS | BOOKINGS | ON DELETE CASCADE | A line cannot exist without its order |
| fk_booking_items_tickets | BOOKING_ITEMS | TICKETS | NO ACTION | A sold ticket must not be deleted |
| fk_payments_bookings | PAYMENTS | BOOKINGS | NO ACTION | A paid order must not be deleted |
| fk_gate_scans_tickets | GATE_SCANS | TICKETS | NO ACTION | Entry history is evidence and is kept |

## Indexes

| Index | Table | Columns | Why |
|---|---|---|---|
| idx_categories_parent_category_id | categories | parent_category_id | FK: find sub-categories |
| idx_sections_tier_id | sections | tier_id | FK: sections by price level |
| idx_performers_category_id | performers | category_id | FK: performers by category |
| idx_performers_home_venue_id | performers | home_venue_id | FK: SET NULL must find rows quickly |
| idx_events_category_id | events | category_id | FK: events by category |
| idx_events_venue_id_start | events | venue_id, start_datetime_utc | FK and composite: a venue calendar in date order |
| idx_event_performers_performer_id | event_performers | performer_id | FK: events of one performer (the primary key starts with event_id) |
| idx_event_prices_tier_id | event_prices | tier_id | FK: prices by tier |
| idx_tickets_event_id_status | tickets | event_id, status | FK and composite: free seats of an event, the most common search |
| idx_tickets_section_id | tickets | section_id | FK: seats of a section |
| idx_bookings_customer_id | bookings | customer_id | FK: a customer's order history |
| idx_bookings_status_hold | bookings | status, hold_expires_at | Composite: find expired unpaid holds |
| idx_booking_items_ticket_id | booking_items | ticket_id | FK: which order holds a seat |
| idx_payments_booking_id | payments | booking_id | FK: payments of an order |
| idx_gate_scans_ticket_id | gate_scans | ticket_id | FK: scan history of a ticket |
| idx_events_event_name | events | `UPPER(event_name)` | Function-based: search an event name in any letter case |
| idx_payments_one_completed | payments | `CASE WHEN status = 'COMPLETED' THEN booking_id END` | Unique function-based: an order is paid only once |
| idx_gate_scans_one_admit | gate_scans | `CASE WHEN scan_result = 'ADMITTED' THEN ticket_id END` | Unique function-based: a ticket is admitted only once |

Primary key and unique constraints have their own indexes, also in `smartticket_idx`.

## Tables

Every table is in 3NF: each non-key column depends on the key, the whole key and nothing else. [normalization.md](normalization.md) shows the steps from the raw data.

### 1. CATEGORIES

- **Purpose:** Kinds of events and performers, as a tree (sports > basketball > nba).
- **3NF:** Splitting it out removes the transitive dependency type > sport.
- **Keys:** Surrogate key, so a code can be renamed. category_code is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| category_id | NUMBER(10) | No | PK (identity) | Identifies the category |
| category_code | VARCHAR2(30) | No | UNIQUE; CHECK `category_code = LOWER(category_code)` | Short code used when loading, e.g. nba |
| category_name | VARCHAR2(60) | No | NOT NULL | Name shown to users |
| parent_category_id | NUMBER(10) | Yes | FK → CATEGORIES | Broader category; empty at the top of the tree |

Check rules: `ck_categories_category_code`: codes are stored in one spelling.

### 2. VENUES

- **Purpose:** A real place where events are held, in Rwanda or in the SeatGeek data.
- **3NF:** Venue details depend only on the venue, not on the event held there.
- **Keys:** Natural key: the SeatGeek venueId. Rwandan venues use ids from 9000001.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| venue_id | NUMBER(10) | No | PK | SeatGeek venueId, kept so rows can be traced to the raw file |
| venue_name | VARCHAR2(100) | No | NOT NULL | Name printed on the ticket |
| street | VARCHAR2(100) | Yes | — | Not always published |
| city | VARCHAR2(60) | No | NOT NULL | Needed to find and group venues |
| state_region | VARCHAR2(30) | Yes | — | State or province; not used in every country |
| country | CHAR(2) | No | CHECK `country = UPPER(country) AND LENGTH(TRIM(country)) = 2`; DEFAULT `'RW'` | ISO code, one format for all rows |
| postal_code | VARCHAR2(10) | Yes | — | Text, so leading zeros are kept |
| time_zone | VARCHAR2(40) | No | DEFAULT `'Africa/Kigali'` | Turns the stored UTC time into local time |
| latitude | NUMBER(9,6) | No | CHECK `latitude BETWEEN -90 AND 90` | Map position for the dashboard |
| longitude | NUMBER(9,6) | No | CHECK `longitude BETWEEN -180 AND 180` | Map position for the dashboard |
| capacity | NUMBER(6) | Yes | CHECK `capacity > 0` | Empty when unknown; 0 in the raw data means unknown |

Check rules: `ck_venues_country`: two capital letters; `ck_venues_latitude`: valid latitude; `ck_venues_longitude`: valid longitude; `ck_venues_capacity`: a known capacity is positive.

### 3. PRICE_TIERS

- **Purpose:** The four seat price levels (VIP, Premium, Silver, Bronze).
- **3NF:** Name, price and rank depend on the tier only.
- **Keys:** Surrogate key; tier_code and tier_rank are unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| tier_id | NUMBER(10) | No | PK (identity) | Identifies the tier |
| tier_code | VARCHAR2(10) | No | UNIQUE; CHECK `tier_code IN ('VIP','PREMIUM','SILVER','BRONZE')` | Code used by the loading rules |
| tier_name | VARCHAR2(30) | No | NOT NULL | Name shown to buyers |
| default_price_rwf | NUMBER(10) | No | CHECK `default_price_rwf > 0` | Starting price in francs; RWF has no cents |
| tier_rank | NUMBER(2) | No | UNIQUE; CHECK `tier_rank > 0` | Orders tiers from best (1) to cheapest (4) |

Check rules: `ck_price_tiers_tier_code`: the four tiers of the design; `ck_price_tiers_default_price_rwf`: a ticket is never free by mistake; `ck_price_tiers_tier_rank`: rank starts at 1.

### 4. SECTIONS

- **Purpose:** A seating area inside one venue.
- **3NF:** The section name depends on (venue, code), so it is not repeated on every ticket.
- **Keys:** Surrogate key; a code is unique inside its venue.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| section_id | NUMBER(10) | No | PK (identity) | Short key for tickets to point at |
| venue_id | NUMBER(10) | No | FK → VENUES; UNIQUE (venue_id, section_code) | Venue that contains the section |
| section_code | VARCHAR2(60) | No | UNIQUE (venue_id, section_code) | Code from the ticket, e.g. 109 (longest raw value is 51) |
| section_name | VARCHAR2(60) | No | NOT NULL | Full name shown to buyers |
| tier_id | NUMBER(10) | No | FK → PRICE_TIERS | Price level of the section |

### 5. PERFORMERS

- **Purpose:** A team or artist who appears at events.
- **3NF:** Performer details depend on the performer only.
- **Keys:** Natural key: the SeatGeek performerId.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| performer_id | NUMBER(10) | No | PK | SeatGeek performerId |
| performer_name | VARCHAR2(100) | No | NOT NULL | Full name |
| short_name | VARCHAR2(100) | No | NOT NULL | Name used where space is short |
| category_id | NUMBER(10) | No | FK → CATEGORIES | What kind of performer it is |
| home_venue_id | NUMBER(10) | Yes | FK → VENUES | Many performers have no home venue |

### 6. EVENTS

- **Purpose:** A match, concert or conference that sells tickets.
- **3NF:** Venue and category are references; their details are not copied here.
- **Keys:** Natural key: the SeatGeek eventId. Sample events use ids from 99000001.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| event_id | NUMBER(10) | No | PK | SeatGeek eventId, or a sample id |
| category_id | NUMBER(10) | No | FK → CATEGORIES | Kind of event |
| venue_id | NUMBER(10) | No | FK → VENUES | Where it happens |
| event_name | VARCHAR2(150) | No | NOT NULL | Full title |
| short_name | VARCHAR2(100) | No | NOT NULL | Title used on small screens |
| start_datetime_utc | TIMESTAMP(0) | No | NOT NULL | Stored in UTC so all venues compare correctly |
| end_datetime_utc | TIMESTAMP(0) | Yes | CHECK `end_datetime_utc >= start_datetime_utc` | Not always announced |
| date_tbd | CHAR(1) | No | CHECK `date_tbd IN ('Y','N')`; DEFAULT `'N'` | Date may still change |
| time_tbd | CHAR(1) | No | CHECK `time_tbd IN ('Y','N')`; DEFAULT `'N'` | Time may still change |
| is_general_admission | CHAR(1) | No | CHECK `is_general_admission IN ('Y','N')`; DEFAULT `'N'` | Y when seats are not numbered |
| announced_on | DATE | Yes | — | When the event was made public |
| sales_open_at | TIMESTAMP(0) | No | NOT NULL | No sales before this time |
| sales_close_at | TIMESTAMP(0) | No | CHECK `sales_close_at > sales_open_at` | No sales after this time |
| status | VARCHAR2(10) | No | CHECK `status IN ('SCHEDULED','POSTPONED','CANCELLED','COMPLETED')`; DEFAULT `'SCHEDULED'` | Only a scheduled event can sell |
| is_rescheduled | CHAR(1) | No | CHECK `is_rescheduled IN ('Y','N')`; DEFAULT `'N'` | Tells buyers the event moved |

Check rules: `ck_events_date_tbd`: flag is only yes or no; `ck_events_time_tbd`: flag is only yes or no; `ck_events_is_general_admission`: flag is only yes or no; `ck_events_is_rescheduled`: flag is only yes or no; `ck_events_status`: only known states; `ck_events_end_datetime_utc`: an event cannot end before it starts; `ck_events_sales_close_at`: the sales window must have length.

### 7. EVENT_PERFORMERS

- **Purpose:** Which performers appear at which event.
- **3NF:** Junction table for a many-to-many link; it has no non-key columns.
- **Keys:** Composite key (event_id, performer_id).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| event_id | NUMBER(10) | No | PK; FK → EVENTS | The event |
| performer_id | NUMBER(10) | No | PK; FK → PERFORMERS | The performer |

### 8. EVENT_PRICES

- **Purpose:** The price of each tier for each event.
- **3NF:** The price depends on the whole key: one event and one tier.
- **Keys:** Composite key (event_id, tier_id).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| event_id | NUMBER(10) | No | PK; FK → EVENTS | The event |
| tier_id | NUMBER(10) | No | PK; FK → PRICE_TIERS | The tier |
| price_rwf | NUMBER(10) | No | CHECK `price_rwf > 0` | Price for this event in francs |

Check rules: `ck_event_prices_price_rwf`: price must be positive.

### 9. TICKETS

- **Purpose:** One sellable seat for one event.
- **3NF:** Every column depends on ticket_id. The listing id is not stored.
- **Keys:** Surrogate key (printed in the QR code). The seat position is a second, unique key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| ticket_id | NUMBER(10) | No | PK (identity) | Encoded in the QR code |
| event_id | NUMBER(10) | No | FK → EVENTS; UNIQUE (event_id, section_id, row_label, seat_no) | Event the seat is for |
| section_id | NUMBER(10) | No | FK → SECTIONS; UNIQUE (event_id, section_id, row_label, seat_no) | Section of the venue |
| row_label | VARCHAR2(10) | No | UNIQUE (event_id, section_id, row_label, seat_no) | Rows can be letters |
| seat_no | NUMBER(6) | No | UNIQUE (event_id, section_id, row_label, seat_no); CHECK `seat_no > 0` | Seat number in the row |
| delivery_type | VARCHAR2(20) | No | CHECK `delivery_type IN ('APP','MOBILE_TRANSFER')`; DEFAULT `'APP'` | How the buyer receives it |
| status | VARCHAR2(10) | No | CHECK `status IN ('AVAILABLE','HELD','SOLD','USED','CANCELLED')`; DEFAULT `'AVAILABLE'` | Where the seat is in the sale process |

Check rules: `ck_tickets_seat_no`: seat numbers start at 1; `ck_tickets_delivery_type`: supported delivery methods; `ck_tickets_status`: only known states.

### 10. CUSTOMERS

- **Purpose:** A ticket buyer, kept anonymous.
- **3NF:** Region and date describe the customer only.
- **Keys:** Surrogate key; customer_code is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| customer_id | NUMBER(10) | No | PK (identity) | Identifies the buyer |
| customer_code | VARCHAR2(20) | No | UNIQUE | Public code such as CUST-000123; no names or phones |
| region | VARCHAR2(30) | Yes | CHECK `region IN ('Kigali City','Northern','Southern','Eastern','Western')` | Province, for reports |
| registered_at | TIMESTAMP(0) | No | DEFAULT `SYSTIMESTAMP` | When the buyer joined |

Check rules: `ck_customers_region`: Rwanda's provinces and Kigali City.

### 11. BOOKINGS

- **Purpose:** A customer's order.
- **3NF:** The total is not stored because it can be calculated from the items.
- **Keys:** Surrogate key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| booking_id | NUMBER(10) | No | PK (identity) | Identifies the order |
| customer_id | NUMBER(10) | No | FK → CUSTOMERS | Who ordered |
| booked_at | TIMESTAMP(0) | No | DEFAULT `SYSTIMESTAMP` | When the seats were held |
| hold_expires_at | TIMESTAMP(0) | No | CHECK `hold_expires_at > booked_at` | Unpaid seats are released after this |
| status | VARCHAR2(10) | No | CHECK `status IN ('PENDING','CONFIRMED','CANCELLED','EXPIRED')`; DEFAULT `'PENDING'` | Progress of the order |

Check rules: `ck_bookings_status`: only known states; `ck_bookings_hold_expires_at`: a hold must end after it starts.

### 12. BOOKING_ITEMS

- **Purpose:** One ticket inside an order.
- **3NF:** price_paid_rwf is a fact about this sale, not a copy of the current price.
- **Keys:** Surrogate key; a ticket appears once in a booking.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| booking_item_id | NUMBER(10) | No | PK (identity) | Identifies the line |
| booking_id | NUMBER(10) | No | FK → BOOKINGS; UNIQUE (booking_id, ticket_id) | Order it belongs to |
| ticket_id | NUMBER(10) | No | FK → TICKETS; UNIQUE (booking_id, ticket_id) | Seat bought |
| price_paid_rwf | NUMBER(10) | No | CHECK `price_paid_rwf >= 0` | Price at the moment of sale |

Check rules: `ck_booking_items_price_paid_rwf`: no negative price; 0 allows a free invitation.

### 13. PAYMENTS

- **Purpose:** One payment attempt for an order.
- **3NF:** Method, amount and reference describe the attempt only.
- **Keys:** Surrogate key; the provider reference is unique.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| payment_id | NUMBER(10) | No | PK (identity) | Identifies the attempt |
| booking_id | NUMBER(10) | No | FK → BOOKINGS | Order being paid |
| method | VARCHAR2(10) | No | CHECK `method IN ('MOMO','CARD','CASH')`; DEFAULT `'MOMO'` | MoMo is the usual method in Rwanda |
| amount_rwf | NUMBER(10) | No | CHECK `amount_rwf > 0` | Amount in francs |
| payment_reference | VARCHAR2(40) | No | UNIQUE | Transaction id from the provider |
| status | VARCHAR2(15) | No | CHECK `status IN ('PENDING','COMPLETED','FAILED','REFUND_PENDING','REFUNDED')`; DEFAULT `'PENDING'` | Result of the attempt |
| paid_at | TIMESTAMP(0) | No | DEFAULT `SYSTIMESTAMP` | Time of the attempt |

Check rules: `ck_payments_method`: accepted methods; `ck_payments_amount_rwf`: a payment has a positive amount; `ck_payments_status`: only known states.

### 14. GATE_SCANS

- **Purpose:** Every scan of a ticket at a gate.
- **3NF:** Each column describes one scan.
- **Keys:** Surrogate key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| scan_id | NUMBER(10) | No | PK (identity) | Identifies the scan |
| ticket_id | NUMBER(10) | No | FK → TICKETS | Ticket scanned |
| gate_code | VARCHAR2(10) | No | NOT NULL | Which gate |
| scanned_at | TIMESTAMP(0) | No | DEFAULT `SYSTIMESTAMP` | Time of the scan |
| scan_result | VARCHAR2(10) | No | CHECK `scan_result IN ('ADMITTED','DENIED')` | Whether entry was allowed |
| denial_reason | VARCHAR2(30) | Yes | CHECK `(scan_result = 'DENIED' AND denial_reason IS NOT NULL) OR (scan_result = 'ADMITTED' AND denial_reason IS NULL)` | Filled only when entry is refused |

Check rules: `ck_gate_scans_scan_result`: only two results; `ck_gate_scans_denial_reason`: a refusal always has a reason.

### 15. PUBLIC_HOLIDAYS

- **Purpose:** Rwandan public holidays, used by the Phase VI restriction rule.
- **3NF:** The name depends on the date.
- **Keys:** Natural key: the date.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| holiday_date | DATE | No | PK; CHECK `holiday_date = TRUNC(holiday_date)` | The day |
| holiday_name | VARCHAR2(60) | No | NOT NULL | Name of the holiday |

Check rules: `ck_public_holidays_holiday_date`: date only, so lookups match.

### 16. AUDIT_LOG

- **Purpose:** Who did what, and whether it was allowed.
- **3NF:** Each column describes one action. No foreign keys, so history survives deletes.
- **Keys:** Surrogate key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER(10) | No | PK (identity) | Identifies the entry |
| db_user | VARCHAR2(128) | No | DEFAULT `SYS_CONTEXT('USERENV','SESSION_USER')` | Database user (Oracle names reach 128) |
| action_type | VARCHAR2(10) | No | NOT NULL | INSERT, UPDATE, BOOK, SCAN and so on |
| table_name | VARCHAR2(128) | No | NOT NULL | Table affected |
| record_key | VARCHAR2(100) | Yes | — | Key of the row, when there is one |
| action_time | TIMESTAMP | No | DEFAULT `SYSTIMESTAMP` | When it happened |
| action_status | VARCHAR2(10) | No | CHECK `action_status IN ('ALLOWED','DENIED')` | ALLOWED or DENIED |
| message | VARCHAR2(4000) | Yes | — | Details or the error text |

Check rules: `ck_audit_log_action_status`: only two outcomes.

## Helper tables

`stg_*` (raw text), `cln_*` (cleaned) and `cleaning_log` are used only for loading. They are not part of the design or the ERD.
