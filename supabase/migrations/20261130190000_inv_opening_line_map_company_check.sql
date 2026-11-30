-- =============================================================================
-- 20261130190000_inv_opening_line_map_company_check.sql
-- STATUS: AUTHORED, NOT APPLIED TO ANY DATABASE. Apply only on the owner's yes.
--         Rollback: supabase/rollbacks/20261130190000_inv_opening_line_map_company_check_ROLLBACK.sql
--
-- DEFECT (read in the repository, 2026-11-30; the live database was not read)
--   inv_opening_line_map -> _inv_opening_line_map (20261120101000, renamed by
--   20261120107000) writes item_id and location_id from the payload after checking
--   only the batch (company, draft, preparer). The foreign keys accept any row, so
--   a preparer who sends the id of another company's item or location gets it stored
--   on the line. Its siblings do check: _inv_opening_batch_add_line refuses an item
--   or location outside the company, and posting (_inv_post) refuses both and a
--   location outside the approver's country or site scope. So no stock can be posted
--   to such a line, but the line is stored wrong and the approval then fails.
--
-- FIX (same function, nothing else changed)
--   * item_id / location_id sent by the caller must belong to the batch's company
--     (42501, the add-line messages). A line saved as "mapped" is checked on its
--     final item and location, also when they were already on the line.
--   * a location_id sent by the caller must be inside the caller's country and site
--     scope (_inv_scope_ok, as posting does; 42501).
--   * excluding a line, or marking it for review without sending ids, still works,
--     so a line that already holds a wrong id can be excluded or re-mapped.
--
-- DEFECT 2 (commit review, 2026-12-01)
--   The update takes no account of what the line held when the caller chose the change,
--   and any request reference is accepted: an earlier request that arrives after a later
--   one (a slow network, another tab or device) writes over the newer match.
--
-- FIX 2
--   * opening_balance_lines.map_revision (new, integer, starts at 0) counts the changes
--     saved by this function.
--   * the caller must send expected_revision, the number the line had when the change was
--     chosen. Missing: 22023. Different from the line now: PT409, nothing written.
--     A number, not the current item and location: a line changed and changed back
--     still refuses the old request.
--   * the line is read again, and locked, after the batch lock, so two requests are
--     decided one after the other on what is really stored.
--   * a retry of a saved request (same reference, same payload) is still answered as a
--     replay before this check and writes nothing.
--   Only this function changes a line's mapping once a client can have read it; the
--   physical inventory promotion sets mapping_status while it creates the batch.
--
-- ORDER OF RELEASE: this migration first, then the web build.
--   * Read in the repository on 2026-12-01: no client on origin/main, in the Flutter app
--     or in the Expo app calls inv_opening_line_map, so applying this first breaks no
--     released screen. Which builds are deployed was not checked.
--   * A caller that sends no expected_revision is refused and told to reload.
--   * Web build first: the mapping panel cannot read map_revision, says the feature is
--     not set up and offers no save. Nothing is written.
--
-- PRE-FLIGHT (.claude/skills/database-migration-safety)
--   Preconditions  aborts, changing nothing, unless the table and _inv_scope_ok exist,
--                  the function has the expected old body (or already this one:
--                  re-running is safe) and map_revision is absent or already as here.
--   Data loss      none. No DROP, DELETE, TRUNCATE or type change; no backfill.
--                  One additive column with a constant default (no table rewrite).
--   Rename/removal none. Public RPC signature and results unchanged.
--   Old clients    see ORDER OF RELEASE.
--   CHECK/FK/index none.      Triggers  none.      RLS  unchanged; the table's existing
--                  read grant covers the new column.
--   Locks          ALTER TABLE ADD COLUMN takes a brief exclusive lock on
--                  opening_balance_lines; one CREATE OR REPLACE FUNCTION. lock_timeout 3s.
--   DEFINER        stays SECURITY DEFINER, search_path = public, pg_temp; stays
--                  closed to clients (revoke re-asserted).
--   PostgREST      no 40001.
--   Duration       instant. Rollback: see the rollback file.
--
-- VERIFY (read only; expect: t, t, f, t, t, integer NO 0)
-- >>> verify check
--   select position('Location not found in your company.' in d) > 0 as company_check,
--          position('PT409' in d) > 0 as version_check,
--          has_function_privilege('authenticated','public._inv_opening_line_map(uuid,jsonb)','EXECUTE') as inner_open,
--          has_function_privilege('authenticated','public.inv_opening_line_map(jsonb)','EXECUTE') as rpc_open,
--          has_column_privilege('authenticated','public.opening_balance_lines','map_revision','SELECT') as readable,
--          (select data_type || ' ' || is_nullable || ' ' || column_default from information_schema.columns
--            where table_schema = 'public' and table_name = 'opening_balance_lines' and column_name = 'map_revision') as col
--     from pg_get_functiondef('public._inv_opening_line_map(uuid,jsonb)'::regprocedure) as d;
-- <<< verify check
--
-- EXISTING WRONG LINES (READ ONLY; run as a privileged reader). No row = none.
-- >>> wrong line check
--   select l.organisation_id, l.batch_id, b.reference, b.status, l.id as line_id, l.line_no, l.mapping_status,
--          (l.item_id is not null and m.organisation_id is distinct from l.organisation_id) as wrong_item,
--          (l.location_id is not null and x.organisation_id is distinct from l.organisation_id) as wrong_location
--     from public.opening_balance_lines l
--     join public.opening_balance_batches b on b.id = l.batch_id
--     left join public.material_master m on m.id = l.item_id
--     left join public.inventory_locations x on x.id = l.location_id
--    where (l.item_id is not null and m.organisation_id is distinct from l.organisation_id)
--       or (l.location_id is not null and x.organisation_id is distinct from l.organisation_id)
--    order by b.reference, l.line_no;
-- <<< wrong line check
--
-- Behaviour: supabase/tests/inventory_opening_line_map.test.mjs (PGlite).
-- =============================================================================

