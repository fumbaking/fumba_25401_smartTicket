-- =============================================================================
-- [Phase IV] 05_staging_load.sql : load the raw CSV files into staging through external tables
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- Run as    : fumba_admin, connected to b_25401_fumba_smartticket_db
-- =============================================================================

SET ECHO ON
SET DEFINE ON
SET VERIFY OFF
-- Directory objects (create once, as a user with CREATE ANY DIRECTORY, then grant READ, WRITE to fumba_admin):
--   CREATE OR REPLACE DIRECTORY st_data AS 'C:\fumba_25401_smartTicket\data';
--   CREATE OR REPLACE DIRECTORY st_raw  AS 'C:\fumba_25401_smartTicket\data\raw';

-- Allow a clean re-run
BEGIN
  FOR r IN (SELECT table_name FROM user_tables
            WHERE table_name IN ('EXT_VENUES','EXT_PERFORMERS','EXT_EVENTS','EXT_LISTINGS',
                                 'STG_VENUES','STG_PERFORMERS','STG_EVENTS','STG_LISTINGS'))
  LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || r.table_name || ' PURGE';
  END LOOP;
END;
/
WHENEVER SQLERROR EXIT SQL.SQLCODE

-- venues.csv: every column is text, so no row is rejected
CREATE TABLE ext_venues (
  primarykey             VARCHAR2(500),
  firstseenat            VARCHAR2(500),
  lastseenat             VARCHAR2(500),
  venueid                VARCHAR2(500),
  name_raw               VARCHAR2(500),
  slug                   VARCHAR2(500),
  url_raw                VARCHAR2(500),
  addressstreet          VARCHAR2(500),
  addresscity            VARCHAR2(500),
  addressstate           VARCHAR2(500),
  addresscountry         VARCHAR2(500),
  addresspostalcode      VARCHAR2(500),
  timezone               VARCHAR2(500),
  latitude               VARCHAR2(500),
  longitude              VARCHAR2(500),
  capacity               VARCHAR2(500),
  score                  VARCHAR2(500),
  popularity             VARCHAR2(500),
  metrocode              VARCHAR2(500)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY st_raw
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY DETECTED NEWLINE
    CHARACTERSET AL32UTF8
    SKIP 1
    NOLOGFILE NOBADFILE NODISCARDFILE
    FIELDS CSV WITHOUT EMBEDDED
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('venues.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_venues TABLESPACE smartticket_data AS SELECT * FROM ext_venues;

-- performers.csv: every column is text, so no row is rejected
CREATE TABLE ext_performers (
  primarykey             VARCHAR2(500),
  firstseenat            VARCHAR2(500),
  lastseenat             VARCHAR2(500),
  performerid            VARCHAR2(500),
  name_raw               VARCHAR2(500),
  shortname              VARCHAR2(500),
  type_raw               VARCHAR2(500),
  slug                   VARCHAR2(500),
  url_raw                VARCHAR2(500),
  heroimageurl           VARCHAR2(500),
  bannerimageurl         VARCHAR2(500),
  score                  VARCHAR2(500),
  popularity             VARCHAR2(500),
  homevenueid            VARCHAR2(500),
  primarycolor           VARCHAR2(500),
  iconiccolor            VARCHAR2(500),
  isevent                VARCHAR2(500),
  divisionname           VARCHAR2(500),
  divisionshortname      VARCHAR2(500),
  taxonomyname           VARCHAR2(500),
  taxonomysubname        VARCHAR2(500)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY st_raw
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY DETECTED NEWLINE
    CHARACTERSET AL32UTF8
    SKIP 1
    NOLOGFILE NOBADFILE NODISCARDFILE
    FIELDS CSV WITHOUT EMBEDDED
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('performers.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_performers TABLESPACE smartticket_data AS SELECT * FROM ext_performers;

-- events_all.csv: every column is text, so no row is rejected
CREATE TABLE ext_events (
  primarykey             VARCHAR2(500),
  firstseenat            VARCHAR2(500),
  lastseenat             VARCHAR2(500),
  eventid                VARCHAR2(500),
  name_raw               VARCHAR2(500),
  shortname              VARCHAR2(500),
  type_raw               VARCHAR2(500),
  datetimeutc            VARCHAR2(500),
  enddatetimeutc         VARCHAR2(500),
  datetbd                VARCHAR2(500),
  timetbd                VARCHAR2(500),
  datetimetbd            VARCHAR2(500),
  status_raw             VARCHAR2(500),
  schedulestatus         VARCHAR2(500),
  conditional            VARCHAR2(500),
  contingent             VARCHAR2(500),
  isopen                 VARCHAR2(500),
  isvisible              VARCHAR2(500),
  ishybrid               VARCHAR2(500),
  eventscore             VARCHAR2(500),
  popularityscore        VARCHAR2(500),
  url_raw                VARCHAR2(500),
  createdat              VARCHAR2(500),
  announcedate           VARCHAR2(500),
  visibleat              VARCHAR2(500),
  visibleuntilutc        VARCHAR2(500),
  listingcount           VARCHAR2(500),
  ticketcount            VARCHAR2(500),
  averageprice           VARCHAR2(500),
  lowestprice            VARCHAR2(500),
  highestprice           VARCHAR2(500),
  medianprice            VARCHAR2(500),
  lowestsgbaseprice      VARCHAR2(500),
  venueid                VARCHAR2(500),
  performerids           VARCHAR2(500),
  taxonomyname           VARCHAR2(500),
  taxonomysubname        VARCHAR2(500),
  ticketmasterid         VARCHAR2(500),
  stubhubid              VARCHAR2(500),
  integratedprovider     VARCHAR2(500),
  integratedproviderid   VARCHAR2(500),
  ismapped               VARCHAR2(500),
  isga                   VARCHAR2(500),
  seatselectionenabled   VARCHAR2(500)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY st_data
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY DETECTED NEWLINE
    CHARACTERSET AL32UTF8
    SKIP 1
    NOLOGFILE NOBADFILE NODISCARDFILE
    FIELDS CSV WITHOUT EMBEDDED
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('events_all.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_events TABLESPACE smartticket_data AS SELECT * FROM ext_events;

-- event_listings_all.csv: every column is text, so no row is rejected
CREATE TABLE ext_listings (
  primarykey             VARCHAR2(500),
  firstseenat            VARCHAR2(500),
  lastseenat             VARCHAR2(500),
  listingid              VARCHAR2(500),
  eventid                VARCHAR2(500),
  price                  VARCHAR2(500),
  pricewithfees          VARCHAR2(500),
  fee                    VARCHAR2(500),
  section_raw            VARCHAR2(500),
  sectionfull            VARCHAR2(500),
  row_raw                VARCHAR2(500),
  quantity               VARCHAR2(500),
  seats                  VARCHAR2(500),
  inhanddate             VARCHAR2(500),
  deliverytype           VARCHAR2(500),
  marketplace            VARCHAR2(500),
  dealbucket             VARCHAR2(500),
  dealscore              VARCHAR2(500),
  splittype              VARCHAR2(500)
)
ORGANIZATION EXTERNAL (
  TYPE ORACLE_LOADER
  DEFAULT DIRECTORY st_data
  ACCESS PARAMETERS (
    RECORDS DELIMITED BY DETECTED NEWLINE
    CHARACTERSET AL32UTF8
    SKIP 1
    NOLOGFILE NOBADFILE NODISCARDFILE
    FIELDS CSV WITHOUT EMBEDDED
    MISSING FIELD VALUES ARE NULL
  )
  LOCATION ('event_listings_all.csv')
)
REJECT LIMIT 0;

CREATE TABLE stg_listings TABLESPACE smartticket_data AS SELECT * FROM ext_listings;

-- Expected: venues 194, performers 265, events 1397, listings 30000
SELECT 'stg_venues' AS staging_table, COUNT(*) AS row_count FROM stg_venues
UNION ALL SELECT 'stg_performers', COUNT(*) FROM stg_performers
UNION ALL SELECT 'stg_events', COUNT(*) FROM stg_events
UNION ALL SELECT 'stg_listings', COUNT(*) FROM stg_listings;

WHENEVER SQLERROR CONTINUE
