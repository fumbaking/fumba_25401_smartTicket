-- =============================================================================
-- [Phase IV] 06_clean.sql : trim, convert, merge spellings and remove duplicates
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- =============================================================================

SET ECHO ON
SET DEFINE OFF

BEGIN
  FOR r IN (SELECT table_name FROM user_tables
            WHERE table_name IN ('CLEANING_LOG','CLN_VENUES','CLN_PERFORMERS','CLN_EVENTS',
                                 'CLN_LISTINGS','CLN_SEATS','CLN_SECTIONS'))
  LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || r.table_name || ' PURGE';
  END LOOP;
END;
/
WHENEVER SQLERROR EXIT SQL.SQLCODE

CREATE TABLE cleaning_log (
  step_no      NUMBER(2),
  step_name    VARCHAR2(100),
  rows_changed NUMBER
);

-- Venues: one country format, 0 capacity means unknown.
-- The two venues without a country have US time zones.
CREATE TABLE cln_venues AS
SELECT TO_NUMBER(TRIM(venueid))                      AS venue_id,
       TRIM(name_raw)                                AS venue_name,
       TRIM(addressstreet)                           AS street,
       TRIM(addresscity)                             AS city,
       TRIM(addressstate)                            AS state_region,
       CASE TRIM(addresscountry)
            WHEN 'Canada'  THEN 'CA'
            WHEN 'Germany' THEN 'DE'
            WHEN 'UK'      THEN 'GB'
            WHEN 'Spain'   THEN 'ES'
            WHEN 'Mexico'  THEN 'MX'
            ELSE NVL(TRIM(addresscountry), 'US')
       END                                           AS country,
       TRIM(addresspostalcode)                       AS postal_code,
       TRIM(timezone)                                AS time_zone,
       ROUND(TO_NUMBER(latitude), 6)                 AS latitude,
       ROUND(TO_NUMBER(longitude), 6)                AS longitude,
       NULLIF(TO_NUMBER(capacity), 0)                AS capacity
FROM   stg_venues;

-- Performers: 'basketball' is the same as 'nba'; unknown home venues become empty
CREATE TABLE cln_performers AS
SELECT TO_NUMBER(p.performerid)                      AS performer_id,
       TRIM(p.name_raw)                              AS performer_name,
       TRIM(p.shortname)                             AS short_name,
       DECODE(TRIM(p.type_raw), 'basketball', 'nba', TRIM(p.type_raw)) AS category_code,
       v.venue_id                                    AS home_venue_id
FROM   stg_performers p
LEFT JOIN cln_venues v ON v.venue_id = TO_NUMBER(p.homevenueid);

-- Events: keep the latest snapshot of each event
CREATE TABLE cln_events AS
SELECT TO_NUMBER(eventid)                            AS event_id,
       TRIM(type_raw)                                AS category_code,
       TO_NUMBER(venueid)                            AS venue_id,
       TRIM(name_raw)                                AS event_name,
       TRIM(shortname)                               AS short_name,
       TO_TIMESTAMP(datetimeutc, 'YYYY-MM-DD HH24:MI:SS')     AS start_utc,
       CASE WHEN enddatetimeutc >= datetimeutc
            THEN TO_TIMESTAMP(enddatetimeutc, 'YYYY-MM-DD HH24:MI:SS') END AS end_utc,
       DECODE(datetbd, 'true', 'Y', 'N')             AS date_tbd,
       DECODE(timetbd, 'true', 'Y', 'N')             AS time_tbd,
       DECODE(isga, 'true', 'Y', 'N')                AS is_ga,
       TO_DATE(announcedate, 'YYYY-MM-DD HH24:MI:SS')         AS announced_on,
       TO_TIMESTAMP(visibleat, 'YYYY-MM-DD HH24:MI:SS')       AS sales_open_at,
       TO_TIMESTAMP(visibleuntilutc, 'YYYY-MM-DD HH24:MI:SS') AS sales_close_at,
       DECODE(schedulestatus, 'rescheduled', 'Y', 'N')        AS is_rescheduled,
       performerids
FROM  (SELECT s.*, ROW_NUMBER() OVER (PARTITION BY eventid ORDER BY lastseenat DESC) AS rn
       FROM   stg_events s)
WHERE  rn = 1;

-- Listings: only those whose event is known
CREATE TABLE cln_listings AS
SELECT l.listingid                                   AS listing_id,
       e.event_id,
       e.venue_id,
       UPPER(TRIM(l.section_raw))                    AS section_key,
       TRIM(l.section_raw)                           AS section_code,
       TRIM(l.sectionfull)                           AS section_name,
       TRIM(l.row_raw)                               AS row_label,
       l.seats,
       CASE l.deliverytype WHEN 'seatgeek_app' THEN 'APP'
                           ELSE 'MOBILE_TRANSFER' END AS delivery_type
FROM   stg_listings l
JOIN   cln_events e ON e.event_id = TO_NUMBER(l.eventid);

