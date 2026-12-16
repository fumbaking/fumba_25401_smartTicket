# SmartTicket — Innovation: Live Power BI Dashboard

**Student:** FUMBA Huriro · **ID:** 25401 · **Course:** INSY 8311 · **Phase:** VII

## What it is

A live Power BI Desktop dashboard connected directly to the Oracle PDB `b_25401_fumba_smartticket_db` via ODBC. It gives event organisers a real-time view of sales, revenue, payments and gate activity without touching the database directly. All business rules remain enforced by the PL/SQL packages and triggers.

## Connection details

| Item | Value |
|---|---|
| Connection type | ODBC (DSN: `SmartTicket`) |
| DSN driver | Oracle in OraDB21Home1 |
| TNS alias | `b_25401_fumba_smartticket_db` |
| Oracle user | `fumba_admin` |
| Power BI file | `SmartTicket_Dashboard.pbix` (save here after building) |

## Tables loaded

| Table | Rows | Purpose in dashboard |
|---|---|---|
| `BOOKINGS` | 600 | Booking status breakdown |
| `BOOKING_ITEMS` | ~1,200 | Revenue calculations |
| `TICKETS` | 13,529 | Seat status (available/held/sold/used) |
| `EVENTS` | 1,370 | Event names and dates |
| `VENUES` | 197 | Venue names and locations |
| `CUSTOMERS` | 500 | Customer regions |
| `PAYMENTS` | 530 | Payment amounts and methods |
| `GATE_SCANS` | varies | Admitted vs denied at gate |
| `PRICE_TIERS` | 4 | Tier names (VIP/Premium/Silver/Bronze) |
| `SECTIONS` | varies | Section-to-tier mapping |
| `EVENT_PRICES` | varies | Price per event per tier |

## Dashboard pages

### Page 1 — Sales Overview
- Revenue (RWF) per booking — clustered bar chart
- Payments by booking reference — table visual
- Payment method breakdown — pie chart
- Daily payment trend — line chart

### Page 2 — Event Occupancy
- Tickets sold vs available per event
- Seat status breakdown (available / held / sold / used) — donut chart
- Events close to selling out

### Page 3 — Gate & Security
- Admitted vs denied gate scans — clustered bar chart
- Denied attempts per day — line chart
- Denial reasons (ALREADY_USED / NOT_SOLD) — pie chart

## Screenshots

![Revenue per event](../screenshots/powerbi_revenue_per_event.png)

![Payments by booking](../screenshots/powerbi_payments_by_booking.png)

## Why this is innovative

Standard ticketing databases store data but do not surface it. SmartTicket closes the loop: the same Oracle PL/SQL rules that enforce anti-scalping, single-entry and payment matching are the source of truth for the dashboard. An organiser can see a denied fraud attempt in `AUDIT_LOG` appear on the Gate & Security page within seconds of it happening, with no ETL pipeline or data copy in between.
