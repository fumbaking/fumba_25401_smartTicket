-- =============================================================================
-- [Phase VI] trace/README.md — SQL Trace and TKPROF instructions
-- Student   : FUMBA Huriro
-- Student ID: 25401
-- Group     : B
-- Project   : SmartTicket (Smart Event Ticketing System)
-- Course    : INSY 8311 Database Development with PL/SQL (AUCA)
-- =============================================================================

# SQL Trace and TKPROF — Phase VI

## Two transactions traced

| # | Transaction | Script |
|---|---|---|
| 1 | `pkg_ticketing.book_tickets` — book 1 ticket | `trace/trace_tx1_book.sql` |
| 2 | `pkg_reports.print_event_revenue_rank` — revenue report | `trace/trace_tx2_report.sql` |

## How to run

```sql
-- Connect as fumba_admin, then:

-- Enable trace for this session
ALTER SESSION SET sql_trace = TRUE;
ALTER SESSION SET tracefile_identifier = 'smartticket_tx1';

-- Run transaction 1
@trace/trace_tx1_book.sql

-- Disable trace
ALTER SESSION SET sql_trace = FALSE;

-- Repeat for transaction 2 with identifier 'smartticket_tx2'
ALTER SESSION SET sql_trace = TRUE;
ALTER SESSION SET tracefile_identifier = 'smartticket_tx2';
@trace/trace_tx2_report.sql
ALTER SESSION SET sql_trace = FALSE;
```

## Find the trace files

```sql
SELECT value FROM v$diag_info WHERE name = 'Diag Trace';
```

## Format with TKPROF (run in OS shell)

```bash
tkprof <trace_dir>/smartticket_tx1_*.trc trace/tkprof_tx1_book.txt      explain=fumba_admin/<pwd>@//localhost:1521/b_25401_fumba_smartticket_db sys=no
tkprof <trace_dir>/smartticket_tx2_*.trc trace/tkprof_tx2_report.txt    explain=fumba_admin/<pwd>@//localhost:1521/b_25401_fumba_smartticket_db sys=no
```

## What to compare

| Metric | TX1 book_tickets | TX2 print_event_revenue_rank |
|---|---|---|
| Parse count | Low (bind variables reused) | Low |
| Execute count | 1 per ticket + 1 booking | 1 cursor open |
| Fetch count | Small (point lookups) | Higher (full scan) |
| Elapsed time | < 10 ms | Depends on data volume |
| Rows processed | 1 booking + N tickets | All confirmed bookings |

**Conclusion:** TX1 is OLTP — many small row-level operations with index lookups.
TX2 is analytical — fewer executes but more fetches and a full join across
bookings, booking_items, tickets and events.  Adding an index on
`bookings.status` would reduce the full scan in TX2.
