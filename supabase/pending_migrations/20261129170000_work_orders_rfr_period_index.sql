-- Repair Requests page, "RFR on job cards" tab: a period-bounded read.
--
-- STATUS: AUTHORED, NOT APPLIED. Lives in pending_migrations so no deploy
-- applies it; move it to supabase/migrations once someone with DB access has
-- reviewed it.
--
-- WHY. The page used to read every job card that names an RFR (~57k rows with
-- custom_data) and timed out ("The server took too long to answer"). It now
-- reads one period (default this month) and pages the table at 50 rows. The
-- read is
--   select ... from work_orders
--   where rfr_no is not null and country = $1
--     and opened_at between $from and $to
--   order by opened_at desc, id
--
-- MEASURED (read-only EXPLAIN ANALYZE, 2026-11-29, KSA, privileged role so RLS
-- is not in the number):
--   whole history, first 1,000 rows ......... 1,799 ms (Incremental Sort over
--                                              idx_work_orders_opened_at)
--   this month (406 rows) .....................     4.7 ms (bitmap scan on
--                                              idx_work_orders_opened_at,
--                                              2,005 rows removed by filter)
--   last 3 months (1,171 rows), warm ..........    18.8 ms; cold 1,802 ms
--                                              (6,397 non-RFR rows read and
--                                              discarded, 6,825 buffers)
--
-- The period bound alone fixes the timeout. This partial index only matters
-- for the longer windows on a cold cache: it holds RFR job cards only, already
-- in the page's sort order, so the 3-month read stops visiting the ~5x more
-- job cards that carry no RFR.
--
-- CONCURRENTLY so it does not lock work_orders; it therefore cannot run inside
-- a transaction block (run it on its own).

create index concurrently if not exists work_orders_rfr_country_opened_idx
  on public.work_orders (country, opened_at desc, id)
  where rfr_no is not null;

-- VERIFY (expect an Index Scan on work_orders_rfr_country_opened_idx and no
-- "Rows Removed by Filter"):
--   explain (analyze, buffers)
--   select id from public.work_orders
--   where rfr_no is not null and country = 'KSA'
--     and opened_at >= now() - interval '3 months'
--   order by opened_at desc, id;
--
-- ROLLBACK:
--   drop index concurrently if exists public.work_orders_rfr_country_opened_idx;
