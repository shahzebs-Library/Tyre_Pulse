-- Stock read speed (owner approved 2026-11-29: "Apply speed fix").
-- The blind-count policies on stock_records and tyre_items called
-- inv_blind_hides_balance() once PER ROW (a SECURITY DEFINER function cannot be
-- inlined), costing ~29 us/row: 160-169 ms for one org's 5,651 stock lines.
-- inv_user_has_open_blind_audit() takes no row value, so wrapped in (select ...)
-- it runs ONCE per query (InitPlan). A user with no open blind audit (almost
-- everyone) skips the per-row check entirely; a counter WITH an open blind audit
-- still gets the exact per-row check, so what anyone can see does not change.
-- Measured in a rolled-back session: 169 ms -> 4 ms.
-- Rollback: restore both policies to
--   using (not public.inv_blind_hides_balance(organisation_id, site, location_id, item_id))
-- and drop the function + index.

create or replace function public.inv_user_has_open_blind_audit()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select auth.uid() is not null and exists (
    select 1 from public.inventory_audits a
     where a.blind
       and auth.uid() in (a.counter_id, a.recount_counter_id)
       and public._inv_audit_open_for_counter(a.status));
$$;
revoke execute on function public.inv_user_has_open_blind_audit() from public;
revoke execute on function public.inv_user_has_open_blind_audit() from anon;
grant execute on function public.inv_user_has_open_blind_audit() to authenticated, service_role;

alter policy stock_records_blind_count on public.stock_records
  using ((not (select public.inv_user_has_open_blind_audit()))
         or not public.inv_blind_hides_balance(organisation_id, site, location_id, item_id));

alter policy tyre_items_blind_count on public.tyre_items
  using ((not (select public.inv_user_has_open_blind_audit()))
         or not public.inv_blind_hides_balance(organisation_id, site, location_id, item_id));

-- Paged register read orders by site then id within an org.
create index if not exists stock_records_org_site_id_idx
  on public.stock_records (organisation_id, site, id);
