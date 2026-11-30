-- =============================================================================
-- 20261130190000_inv_opening_line_map_company_check_ROLLBACK.sql
-- Restores public._inv_opening_line_map(uuid,jsonb) to its body before the
-- migration (20261120101000, renamed by 20261120107000). CREATE OR REPLACE keeps
-- the grants. After this rollback the item and location company check is gone, and so
-- is the version check, for any caller of the old functions. The web build saves only
-- through inv_opening_batch_create_checked and inv_opening_line_map_checked, which now
-- refuse (42883, "not set up"), so it saves nothing: no match and no upload.
-- The column opening_balance_lines.map_revision is left in place (no DROP): the old
-- function does not read or change it, and applying the migration again carries on
-- from the stored numbers. Numbers do not move while the rollback is in force, so a
-- screen opened before the rollback must be reloaded after applying again.
-- Also restores inv_opening_batch_create (20261120107000) and the create call in
-- inv_pi_to_opening_batch: uploads are again written to whatever company is current.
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

-- The upload function as in 20261120107000.
create or replace function public.inv_opening_batch_create(p_payload jsonb) returns jsonb
language plpgsql security definer set search_path = public, pg_temp as $fn$
declare r jsonb; v_id uuid; l jsonb; v_line uuid; v_item uuid; v_loc uuid; v_org uuid := public.app_current_org();
  v_country text := coalesce(nullif(p_payload->>'country', ''), (select country[1] from public.profiles where id = auth.uid()));
  v_site text := upper(btrim(nullif(p_payload->>'site', ''))); v_seeded int := 0; v_n int := 0;
begin
  r := public._inv_req_begin('inv_opening_batch_create', p_payload); if r is not null then return r; end if;
  v_id := public._inv_opening_batch_create(v_country, v_site,
    coalesce(nullif(p_payload->>'reference', ''), 'OB-' || to_char(now(), 'YYYYMMDD') || '-' || upper(left(md5(p_payload->>'idempotency_key'), 6))),
    coalesce(nullif(p_payload->>'source', ''), 'import'));
  update public.opening_balance_batches set source_filename = p_payload->>'source_filename' where id = v_id;
  if coalesce(p_payload->>'source', '') = 'legacy_stock_records' then
    v_seeded := public._inv_opening_batch_seed_legacy(v_id);
  end if;
  for l in select value from jsonb_array_elements(coalesce(p_payload->'lines', '[]'::jsonb)) loop
    v_n := v_n + 1;
    v_item := coalesce(nullif(l->>'item_id', '')::uuid, (select m.id from public.material_master m where m.organisation_id = v_org
      and lower(coalesce(m.country, '')) = lower(coalesce(v_country, '')) and upper(m.item_code) = upper(btrim(l->>'item_code')) limit 1));
    v_loc := coalesce(nullif(l->>'location_id', '')::uuid, (select x.id from public.inventory_locations x where x.organisation_id = v_org
      and x.site = coalesce(upper(btrim(nullif(l->>'site', ''))), v_site) and x.code = upper(btrim(l->>'location_code')) limit 1));
    v_line := public._inv_opening_batch_add_line(v_id, jsonb_strip_nulls(jsonb_build_object('item_id', v_item, 'location_id', v_loc,
      'qty', l->'qty', 'unit_cost', l->'unit_cost', 'currency', l->>'currency', 'condition', l->>'condition',
      'ownership', l->>'ownership', 'source_ref', coalesce(l->>'source_ref', 'line ' || v_n),
      'source_description', coalesce(l->>'description', l->>'source_description'), 'notes', l->>'notes')));
    update public.opening_balance_lines set serial_no = nullif(l->>'serial_no', ''), uom = nullif(l->>'uom', ''),
      item_code_raw = l->>'item_code', location_code_raw = l->>'location_code',
      issues = coalesce(l->'issues', '[]'::jsonb),
      mapping_status = case when v_item is null or v_loc is null then 'needs_review' else mapping_status end
    where id = v_line;
  end loop;
  return public._inv_req_end('inv_opening_batch_create', p_payload,
    jsonb_build_object('batch_id', v_id, 'lines', v_n, 'seeded_legacy_lines', v_seeded));
end $fn$;

do $hand$
declare v_def text; v_new text := 'jsonb_build_object(''idempotency_key'', ''pi-ob-'' || s.id, ''country'', s.country,';
  v_old text := 'jsonb_build_object(''expected_organisation_id'', s.organisation_id, ''idempotency_key'', ''pi-ob-'' || s.id, ''country'', s.country,';
begin
  if to_regprocedure('public.inv_pi_to_opening_batch(jsonb)') is null then return; end if;
  v_def := pg_get_functiondef('public.inv_pi_to_opening_batch(jsonb)'::regprocedure);
  if position(v_old in v_def) = 0 then return; end if;
  execute replace(v_def, v_old, v_new);
end $hand$;

-- The web's entry points stay (no DROP) and refuse.
create or replace function public.inv_opening_batch_create_checked(p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path = public as $checked$
begin
  -- 20261130190000, rolled back
  raise exception 'The opening balance checks are not installed. Nothing was saved.' using errcode = '42883';
end $checked$;
revoke all on function public.inv_opening_batch_create_checked(jsonb) from public, anon;
grant execute on function public.inv_opening_batch_create_checked(jsonb) to authenticated;
create or replace function public.inv_opening_line_map_checked(p_payload jsonb) returns jsonb
language plpgsql security invoker set search_path = public as $checked$
begin
  -- 20261130190000, rolled back
  raise exception 'The opening balance checks are not installed. Nothing was saved.' using errcode = '42883';
end $checked$;
revoke all on function public.inv_opening_line_map_checked(jsonb) from public, anon;
grant execute on function public.inv_opening_line_map_checked(jsonb) to authenticated;

commit;