begin;
set local lock_timeout = '3s';

do $pre$
declare v_src text;
  -- body of 20261120101000 (renamed to _inv_opening_line_map by 20261120107000), white space removed
  v_old text := regexp_replace($old$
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
end $old$, '\s+', '', 'g');
begin
  if to_regprocedure('public._inv_opening_line_map(uuid,jsonb)') is null
     or to_regprocedure('public._inv_scope_ok(text,text)') is null
     or to_regclass('public.opening_balance_lines') is null then
    raise exception 'Precondition: the line table, mapping or scope function is missing. Nothing applied.';
  end if;
  if exists (select 1 from information_schema.columns
       where table_schema = 'public' and table_name = 'opening_balance_lines' and column_name = 'map_revision'
         and (data_type <> 'integer' or is_nullable <> 'NO' or column_default is distinct from '0')) then
    raise exception 'Precondition: opening_balance_lines.map_revision exists with another definition. Nothing applied.';
  end if;
  select regexp_replace(prosrc, '\s+', '', 'g') into v_src
    from pg_proc where oid = 'public._inv_opening_line_map(uuid,jsonb)'::regprocedure;
  if v_src <> v_old and position('20261130190000' in v_src) = 0 then
    raise exception 'Precondition: _inv_opening_line_map is not the expected body. Nothing applied.';
  end if;
end $pre$;

alter table public.opening_balance_lines add column if not exists map_revision integer not null default 0;
comment on column public.opening_balance_lines.map_revision is
  'Changes saved by _inv_opening_line_map. A change must name the number it was chosen against.';

create or replace function public._inv_opening_line_map(p_line uuid, p jsonb)
returns void language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_l public.opening_balance_lines%rowtype; v public.opening_balance_batches%rowtype;
  v_item uuid; v_loc uuid; v_check uuid; v_country text; v_site text;
begin
  select * into v_l from public.opening_balance_lines where id = p_line;
  if not found then raise exception 'Line not found.' using errcode = 'P0002'; end if;
  v := public._inv_opening_batch_for_edit(v_l.batch_id);
  -- 20261130190000: the line as it is now that the batch is locked.
  select * into v_l from public.opening_balance_lines where id = p_line for update;
  if not found then raise exception 'Line not found.' using errcode = 'P0002'; end if;
  if coalesce(p->>'mapping_status', '') not in ('mapped','needs_review','excluded') then
    raise exception 'mapping_status must be mapped, needs_review or excluded.' using errcode = '22023';
  end if;
  -- A change is applied only to the version of the line it was chosen against.
  if nullif(p->>'expected_revision', '') is null then
    raise exception 'Reload this page, then change the line: the request did not say which version of the line it changes.'
      using errcode = '22023';
  end if;
  if p->>'expected_revision' <> v_l.map_revision::text then
    raise exception 'This line changed since you opened it. Check it, then try again.' using errcode = 'PT409';
  end if;
  if p->>'mapping_status' = 'mapped' and (nullif(coalesce(p->>'item_id', v_l.item_id::text), '') is null
     or nullif(coalesce(p->>'location_id', v_l.location_id::text), '') is null) then
    raise exception 'A mapped line needs an item and a location.' using errcode = '22023';
  end if;
  -- 20261130190000: the item and location must be the company's own; a location the
  -- caller picks must also be inside the caller's country and site scope.
  v_item := nullif(p->>'item_id', '')::uuid;
  v_loc := nullif(p->>'location_id', '')::uuid;
  v_check := case when p->>'mapping_status' = 'mapped' then coalesce(v_item, v_l.item_id) else v_item end;
  if v_check is not null and not exists (select 1 from public.material_master
       where id = v_check and organisation_id = v.organisation_id) then
    raise exception 'Item not found in your company.' using errcode = '42501';
  end if;
  v_check := case when p->>'mapping_status' = 'mapped' then coalesce(v_loc, v_l.location_id) else v_loc end;
  if v_check is not null then
    select country, site into v_country, v_site from public.inventory_locations
     where id = v_check and organisation_id = v.organisation_id;
    if not found then raise exception 'Location not found in your company.' using errcode = '42501'; end if;
    if v_loc is not null and not public._inv_scope_ok(v_country, v_site) then
      raise exception 'This location is outside your country or site scope.' using errcode = '42501';
    end if;
  end if;
  update public.opening_balance_lines set
    item_id = coalesce(v_item, item_id),
    location_id = coalesce(v_loc, location_id),
    qty = coalesce(nullif(p->>'qty', '')::numeric, qty),
    unit_cost = case when p ? 'unit_cost' then nullif(p->>'unit_cost', '')::numeric else unit_cost end,
    mapping_status = p->>'mapping_status', notes = coalesce(p->>'notes', notes),
    map_revision = map_revision + 1
  where id = p_line;
end $fn$;

revoke all on function public._inv_opening_line_map(uuid, jsonb) from public, anon, authenticated;

commit;
