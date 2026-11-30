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
-- DEFECT 3 (commit review, 2026-12-01)
--   inv_opening_batch_create writes to app_current_org() at the time it runs. The browser
--   checks the company before sending, but the request names none: if the active company
--   changes in between, the batch is created in the other company, while the upload kept
--   on the device (and its retry) stays tied to the first one.
--
-- FIX 3
--   * the caller must send expected_organisation_id. Missing: 22023. Not the caller's
--     company now: PT409, nothing written.
--   * after writing, the batch and the saved request must both be that company's (the
--     company can change between two statements); otherwise PT409 and all is undone.
--   * a retry of a saved request, from the same company, is still answered as a replay;
--     from another company it is refused, so it cannot create a second batch there. A
--     replay is also refused unless it names the current company and the saved batch is
--     that company's (a request saved before this migration may not be).
--   * inv_pi_to_opening_batch (physical inventory hand-off), the only database caller,
--     now names the session's company (one line changed in its current body).
--
-- THE WEB'S ENTRY POINTS
--   The web saves only through inv_opening_batch_create_checked and
--   inv_opening_line_map_checked, which pass straight to the two functions above. They
--   exist only with these checks, and the rollback turns them into a refusal, so the
--   check travels with the write: no earlier "is it installed" question that a rollback
--   could make stale.
--
-- OTHER OPENING BALANCE WRITES (checked, not changed)
--   inv_opening_line_map and inv_opening_batch_submit (_inv_opening_batch_for_edit) and
--   inv_opening_batch_decide / _approve act on one stored batch or line and refuse it
--   when it is not the caller's company at that moment (P0002); posting refuses stock,
--   items and locations of another company. A company change can only refuse them, never
--   write into another company. add_line and seed_legacy are closed to clients and run
--   only inside the create. There is no server discard of a batch.
--
-- ORDER OF RELEASE: this migration first, then the web build.
--   * Read in the repository on 2026-12-01: no client on origin/main, in the Flutter app
--     or in the Expo app calls inv_opening_line_map. The web on origin/main does call
--     inv_opening_batch_create, with source 'file_upload', which the table's check
--     refuses, so that upload already fails; after this migration it is refused earlier
--     with a request to reload. Flutter and Expo do not call it (the physical inventory
--     hand-off is changed here). So applying this first breaks nothing that works in the
--     repository. Which builds are deployed was not checked.
--   * A caller that sends no expected_revision / expected_organisation_id is refused.
--   * Web build first: its entry points are missing, so mapping says it is not set up
--     and offers no save, and an upload is told so and saves nothing. The same holds
--     after the rollback.
--
-- PRE-FLIGHT (.claude/skills/database-migration-safety)
--   Preconditions  aborts, changing nothing, unless the table and _inv_scope_ok exist,
--                  both functions have the expected old body (or already this one:
--                  re-running is safe), the two web entry points are absent or from
--                  this migration, map_revision is absent or already as here, and
--                  inv_pi_to_opening_batch, when installed, holds the expected create
--                  call exactly once (or already names the company).
--   Data loss      none. No DROP, DELETE, TRUNCATE or type change; no backfill.
--                  One additive column with a constant default (no table rewrite).
--   Rename/removal none. Existing RPC signatures and results unchanged; two RPCs added.
--   Old clients    see ORDER OF RELEASE.
--   CHECK/FK/index none.      Triggers  none.      RLS  unchanged; the table's existing
--                  read grant covers the new column.
--   Locks          ALTER TABLE ADD COLUMN takes a brief exclusive lock on
--                  opening_balance_lines; a few function replacements. lock_timeout 3s.
--   DEFINER        both stay SECURITY DEFINER, search_path = public, pg_temp. The line
--                  mapping stays closed to clients, the upload stays open to signed-in
--                  users only (revoke and grant re-asserted). The two web entry points
--                  are SECURITY INVOKER, signed-in users only.
--   PostgREST      no 40001.
--   Duration       instant. Rollback: see the rollback file.
--
-- VERIFY (read only; expect: t, t, f, t, t, integer NO 0, t, t, t, t)
-- >>> verify check
--   select position('Location not found in your company.' in d) > 0 as company_check,
--          position('PT409' in d) > 0 as version_check,
--          has_function_privilege('authenticated','public._inv_opening_line_map(uuid,jsonb)','EXECUTE') as inner_open,
--          has_function_privilege('authenticated','public.inv_opening_line_map(jsonb)','EXECUTE') as rpc_open,
--          has_column_privilege('authenticated','public.opening_balance_lines','map_revision','SELECT') as readable,
--          (select data_type || ' ' || is_nullable || ' ' || column_default from information_schema.columns
--            where table_schema = 'public' and table_name = 'opening_balance_lines' and column_name = 'map_revision') as col,
--          position('expected_organisation_id' in pg_get_functiondef('public.inv_opening_batch_create(jsonb)'::regprocedure)) > 0 as upload_check,
--          has_function_privilege('authenticated','public.inv_opening_batch_create(jsonb)','EXECUTE')
--            and not has_function_privilege('anon','public.inv_opening_batch_create(jsonb)','EXECUTE') as upload_grants,
--          coalesce(position('''expected_organisation_id'', s.organisation_id' in
--            pg_get_functiondef(to_regprocedure('public.inv_pi_to_opening_batch(jsonb)'))) > 0, true) as hand_off_names_company,
--          (select count(*) = 2 from pg_proc p where p.oid in (to_regprocedure('public.inv_opening_batch_create_checked(jsonb)'),
--              to_regprocedure('public.inv_opening_line_map_checked(jsonb)'))
--            and position('select public.' || replace(p.proname, '_checked', '') || '(p_payload)' in p.prosrc) > 0
--            and has_function_privilege('authenticated', p.oid, 'EXECUTE')
--            and not has_function_privilege('anon', p.oid, 'EXECUTE')) as web_entries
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
  if to_regprocedure('public.inv_opening_batch_create(jsonb)') is null then
    raise exception 'Precondition: inv_opening_batch_create(jsonb) is missing. Nothing applied.';
  end if;
  select regexp_replace(prosrc, '\s+', '', 'g') into v_src
    from pg_proc where oid = 'public.inv_opening_batch_create(jsonb)'::regprocedure;
  -- body of 20261120107000, white space removed
  if v_src <> regexp_replace($old$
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
end $old$, '\s+', '', 'g') and position('20261130190000' in v_src) = 0 then
    raise exception 'Precondition: inv_opening_batch_create is not the expected body. Nothing applied.';
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
       where n.nspname = 'public' and p.proname in ('inv_opening_batch_create_checked', 'inv_opening_line_map_checked')
         and position('20261130190000' in p.prosrc) = 0) then
    raise exception 'Precondition: a function with a web entry point name already exists. Nothing applied.';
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

-- 20261130190000: as in 20261120107000, plus the company the upload was prepared for.
create or replace function public.inv_opening_batch_create(p_payload jsonb) returns jsonb
language plpgsql security definer set search_path = public, pg_temp as $fn$
declare r jsonb; v_id uuid; l jsonb; v_line uuid; v_item uuid; v_loc uuid; v_org uuid := public.app_current_org();
  v_country text := coalesce(nullif(p_payload->>'country', ''), (select country[1] from public.profiles where id = auth.uid()));
  v_site text := upper(btrim(nullif(p_payload->>'site', ''))); v_seeded int := 0; v_n int := 0;
  v_expected text := lower(nullif(btrim(coalesce(p_payload->>'expected_organisation_id', '')), ''));
begin
  r := public._inv_req_begin('inv_opening_batch_create', p_payload);
  -- 20261130190000: the batch is written only to the company the upload was prepared for.
  -- A saved request answered again is held to the same rule: one saved before this
  -- check existed may name one company and hold a batch of another.
  if v_expected is null then
    raise exception 'Reload this page, then upload the file again: the request did not say which company it is for.'
      using errcode = '22023';
  end if;
  if v_expected is distinct from v_org::text then
    raise exception 'Your company changed since this upload was prepared. Nothing was saved.' using errcode = 'PT409';
  end if;
  if r is not null then
    if not exists (select 1 from public.opening_balance_batches
         where id = (r->>'batch_id')::uuid and organisation_id = v_org) then
      raise exception 'This upload was saved under another company. Nothing new was saved. Check the batch list of each of your companies.'
        using errcode = 'PT409';
    end if;
    return r;
  end if;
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
  r := public._inv_req_end('inv_opening_batch_create', p_payload,
    jsonb_build_object('batch_id', v_id, 'lines', v_n, 'seeded_legacy_lines', v_seeded));
  -- 20261130190000: the company can change while this runs (each statement reads it
  -- afresh). The batch and the saved request must both be the named company's, or all
  -- of it is undone.
  if not exists (select 1 from public.opening_balance_batches where id = v_id and organisation_id = v_org)
     or not exists (select 1 from public.inventory_rpc_requests where organisation_id = v_org
          and idempotency_key = btrim(p_payload->>'idempotency_key')) then
    raise exception 'Your company changed while this upload was being saved. Nothing was saved.' using errcode = 'PT409';
  end if;
  return r;
end $fn$;
revoke all on function public.inv_opening_batch_create(jsonb) from public, anon;
grant execute on function public.inv_opening_batch_create(jsonb) to authenticated;

-- The physical inventory hand-off creates its batch through that function: it names the
-- session's company (it has already refused a session of any other company).
do $hand$
declare v_def text; v_old text := 'jsonb_build_object(''idempotency_key'', ''pi-ob-'' || s.id, ''country'', s.country,';
  v_new text := 'jsonb_build_object(''expected_organisation_id'', s.organisation_id, ''idempotency_key'', ''pi-ob-'' || s.id, ''country'', s.country,';
begin
  if to_regprocedure('public.inv_pi_to_opening_batch(jsonb)') is null then return; end if;
  v_def := pg_get_functiondef('public.inv_pi_to_opening_batch(jsonb)'::regprocedure);
  if position(v_new in v_def) > 0 then return; end if;
  if (length(v_def) - length(replace(v_def, v_old, ''))) / length(v_old) <> 1 then
    raise exception 'Precondition: inv_pi_to_opening_batch does not hold the expected create call. Nothing applied.';
  end if;
  execute replace(v_def, v_old, v_new);
end $hand$;

-- The web's entry points (see THE WEB'S ENTRY POINTS above).
create or replace function public.inv_opening_batch_create_checked(p_payload jsonb) returns jsonb
language sql security invoker set search_path = public as $checked$
  -- 20261130190000
  select public.inv_opening_batch_create(p_payload)
$checked$;
revoke all on function public.inv_opening_batch_create_checked(jsonb) from public, anon;
grant execute on function public.inv_opening_batch_create_checked(jsonb) to authenticated;
create or replace function public.inv_opening_line_map_checked(p_payload jsonb) returns jsonb
language sql security invoker set search_path = public as $checked$
  -- 20261130190000
  select public.inv_opening_line_map(p_payload)
$checked$;
revoke all on function public.inv_opening_line_map_checked(jsonb) from public, anon;
grant execute on function public.inv_opening_line_map_checked(jsonb) to authenticated;

commit;
