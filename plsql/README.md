# Phase V — PL/SQL Development

**Student:** FUMBA Huriro | **ID:** 25401 | **Group:** B | **Project:** SmartTicket

---

## What each object does

### Procedures

**`sp_book_tickets(p_customer_id, p_event_id, p_ticket_ids, p_booking_id)`**
A customer picks seats and calls this procedure. It first checks that the event has not started or been cancelled. It then checks that the customer does not already hold 6 tickets for that event (the anti-scalping rule). If both checks pass, it creates a booking row with a 15-minute expiry, locks each requested ticket row, confirms it is still AVAILABLE, looks up the price for its tier, marks it HELD, and adds it to the booking. Everything commits as one unit. If any seat is already taken the whole booking rolls back.

**`sp_record_payment(p_booking_id, p_method, p_amount_rwf, p_payment_reference, p_payment_id)`**
Called after the customer pays. It locks the booking, checks it is still PENDING, calls `fn_booking_total` to get the exact amount owed, and rejects the payment if the amount does not match to the last franc. When the amount is correct it inserts a COMPLETED payment row, flips the booking to CONFIRMED, and marks every ticket in the booking as SOLD. If anything fails the whole operation rolls back and the booking stays PENDING.

**`sp_cancel_booking(p_booking_id)`**
Cancels a PENDING or CONFIRMED booking. It sets every HELD or SOLD ticket back to AVAILABLE so other customers can buy them, marks the booking CANCELLED, and flags any completed payment as REFUND_PENDING. All three updates commit together so the data is never left half-cancelled.

**`sp_scan_ticket(p_ticket_id, p_gate_code, p_scan_id)`**
Used at the gate when a customer presents their ticket. It checks the ticket status. If the ticket is USED it writes a DENIED scan with reason ALREADY_USED and raises an error, blocking re-entry with a shared or fake QR code. If the ticket is SOLD it marks it USED and writes an ADMITTED scan. Any other status (AVAILABLE, HELD, CANCELLED) is also denied with reason NOT_SOLD.

**`sp_release_expired_holds`**
Meant to be called by a scheduler job every few minutes. It opens a cursor over every PENDING booking whose 15-minute hold has expired, and for each one it releases the seats back to AVAILABLE and marks the booking EXPIRED. It commits after each booking individually so a failure on one booking does not undo the releases already done.

---

### Functions

**`fn_booking_total(p_booking_id)`**
Adds up the `price_paid_rwf` of every item in a booking and returns the total in RWF. Returns 0 if the booking has no items. Called by `sp_record_payment` to verify the payment amount, and by the Power BI dashboard to show the booking value.

**`fn_available_seats(p_event_id, p_tier_id)`**
Counts how many tickets for an event have status AVAILABLE. The `p_tier_id` parameter is optional — pass NULL to get the total across all tiers, or pass a specific tier id (1=VIP, 2=PREMIUM, etc.) to get the count for that tier only. Used by the booking UI and the dashboard occupancy widget.

**`fn_occupancy_pct(p_event_id)`**
Returns the percentage of seats that are SOLD or USED out of all tickets for the event. For example, if an event has 500 tickets and 375 are sold or used, it returns 75.00. Returns 0 if the event has no tickets. Used by the dashboard to show how close an event is to selling out.

**`fn_customer_ticket_count(p_customer_id, p_event_id)`**
Returns how many tickets a customer currently holds (in PENDING or CONFIRMED bookings) for a specific event. Used inside `sp_book_tickets` to enforce the 6-ticket limit before creating the booking, and also available to the anti-scalping trigger.

---

### Packages

**`pkg_ticketing`**
Groups all booking, payment and cancellation logic in one unit. The public part of the package exposes `book_tickets`, `record_payment`, `cancel_booking`, `booking_total` and `customer_ticket_count` so any authorised session can call them. The private procedure `p_log_audit` is hidden inside the package body — it writes one row to `AUDIT_LOG` using an autonomous transaction, which means the audit entry is saved even when the main transaction rolls back. The package also declares the shared constants `c_max_tickets = 6` and `c_hold_minutes = 15` in one place so changing the business rule means editing one line.

**`pkg_gate`**
Groups gate scanning logic. Exposes `scan_ticket` (admit or deny a ticket at a named gate) and `last_scan_result` (look up the most recent scan result for a ticket, used by the dashboard security page). Keeping gate logic separate from ticketing logic means gate staff permissions can be granted on `pkg_gate` alone without giving access to payment procedures.

**`pkg_reports`**
Groups all analytics. `print_event_revenue_rank` prints a ranked list of events by revenue for a given venue using `RANK()`. `print_daily_sales_trend` uses `LAG()` and `BULK COLLECT` to show day-on-day sales change. `print_running_revenue` uses a running `SUM()` window to show cumulative revenue. `get_event_sales` is a pipelined function that uses `BULK COLLECT` to return a table of ticket counts and revenue per event, which can be queried with `SELECT * FROM TABLE(pkg_reports.get_event_sales(...))`.

