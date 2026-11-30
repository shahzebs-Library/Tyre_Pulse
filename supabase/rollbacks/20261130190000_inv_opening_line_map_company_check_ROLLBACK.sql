-- =============================================================================
-- 20261130190000_inv_opening_line_map_company_check_ROLLBACK.sql
-- Restores public._inv_opening_line_map(uuid,jsonb) to its body before the
-- migration (20261120101000, renamed by 20261120107000). CREATE OR REPLACE keeps
-- the grants. After this rollback the item and location company check is gone, and so
-- is the version check: a late request can again write over a newer match, also from
-- the new web build (the old function ignores expected_revision). Take the mapping
-- screen out of use with it if that matters.
-- The column opening_balance_lines.map_revision is left in place (no DROP): the old
-- function does not read or change it, and applying the migration again carries on
-- from the stored numbers. Numbers do not move while the rollback is in force, so a
-- screen opened before the rollback must be reloaded after applying again.
-- =============================================================================

begin;
set local lock_timeout = '3s';

create or replace function public._inv_opening_line_map(p_line uuid, p jsonb)
returns void language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_l public.opening_balance_lines%rowtype; v public.opening_balance_batches%rowtype;
begin
  select * into v_l from public.opening_balance_lines where id = p_line;
  if not found then raise exception 'Line not found.' using errcode = 'P0002'; end if;
  v := public._inv_opening_batch_for_edit(v_l.batch_id);
  if coalesce(p->>'mapping_status', '') not in ('mapped','needs_review','excluded') then
    raise exception 'mapping_status must be mapped, needs_review or excluded.' using errcode = '22023';
  end if;
  if p->>'mapping_status' = 'mapped' and (nullif(coalesce(p->>'item_id', v_l.item_id::text), '') is null
     or nullif(coalesce(p->>'location_id', v_l.location_id::text), '') is null) then
    raise exception 'A mapped line needs an item and a location.' using errcode = '22023';
  end if;
  update public.opening_balance_lines set
    item_id = coalesce(nullif(p->>'item_id', '')::uuid, item_id),
    location_id = coalesce(nullif(p->>'location_id', '')::uuid, location_id),
    qty = coalesce(nullif(p->>'qty', '')::numeric, qty),
    unit_cost = case when p ? 'unit_cost' then nullif(p->>'unit_cost', '')::numeric else unit_cost end,
    mapping_status = p->>'mapping_status', notes = coalesce(p->>'notes', notes)
  where id = p_line;
end $fn$;

revoke all on function public._inv_opening_line_map(uuid, jsonb) from public, anon, authenticated;

commit;
