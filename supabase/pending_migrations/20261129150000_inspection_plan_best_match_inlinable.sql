-- inspection_plan_best_match: same rule, written so Postgres can inline it (PERF, 2026-11-29)
-- STATUS: WRITTEN, NOT APPLIED. Needs owner approval.
--
-- WHY: get_schedule_adherence calls this once per plan (LEFT JOIN LATERAL). The function carried
-- `SET search_path`, which stops Postgres inlining a SQL function, so every plan ran it as a
-- separate query and re-evaluated the ~10 row-level-security InitPlans on inspections and
-- inspection_schedules each time (~4 ms per plan before any real work).
-- pg_stat_statements 2026-11-23..29: get_schedule_adherence 252 calls, mean 341 ms, max 7.5 s.
--
-- MEASURED in a rolled-back transaction, KSA-only Manager 34793423 (RLS on),
-- get_schedule_adherence(null, '2026-09-01', '2026-12-31') = 244 plans:
--   before                       2,978 ms / 3,166 ms (two runs)
--   reset search_path only       1,940 ms
--   THIS FILE (rewrite, no SET)  1,442 ms / 1,454 ms   (about 2x faster)
-- OUTPUT PROVEN IDENTICAL: md5 over every row (ordered by id) equal before/after for the Manager
-- (244 rows) and a super admin. An expression index on upper(btrim(asset_no)) was also tried and
-- gave NO gain: under RLS upper()/btrim() are not leakproof, so they cannot be index conditions.
--
-- WHAT CHANGED: (1) no `SET search_path` (every reference is already schema-qualified, and it is
-- SECURITY INVOKER, so there is nothing to hijack; same reasoning as inspection_plan_state, which
-- is left unpinned on purpose - expect one function_search_path_mutable lint for it); (2) the
-- inspection search is a correlated LATERAL with LIMIT 1 per plan, so the planner walks the
-- inspections for that asset instead of building a hash join over the whole table per plan.
-- Same filters, same "no later plan in between" rule, same ORDER BY and tiebreak. This is still
-- the ONE plan-matching rule: reconcile_inspection_plans calls this same function.
--
-- ROLLBACK: re-run the previous definition from 20261007110001_inspection_plan_reconcile.sql
-- (it sets search_path = public).

create or replace function public.inspection_plan_best_match(p_plan_id uuid)
 RETURNS TABLE(id uuid, inspection_date date, status text, inspector text)
 LANGUAGE sql
 STABLE
AS $function$
  select i.id, i.inspection_date, i.status, i.inspector
  from public.inspection_schedules p
  cross join lateral (
    select i.id, i.inspection_date, i.status, i.inspector
    from public.inspections i
    where upper(btrim(i.asset_no)) = upper(btrim(p.asset_no))
      and i.organisation_id is not distinct from p.organisation_id
      and (i.country is null or p.country is null or i.country = p.country)
      and i.inspection_date >= p.scheduled_date - public.inspection_plan_early_days()
      and not exists (
        select 1 from public.inspection_schedules q
        where q.id <> p.id
          and upper(btrim(q.asset_no)) = upper(btrim(p.asset_no))
          and q.organisation_id is not distinct from p.organisation_id
          and (q.country is null or p.country is null or q.country = p.country)
          and lower(coalesce(q.status, '')) not in ('cancelled', 'canceled')
          and q.scheduled_date > p.scheduled_date
          and q.scheduled_date <= i.inspection_date
      )
    order by (lower(coalesce(i.status, '')) = 'done') desc,
             abs(i.inspection_date - p.scheduled_date) asc, i.inspection_date asc, i.id asc
    limit 1
  ) i
  where p.id = p_plan_id
$function$
;