---

### Analytics queries

**`01_revenue_rank_per_venue.sql`** — ranks every event by total confirmed revenue within its venue using `RANK() OVER (PARTITION BY venue_id)`. Tells the organiser which event type earns the most at each venue.

**`02_daily_sales_trend.sql`** — shows each day's ticket sales next to the previous day's using `LAG()`, and calculates the percentage change. A drop two days in a row signals that a promotion is needed.

**`03_running_revenue.sql`** — adds a running total column to every payment row using `SUM() OVER (ORDER BY paid_at ROWS UNBOUNDED PRECEDING)`. Lets the organiser see at what point in time a revenue target was crossed.

**`04_ticket_status_share.sql`** — shows what percentage of each event's seats are AVAILABLE, HELD, SOLD or USED using `RATIO_TO_REPORT()`. Helps decide whether to release held seats early.

**`05_top_buyers_per_event.sql`** — ranks customers by how many tickets they hold per event using `DENSE_RANK()`. Customers ranked first with 6 tickets are flagged for scalping review.

---

## Design answers

### 1. Why does this logic live in the database and not in the application?

The rules — one seat per sale, 6-ticket limit, single-use entry — must hold no matter which application connects: the web front-end, a mobile app, a Power BI report, or a direct SQL*Plus session. If the rules lived only in the application, a direct database connection would bypass them. Putting them in PL/SQL procedures and triggers means they are enforced at the data layer and cannot be bypassed.

### 2. How does the code survive a column type or size change?

Every local variable that mirrors a column is declared with `%TYPE`, for example `v_status tickets.status%TYPE`. If the column is later changed from `VARCHAR2(10)` to `VARCHAR2(20)`, Oracle recompiles the dependent objects automatically and the variable picks up the new type without any code change.

### 3. Which values might change, and how are they handled?

| Value | How it is handled |
|---|---|
| Hold duration (15 min) | `c_hold_minutes CONSTANT NUMBER := 15` declared at the top of each procedure |
| Ticket limit (6) | `c_max_tickets CONSTANT NUMBER := 6` in `pkg_ticketing` spec |
| Error codes | Named exceptions with `PRAGMA EXCEPTION_INIT` so the number appears once |

### 4. Which errors can each subprogram raise?

| Code | Name | Raised when |
|---|---|---|
| -20001 | `e_seat_unavailable` | A requested ticket is not AVAILABLE |
| -20002 | `e_limit_exceeded` | Adding tickets would exceed 6 per customer per event |
| -20003 | `e_event_closed` | The event is cancelled or has already started |
| -20004 | `e_already_scanned` | The ticket has already been used at the gate |
| -20005 | `e_payment_mismatch` | The amount paid does not equal the booking total |
| -20099 | (generic) | Any unexpected Oracle error, re-raised with `SQLERRM` |

Every subprogram also catches `NO_DATA_FOUND` (record not found) and `OTHERS` (any other Oracle error) and converts them into readable `-20099` messages.

### 5. Where do COMMITs happen?

Inside every procedure, not in the caller. `sp_book_tickets` commits after all seats are held. `sp_record_payment` commits after the payment, booking and ticket updates are all done. `sp_cancel_booking` commits after the release, cancellation and refund flag are all written. `sp_release_expired_holds` commits after each individual booking so a failure on one does not undo the others. The caller never needs to commit, which prevents partial commits from application code.

### 6. What does each window function tell the business?

| Query | Function | Insight | Decision |
|---|---|---|---|
| Revenue rank | `RANK()` | Best-earning events per venue | Book more of the top event type |
| Daily trend | `LAG()` | Sales growing or shrinking | Launch a promotion on a downward trend |
| Running total | `SUM() OVER` | Cumulative revenue over time | Check when a target was crossed |
| Status share | `RATIO_TO_REPORT()` | % of seats sold vs held vs available | Release held seats early if needed |
| Top buyers | `DENSE_RANK()` | Customers with the most tickets | Flag potential scalpers |

### 7. How is compilation proved?

Every script ends with `SHOW ERRORS`. After all scripts run, the test script queries `user_objects` and prints the status of every object. A status of `VALID` proves the object compiled without errors. Screenshots of the output showing the PDB name are in `screenshots/`.

### 8. Naming convention

| Type | Prefix | Example |
|---|---|---|
| Procedure | `sp_` | `sp_book_tickets` |
| Function | `fn_` | `fn_booking_total` |
| Package | `pkg_` | `pkg_ticketing` |
| Cursor | `cur_` | `cur_expired_bookings` |
| Exception | `e_` | `e_seat_unavailable` |
| Parameter | `p_` | `p_customer_id` |
| Local variable | `v_` | `v_total` |
| Constant | `c_` | `c_max_tickets` |

The convention prevents name collisions between parameters and column names (a common Oracle bug where `WHERE customer_id = customer_id` matches every row), makes the code readable to any developer, and makes search-and-replace safe.