-- Seats: one row per seat number, and each seat position only once
CREATE TABLE cln_seats AS
SELECT event_id, venue_id, section_key, row_label, seat_no, delivery_type
FROM  (SELECT l.event_id, l.venue_id, l.section_key, l.row_label,
              TO_NUMBER(x.seat) AS seat_no, l.delivery_type,
              ROW_NUMBER() OVER (PARTITION BY l.event_id, l.section_key, l.row_label, TO_NUMBER(x.seat)
                                 ORDER BY l.listing_id) AS rn
       FROM   cln_listings l
       CROSS APPLY (SELECT REGEXP_SUBSTR(l.seats, '[0-9]+', 1, LEVEL) AS seat
                    FROM   dual
                    CONNECT BY LEVEL <= REGEXP_COUNT(l.seats, '[0-9]+')) x
       WHERE  x.seat IS NOT NULL)
WHERE  rn = 1;

-- Sections: merge spellings and apply the tier rule
CREATE TABLE cln_sections AS
SELECT venue_id, section_key, section_code, section_name,
       CASE
         WHEN REGEXP_LIKE(section_name, 'courtside|floor|vip|suite|club', 'i') THEN 'VIP'
         WHEN REGEXP_LIKE(section_name, 'mezzanine|loge', 'i')                 THEN 'SILVER'
         WHEN REGEXP_LIKE(section_key, '(^|[^0-9])1[0-9]{2}([^0-9]|$)')        THEN 'PREMIUM'
         WHEN REGEXP_LIKE(section_key, '(^|[^0-9])2[0-9]{2}([^0-9]|$)')        THEN 'SILVER'
         ELSE 'BRONZE'
       END AS tier_code
FROM  (SELECT venue_id, section_key,
              MIN(section_code)        AS section_code,
              STATS_MODE(section_name) AS section_name
       FROM   cln_listings
       GROUP  BY venue_id, section_key);

-- Record what each step changed
INSERT INTO cleaning_log
SELECT 1, 'Text values with extra spaces trimmed (event, section, row)', COUNT(*)
FROM   stg_listings
WHERE  section_raw <> TRIM(section_raw) OR row_raw <> TRIM(row_raw) OR sectionfull <> TRIM(sectionfull);

INSERT INTO cleaning_log
SELECT 2, 'Duplicate event snapshot rows removed',
       (SELECT COUNT(*) FROM stg_events) - (SELECT COUNT(*) FROM cln_events)
FROM   dual;

INSERT INTO cleaning_log
SELECT 3, 'Country names changed to ISO codes', COUNT(*)
FROM   stg_venues WHERE addresscountry IN ('Canada','Germany','UK','Spain','Mexico');

INSERT INTO cleaning_log
SELECT 4, 'Missing countries filled with US', COUNT(*)
FROM   stg_venues WHERE addresscountry IS NULL;

INSERT INTO cleaning_log
SELECT 5, 'Capacity 0 changed to NULL', COUNT(*)
FROM   stg_venues WHERE TO_NUMBER(capacity) = 0;

INSERT INTO cleaning_log
SELECT 6, 'Unknown home venues changed to NULL', COUNT(*)
FROM   stg_performers p
WHERE  p.homevenueid IS NOT NULL
AND    NOT EXISTS (SELECT 1 FROM cln_venues v WHERE v.venue_id = TO_NUMBER(p.homevenueid));

INSERT INTO cleaning_log
SELECT 7, 'Performer type basketball merged into nba', COUNT(*)
FROM   stg_performers WHERE type_raw = 'basketball';

INSERT INTO cleaning_log
SELECT 8, 'End time before start time changed to NULL', COUNT(*)
FROM   stg_events WHERE enddatetimeutc < datetimeutc;

INSERT INTO cleaning_log
SELECT 9, 'Listings removed because the event is unknown',
       (SELECT COUNT(*) FROM stg_listings) - (SELECT COUNT(*) FROM cln_listings)
FROM   dual;

INSERT INTO cleaning_log
SELECT 10, 'Listings with no seat numbers (no tickets made)', COUNT(*)
FROM   cln_listings WHERE REGEXP_COUNT(seats, '[0-9]+') = 0;

INSERT INTO cleaning_log
SELECT 11, 'Duplicate seat positions removed',
       (SELECT SUM(REGEXP_COUNT(seats, '[0-9]+')) FROM cln_listings)
       - (SELECT COUNT(*) FROM cln_seats)
FROM   dual;

INSERT INTO cleaning_log
SELECT 12, 'Extra section spellings merged',
       (SELECT COUNT(*) FROM (SELECT DISTINCT venue_id, section_code, section_name FROM cln_listings))
       - (SELECT COUNT(*) FROM cln_sections)
FROM   dual;

COMMIT;

COLUMN step_name FORMAT a65
SELECT step_no, step_name, rows_changed FROM cleaning_log ORDER BY step_no;

WHENEVER SQLERROR CONTINUE
