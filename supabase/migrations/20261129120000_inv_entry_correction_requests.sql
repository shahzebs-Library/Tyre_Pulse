-- 20261129120000_inv_entry_correction_requests.sql
-- STATUS: AUTHORED, NOT APPLIED. Needs the owner's yes before it is applied to the live database.
--
-- PURPOSE (owner, 2026-11-29: "store keeper can make its correction there ... how many stock in which
-- location ... take pics ... one item available in many places")
--   A Store Keeper who finds that the quantity at ONE location (site / store / bin) is wrong asks for
--   it to be corrected, with photos. A DIFFERENT person decides; on approval the SERVER posts the
--   correction to the stock ledger in the same transaction. Nothing is edited in place.
--
--   * inventory_entry_corrections: one row per request, always about one stock location (the
--     stock_records row of that item at that location, or item + location when the item was found
--     where the system holds no row). It keeps what the requester SAW (current_qty, stock version),
--     the quantity counted there now (proposed_qty), a reason (list + note), 1 to 6 photos, and
--     optionally a SECOND location where missing stock was found (move_to_location_id, move_qty,
--     move_current_qty). source_kind/source_id say where it started: a location row, a sent count
--     line, or a movement the requester recorded.
--   * inventory_entry_correction_events: append-only history (submitted / approved / rejected /
--     cancelled) with the actor, shown on the item history.
--   * inv_entry_correction_request(p_payload): store roles that capture stock
--     (_inv_pi_can_capture: count or receive, or elevated), in scope. Idempotent on client_uuid
--     (a phone that sent while the answer was lost gets the same request back). One open request
--     per item and location. Photos must already be uploaded by the requester to
--     tyre-photos/<company>/stock_corrections/<client_uuid>/<n>.jpg.
--   * inv_entry_correction_cancel(p_payload): the requester withdraws their own open request.
--   * inv_entry_correction_decide(p_payload): a different person with "adjustment_approve", in
--     scope and, per owner decision 2026-11-24 (a count difference is posted only by an Admin or the
--     super admin), an Admin. Never the requester. Approve locks the stock row(s), refuses with
--     "Stock changed since this request, ask for a recount." when the quantity at the location is no
--     longer what the requester saw, and otherwise posts adjustment_up / adjustment_down through the
--     existing ledger function _inv_post (no second stock calculation), keyed
--     'stockcorr:<request id>' with the request id as source_doc_id. A move posts a second
--     adjustment_up at the found location at the source average cost so value travels with it.
--     Reject needs a note and changes no stock.
--   * inv_entry_correction_list(p_payload): requests for an item (history) or by status (approver).
--
--   RLS on; RESTRICTIVE org isolation; readable by the requester and by approvers in scope (country
--   and site); no direct client write (only the SECURITY DEFINER functions write).
--
-- VERIFY (after apply)
--   select to_regclass('public.inventory_entry_corrections') is not null;                              -- true
--   select relrowsecurity from pg_class where relname = 'inventory_entry_corrections';                  -- true
--   select has_function_privilege('anon', 'public.inv_entry_correction_request(jsonb)', 'EXECUTE');      -- false
--   select has_function_privilege('authenticated', 'public.inv_entry_correction_decide(jsonb)', 'EXECUTE'); -- true
--   select has_table_privilege('authenticated', 'public.inventory_entry_corrections', 'INSERT');         -- false
--
-- ROLLBACK
--   begin;
--   drop policy if exists stock_correction_photos_read on storage.objects;
--   drop function if exists public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
--     public.inv_entry_correction_decide(jsonb), public.inv_entry_correction_list(jsonb),
--     public.inv_entry_correction_can_read(text, text, uuid), public.inv_entry_correction_photo_can_read(text, uuid),
--     public._inv_corr_photos_ok(uuid, uuid, jsonb), public._inv_corr_event(uuid, uuid, text, jsonb);
--   drop table if exists public.inventory_entry_correction_events, public.inventory_entry_corrections;
--     -- only while they hold no decided rows you need; posted movements stay in the ledger regardless
--   commit;

begin;

create table if not exists public.inventory_entry_corrections (
  id uuid primary key default gen_random_uuid(),
  organisation_id uuid not null references public.organisations(id),
  client_uuid uuid not null,
  source_kind text not null default 'location' check (source_kind in ('location', 'count_line', 'stock_movement')),
  source_id uuid,
  country text,
  site text,
  item_id uuid not null,
  location_id uuid not null,
  stock_id uuid,
  stock_version integer,
  current_qty numeric not null check (current_qty >= 0),
  proposed_qty numeric not null check (proposed_qty >= 0 and proposed_qty <= 1000000),
  move_to_location_id uuid,
  move_qty numeric check (move_qty is null or (move_qty > 0 and move_qty <= 1000000)),
  move_current_qty numeric check (move_current_qty is null or move_current_qty >= 0),
  reason_code text not null check (reason_code in
    ('miscounted', 'found_elsewhere', 'damaged', 'missing', 'wrong_item', 'entry_error', 'other')),
  reason text check (reason is null or length(reason) <= 1000),
  photos jsonb not null default '[]'::jsonb,
  status text not null default 'submitted' check (status in ('submitted', 'approved', 'rejected', 'cancelled')),
  requested_by uuid not null,
  requested_at timestamptz not null default now(),
  decided_by uuid,
  decided_at timestamptz,
  decision_note text check (decision_note is null or length(decision_note) <= 1000),
  movement_id uuid,
  move_movement_id uuid,
  constraint inventory_entry_corrections_self_chk check (decided_by is null or decided_by <> requested_by),
  constraint inventory_entry_corrections_move_chk check (
    (move_to_location_id is null and move_qty is null and move_current_qty is null)
    or (move_to_location_id is not null and move_qty is not null and move_current_qty is not null
        and move_to_location_id <> location_id)),
  constraint inventory_entry_corrections_photos_chk check (
    jsonb_typeof(photos) = 'array' and jsonb_array_length(photos) between 1 and 6),
  constraint inventory_entry_corrections_client_key unique (organisation_id, client_uuid)
);

create unique index if not exists inventory_entry_corrections_one_open
  on public.inventory_entry_corrections (organisation_id, item_id, location_id)
  where status = 'submitted';
create index if not exists inventory_entry_corrections_org_status
  on public.inventory_entry_corrections (organisation_id, status, requested_at desc);
create index if not exists inventory_entry_corrections_item
  on public.inventory_entry_corrections (organisation_id, item_id, requested_at desc);
create index if not exists inventory_entry_corrections_requester
  on public.inventory_entry_corrections (requested_by, requested_at desc);

create table if not exists public.inventory_entry_correction_events (
  id uuid primary key default gen_random_uuid(),
  organisation_id uuid not null references public.organisations(id),
  request_id uuid not null references public.inventory_entry_corrections(id),
  event text not null check (event in ('submitted', 'approved', 'rejected', 'cancelled')),
  actor_id uuid not null,
  at timestamptz not null default now(),
  detail jsonb not null default '{}'::jsonb
);
create index if not exists inventory_entry_correction_events_req
  on public.inventory_entry_correction_events (request_id, at);

alter table public.inventory_entry_corrections enable row level security;
alter table public.inventory_entry_correction_events enable row level security;

create or replace function public.inv_entry_correction_can_read(p_country text, p_site text, p_requested_by uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $fn$
  select p_requested_by = auth.uid()
      or (coalesce(public.inv_can('adjustment_approve'), false)
          and coalesce(public._inv_scope_ok(p_country, p_site), false))
$fn$;

drop policy if exists inventory_entry_corrections_org_isolation on public.inventory_entry_corrections;
create policy inventory_entry_corrections_org_isolation on public.inventory_entry_corrections
  as restrictive for all to authenticated
  using (organisation_id = (select public.app_current_org()))
  with check (organisation_id = (select public.app_current_org()));
drop policy if exists inventory_entry_corrections_read on public.inventory_entry_corrections;
create policy inventory_entry_corrections_read on public.inventory_entry_corrections
  for select to authenticated
  using (public.inv_entry_correction_can_read(country, site, requested_by));

drop policy if exists inventory_entry_correction_events_org_isolation on public.inventory_entry_correction_events;
create policy inventory_entry_correction_events_org_isolation on public.inventory_entry_correction_events
  as restrictive for all to authenticated
  using (organisation_id = (select public.app_current_org()))
  with check (organisation_id = (select public.app_current_org()));
drop policy if exists inventory_entry_correction_events_read on public.inventory_entry_correction_events;
create policy inventory_entry_correction_events_read on public.inventory_entry_correction_events
  for select to authenticated
  using (exists (select 1 from public.inventory_entry_corrections r where r.id = request_id));

revoke all on public.inventory_entry_corrections, public.inventory_entry_correction_events from public, anon;
revoke insert, update, delete, truncate on public.inventory_entry_corrections,
  public.inventory_entry_correction_events from authenticated;
grant select on public.inventory_entry_corrections, public.inventory_entry_correction_events to authenticated;

create or replace function public._inv_corr_event(p_org uuid, p_request uuid, p_event text, p_detail jsonb)
returns void language sql security definer set search_path = public, pg_temp as $fn$
  insert into public.inventory_entry_correction_events(organisation_id, request_id, event, actor_id, detail)
  values (p_org, p_request, p_event, auth.uid(), coalesce(p_detail, '{}'::jsonb))
$fn$;

-- Every photo must be an exact path under this request's folder, already uploaded by the requester.
create or replace function public._inv_corr_photos_ok(p_org uuid, p_cu uuid, p_photos jsonb)
returns boolean language plpgsql stable security definer set search_path = public, pg_temp as $fn$
declare v text; v_prefix text := p_org::text || '/stock_corrections/' || p_cu::text || '/';
begin
  if jsonb_typeof(p_photos) is distinct from 'array' or jsonb_array_length(p_photos) not between 1 and 6 then
    return false;
  end if;
  for v in select jsonb_array_elements_text(p_photos) loop
    -- exact prefix (no LIKE: _ and % in text would be wildcards) and a numbered jpg after it
    if left(v, length(v_prefix)) <> v_prefix or substr(v, length(v_prefix) + 1) !~ '^[0-9]{1,2}\.jpg$' then
      return false;
    end if;
    if to_regclass('storage.objects') is not null and not exists (
         select 1 from storage.objects o where o.bucket_id = 'tyre-photos' and o.name = v and o.owner = auth.uid()) then
      return false;
    end if;
  end loop;
  return true;
end $fn$;

create or replace function public.inv_entry_correction_request(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare
  v_org uuid := public.app_current_org();
  v_cu uuid; v_src_kind text := lower(btrim(coalesce(p_payload->>'source_kind', 'location')));
  v_src uuid; v_line_cu uuid; v_stock uuid; v_item uuid; v_loc uuid; v_move_loc uuid;
  v_reason_code text := lower(btrim(coalesce(p_payload->>'reason_code', '')));
  v_reason text := nullif(btrim(coalesce(p_payload->>'reason', '')), '');
  v_prop numeric; v_seen numeric; v_move_qty numeric; v_move_seen numeric;
  v_photos jsonb := coalesce(p_payload->'photos', '[]'::jsonb);
  v_rec public.stock_records%rowtype; v_l public.inventory_locations%rowtype; v_ml public.inventory_locations%rowtype;
  v_row public.inventory_entry_corrections%rowtype; v_owner uuid; v_cur numeric; v_mcur numeric;
begin
  if not public.is_approved_and_unlocked() or v_org is null then
    raise exception 'Your account is not approved to send stock requests.' using errcode = '42501';
  end if;
  if not coalesce(public._inv_pi_can_capture(), false) then
    raise exception 'Stock permission to count or receive is required to ask for a stock correction.' using errcode = '42501';
  end if;
  begin
    v_cu := nullif(btrim(p_payload->>'client_uuid'), '')::uuid;
    v_src := nullif(btrim(p_payload->>'source_id'), '')::uuid;
    v_line_cu := nullif(btrim(p_payload->>'source_client_uuid'), '')::uuid;
    v_stock := nullif(btrim(p_payload->>'stock_id'), '')::uuid;
    v_item := nullif(btrim(p_payload->>'item_id'), '')::uuid;
    v_loc := nullif(btrim(p_payload->>'location_id'), '')::uuid;
    v_move_loc := nullif(btrim(p_payload->>'move_to_location_id'), '')::uuid;
  exception when invalid_text_representation then
    raise exception 'A request id and the stock location are required.' using errcode = '22023';
  end;
  if v_cu is null then raise exception 'A request id (client_uuid) is required.' using errcode = '22023'; end if;
  begin
    v_prop := nullif(btrim(coalesce(p_payload->>'proposed_qty', '')), '')::numeric;
    v_seen := nullif(btrim(coalesce(p_payload->>'current_qty', '')), '')::numeric;
    v_move_qty := nullif(btrim(coalesce(p_payload->>'move_qty', '')), '')::numeric;
    v_move_seen := nullif(btrim(coalesce(p_payload->>'move_current_qty', '')), '')::numeric;
  exception when others then
    raise exception 'Quantities must be numbers.' using errcode = '22023';
  end;

  -- Replay first: the same key returns the same request, whatever else the retry carries.
  perform pg_advisory_xact_lock(hashtextextended(v_org::text || ':entry-correction:' || v_cu::text, 0));
  select * into v_row from public.inventory_entry_corrections where organisation_id = v_org and client_uuid = v_cu;
  if found then
    if v_row.requested_by <> auth.uid() then
      raise exception 'This request key was already used by someone else.' using errcode = '42501';
    end if;
    return jsonb_build_object('id', v_row.id, 'status', v_row.status, 'replayed', true);
  end if;

  if v_src_kind not in ('location', 'count_line', 'stock_movement') then
    raise exception 'source_kind must be location, count_line or stock_movement.' using errcode = '22023';
  end if;
  if v_reason_code not in ('miscounted', 'found_elsewhere', 'damaged', 'missing', 'wrong_item', 'entry_error', 'other') then
    raise exception 'Pick a reason for the correction.' using errcode = '22023';
  end if;
  if (v_reason_code = 'other' and coalesce(length(v_reason), 0) < 3) or length(coalesce(v_reason, '')) > 1000 then
    raise exception 'Say what is wrong (3 to 1000 characters).' using errcode = '22023';
  end if;
  if v_prop is null or v_prop < 0 or v_prop > 1000000 then
    raise exception 'Enter the quantity counted at this location now (zero or more).' using errcode = '22023';
  end if;
  -- A blind counter never sees the system quantity, so a request started from a count line may omit it:
  -- the server then records the quantity at request time, and approval still refuses if it moved since.
  if (v_seen is null and v_src_kind <> 'count_line') or v_seen < 0 then
    raise exception 'The quantity you saw on the screen is required.' using errcode = '22023';
  end if;

  -- A count line or movement names its own stock location; the requester must own it.
  if v_src_kind = 'count_line' then
    if v_src is null and v_line_cu is not null then
      select l.id into v_src from public.inventory_count_lines l
       where l.organisation_id = v_org and l.client_uuid = v_line_cu and l.counter_id = auth.uid()
       order by l.counted_at desc nulls last limit 1;
    end if;
    select l.counter_id, l.item_id, l.location_id, l.stock_id into v_owner, v_item, v_loc, v_stock
      from public.inventory_count_lines l where l.id = v_src and l.organisation_id = v_org;
    if not found then raise exception 'Count line not found. Send it first.' using errcode = 'P0002'; end if;
    if v_owner is distinct from auth.uid() then
      raise exception 'Only the person who counted this line can ask for a correction from it.' using errcode = '42501';
    end if;
  elsif v_src_kind = 'stock_movement' then
    select coalesce(m.actor_id, m.created_by), m.item_id, m.location_id, m.stock_id into v_owner, v_item, v_loc, v_stock
      from public.stock_movements m where m.id = v_src and m.organisation_id = v_org;
    if not found then raise exception 'Movement not found.' using errcode = 'P0002'; end if;
    if v_owner is distinct from auth.uid() then
      raise exception 'Only the person who recorded this movement can ask for a correction from it.' using errcode = '42501';
    end if;
  end if;

  if v_stock is not null then
    select * into v_rec from public.stock_records where id = v_stock and organisation_id = v_org;
    if not found then raise exception 'Stock location not found.' using errcode = 'P0002'; end if;
    v_item := v_rec.item_id; v_loc := v_rec.location_id;
  end if;
  if v_item is null or v_loc is null then
    raise exception 'Name the stock line, or the item and the location.' using errcode = '22023';
  end if;
  select * into v_l from public.inventory_locations where id = v_loc and organisation_id = v_org;
  if not found then raise exception 'Location not found.' using errcode = 'P0002'; end if;
  if not exists (select 1 from public.material_master where id = v_item and organisation_id = v_org) then
    raise exception 'Item not found.' using errcode = 'P0002';
  end if;
  if v_stock is null then
    select * into v_rec from public.stock_records
     where organisation_id = v_org and item_id = v_item and location_id = v_loc
       and condition = 'new' and ownership = 'owned' and owner_supplier_id is null;
  end if;
  if not coalesce(public._inv_scope_ok(v_l.country, v_l.site), false) then
    raise exception 'This location is outside your country or site scope.' using errcode = '42501';
  end if;
  v_cur := coalesce(v_rec.qty_on_hand, 0);
  if v_seen is not null and v_seen <> v_cur then
    raise exception 'Stock changed since you opened it. Refresh and count again.' using errcode = 'PT409';
  end if;

  if v_move_loc is not null then
    if v_move_qty is null or v_move_qty <= 0 or v_move_seen is null then
      raise exception 'Say how many were found at the other location.' using errcode = '22023';
    end if;
    if v_move_loc = v_loc then
      raise exception 'The other location must differ from this one.' using errcode = '22023';
    end if;
    select * into v_ml from public.inventory_locations where id = v_move_loc and organisation_id = v_org;
    if not found or not v_ml.active then raise exception 'The other location was not found.' using errcode = 'P0002'; end if;
    if lower(btrim(coalesce(v_ml.country, ''))) <> lower(btrim(coalesce(v_l.country, ''))) then
      raise exception 'The other location must be in the same country.' using errcode = '22023';
    end if;
    if not coalesce(public._inv_scope_ok(v_ml.country, v_ml.site), false) then
      raise exception 'The other location is outside your country or site scope.' using errcode = '42501';
    end if;
    select coalesce(max(qty_on_hand), 0) into v_mcur from public.stock_records
     where organisation_id = v_org and item_id = v_item and location_id = v_move_loc
       and condition = 'new' and ownership = 'owned' and owner_supplier_id is null;
    if v_move_seen <> v_mcur then
      raise exception 'Stock changed since you opened it. Refresh and count again.' using errcode = 'PT409';
    end if;
  elsif v_move_qty is not null then
    raise exception 'Pick the other location where the stock was found.' using errcode = '22023';
  end if;
  -- (not for a blind count line: saying "same as the system" would reveal the hidden quantity)
  if v_prop = v_cur and v_move_loc is null and v_seen is not null then
    raise exception 'The quantity is the same as the system. Nothing to correct.' using errcode = '22023';
  end if;
  if not public._inv_corr_photos_ok(v_org, v_cu, v_photos) then
    raise exception 'Add at least one photo (up to 6), uploaded for this request.' using errcode = '22023';
  end if;

  begin
    insert into public.inventory_entry_corrections(organisation_id, client_uuid, source_kind, source_id, country, site,
      item_id, location_id, stock_id, stock_version, current_qty, proposed_qty, move_to_location_id, move_qty,
      move_current_qty, reason_code, reason, photos, requested_by)
    values (v_org, v_cu, v_src_kind, v_src, v_l.country, upper(btrim(v_l.site)), v_item, v_loc, v_rec.id, v_rec.version,
      v_cur, v_prop, v_move_loc, case when v_move_loc is not null then v_move_qty end,
      case when v_move_loc is not null then v_mcur end, v_reason_code, v_reason, v_photos, auth.uid())
    returning * into v_row;
  exception when unique_violation then
    raise exception 'A correction request is already open for this location.' using errcode = '23505';
  end;
  perform public._inv_corr_event(v_org, v_row.id, 'submitted',
    jsonb_build_object('current_qty', v_cur, 'proposed_qty', v_prop, 'move_qty', v_row.move_qty));
  return jsonb_build_object('id', v_row.id, 'status', v_row.status, 'replayed', false);
end $fn$;

create or replace function public.inv_entry_correction_cancel(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_row public.inventory_entry_corrections%rowtype; v_id uuid;
begin
  begin v_id := nullif(p_payload->>'id', '')::uuid;
  exception when invalid_text_representation then raise exception 'Request not found.' using errcode = 'P0002'; end;
  select * into v_row from public.inventory_entry_corrections
   where id = v_id and organisation_id = public.app_current_org() for update;
  if not found then raise exception 'Request not found.' using errcode = 'P0002'; end if;
  if v_row.requested_by <> auth.uid() then
    raise exception 'Only the person who asked can withdraw this request.' using errcode = '42501';
  end if;
  if v_row.status <> 'submitted' then
    raise exception 'This request was already decided.' using errcode = '22023';
  end if;
  update public.inventory_entry_corrections set status = 'cancelled', decided_at = now() where id = v_id;
  perform public._inv_corr_event(v_row.organisation_id, v_id, 'cancelled', '{}'::jsonb);
  return jsonb_build_object('id', v_id, 'status', 'cancelled');
end $fn$;

create or replace function public.inv_entry_correction_decide(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_row public.inventory_entry_corrections%rowtype; v_id uuid; v_org uuid := public.app_current_org();
  v_decision text := lower(btrim(coalesce(p_payload->>'decision', '')));
  v_note text := nullif(btrim(coalesce(p_payload->>'note', '')), '');
  v_rec public.stock_records%rowtype; v_cur numeric; v_mcur numeric; v_diff numeric; v_avg numeric;
  v_r jsonb; v_r2 jsonb; v_mov uuid; v_mov2 uuid; v_ref text; v_why text;
begin
  if not public.is_approved_and_unlocked() or not coalesce(public.inv_can('adjustment_approve'), false) then
    raise exception 'Stock permission "adjustment_approve" is required to decide a correction.' using errcode = '42501';
  end if;
  if v_decision not in ('approve', 'reject') then
    raise exception 'decision must be approve or reject.' using errcode = '22023';
  end if;
  if v_decision = 'reject' and v_note is null then
    raise exception 'Say why the correction is rejected.' using errcode = '22023';
  end if;
  begin v_id := nullif(p_payload->>'id', '')::uuid;
  exception when invalid_text_representation then raise exception 'Request not found.' using errcode = 'P0002'; end;
  select * into v_row from public.inventory_entry_corrections where id = v_id and organisation_id = v_org for update;
  if not found then raise exception 'Request not found.' using errcode = 'P0002'; end if;
  if v_row.requested_by = auth.uid() then
    raise exception 'You cannot decide your own correction request.' using errcode = '42501';
  end if;
  if not coalesce(public._inv_scope_ok(v_row.country, v_row.site), false) then
    raise exception 'This request is outside your country or site scope.' using errcode = '42501';
  end if;
  if v_row.status <> 'submitted' then
    raise exception 'This request was already decided.' using errcode = '22023';
  end if;

  if v_decision = 'reject' then
    update public.inventory_entry_corrections set status = 'rejected', decided_by = auth.uid(), decided_at = now(),
      decision_note = v_note where id = v_id;
    perform public._inv_corr_event(v_org, v_id, 'rejected', jsonb_build_object('note', v_note));
    return jsonb_build_object('id', v_id, 'status', 'rejected');
  end if;

  -- owner decision 2026-11-24: a count difference is posted only by an Admin or the super admin
  if not public.app_is_org_admin() then
    raise exception 'Only an Admin can post a stock correction.' using errcode = '42501';
  end if;

  -- Optimistic check: the stock at each location must still be what the requester saw.
  if v_row.stock_id is not null then
    select * into v_rec from public.stock_records where id = v_row.stock_id for update;
  else
    select * into v_rec from public.stock_records
     where organisation_id = v_org and item_id = v_row.item_id and location_id = v_row.location_id
       and condition = 'new' and ownership = 'owned' and owner_supplier_id is null
     for update;
  end if;
  v_cur := coalesce(v_rec.qty_on_hand, 0);
  if v_cur <> v_row.current_qty then
    raise exception 'Stock changed since this request, ask for a recount.' using errcode = 'PT409';
  end if;
  if v_row.move_to_location_id is not null then
    perform 1 from public.stock_records
     where organisation_id = v_org and item_id = v_row.item_id and location_id = v_row.move_to_location_id
       and condition = 'new' and ownership = 'owned' and owner_supplier_id is null for update;
    select coalesce(max(qty_on_hand), 0) into v_mcur from public.stock_records
     where organisation_id = v_org and item_id = v_row.item_id and location_id = v_row.move_to_location_id
       and condition = 'new' and ownership = 'owned' and owner_supplier_id is null;
    if v_mcur <> v_row.move_current_qty then
      raise exception 'Stock changed since this request, ask for a recount.' using errcode = 'PT409';
    end if;
  end if;

  v_ref := 'CORR-' || upper(left(replace(v_id::text, '-', ''), 8));
  v_why := 'Stock correction ' || v_ref || ': ' || v_row.reason_code || coalesce(' - ' || v_row.reason, '');
  v_avg := case when coalesce(v_rec.valued_qty, 0) > 0 then round(v_rec.valued_value / v_rec.valued_qty, 4) end;
  v_diff := v_row.proposed_qty - v_cur;
  if v_diff <> 0 then
    v_r := public._inv_post(jsonb_strip_nulls(jsonb_build_object('idempotency_key', 'stockcorr:' || v_id::text,
      'stock_id', v_rec.id, 'item_id', case when v_rec.id is null then v_row.item_id end,
      'location_id', case when v_rec.id is null then v_row.location_id end,
      'movement_type', case when v_diff > 0 then 'adjustment_up' else 'adjustment_down' end,
      'qty_change', v_diff, 'reason', v_why, 'reference_no', v_ref, 'source_doc_type', 'stock_correction',
      'source_doc_id', v_id::text, 'approval_ref', v_ref)), false);
    if v_r->>'status' = 'refused_shortage' then
      raise exception 'Posting would drive stock below zero or below reservations; ask for a recount.' using errcode = '23514';
    end if;
    v_mov := (v_r->>'movement_id')::uuid;
  end if;
  if v_row.move_to_location_id is not null then
    v_r2 := public._inv_post(jsonb_strip_nulls(jsonb_build_object('idempotency_key', 'stockcorr:' || v_id::text || ':to',
      'item_id', v_row.item_id, 'location_id', v_row.move_to_location_id, 'movement_type', 'adjustment_up',
      'qty_change', v_row.move_qty, 'unit_cost', v_avg, 'reason', v_why || ' (found here)', 'reference_no', v_ref,
      'source_doc_type', 'stock_correction', 'source_doc_id', v_id::text, 'approval_ref', v_ref)), false);
    v_mov2 := (v_r2->>'movement_id')::uuid;
  end if;

  update public.inventory_entry_corrections set status = 'approved', decided_by = auth.uid(), decided_at = now(),
    decision_note = v_note, movement_id = v_mov, move_movement_id = v_mov2 where id = v_id;
  perform public._inv_corr_event(v_org, v_id, 'approved',
    jsonb_build_object('movement_id', v_mov, 'move_movement_id', v_mov2, 'qty_change', v_diff, 'note', v_note));
  return jsonb_build_object('id', v_id, 'status', 'approved', 'movement_id', v_mov, 'move_movement_id', v_mov2,
    'reference', v_ref);
end $fn$;

-- Requests with names, for the item history and the approver's list. RLS applies (security invoker).
create or replace function public.inv_entry_correction_list(p_payload jsonb)
returns jsonb language plpgsql stable security invoker set search_path = public, pg_temp as $fn$
declare v_item uuid; v_status text := nullif(lower(btrim(coalesce(p_payload->>'status', ''))), '');
  v_limit int;
begin
  begin
    v_item := nullif(btrim(coalesce(p_payload->>'item_id', '')), '')::uuid;
    v_limit := least(greatest(coalesce(nullif(p_payload->>'limit', '')::int, 50), 1), 200);
  exception when others then raise exception 'item_id and limit must be valid.' using errcode = '22023'; end;
  return coalesce((select jsonb_agg(x order by x->>'requested_at' desc) from (
    select jsonb_build_object('id', r.id, 'status', r.status, 'source_kind', r.source_kind, 'country', r.country,
      'site', r.site, 'item_id', r.item_id, 'item_code', m.item_code, 'item_name', m.item_name,
      'location_id', r.location_id, 'location_code', l.code, 'location_name', l.name,
      'move_to_location_id', r.move_to_location_id, 'move_to_code', ml.code, 'move_to_name', ml.name,
      'current_qty', r.current_qty, 'proposed_qty', r.proposed_qty, 'move_qty', r.move_qty,
      'reason_code', r.reason_code, 'reason', r.reason, 'photos', r.photos,
      'requested_by', r.requested_by, 'requested_by_name', pr.full_name, 'requested_at', r.requested_at,
      'decided_by', r.decided_by, 'decided_by_name', pd.full_name, 'decided_at', r.decided_at,
      'decision_note', r.decision_note, 'movement_id', r.movement_id, 'move_movement_id', r.move_movement_id,
      'mine', r.requested_by = auth.uid()) x
      from public.inventory_entry_corrections r
      left join public.material_master m on m.id = r.item_id
      left join public.inventory_locations l on l.id = r.location_id
      left join public.inventory_locations ml on ml.id = r.move_to_location_id
      left join public.profiles pr on pr.id = r.requested_by
      left join public.profiles pd on pd.id = r.decided_by
     where (v_item is null or r.item_id = v_item) and (v_status is null or r.status = v_status)
     order by r.requested_at desc limit v_limit) s), '[]'::jsonb);
end $fn$;

-- Correction photos: the company folder wall (storage_company_folder_wall) keeps them inside the
-- company. Within it only the uploader and people who may read the request see them.
create or replace function public.inv_entry_correction_photo_can_read(p_name text, p_owner uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $fn$
  select p_owner = auth.uid()
      or exists (select 1 from public.inventory_entry_corrections r
                  where r.organisation_id = public.app_current_org() and r.photos ? p_name
                    and public.inv_entry_correction_can_read(r.country, r.site, r.requested_by))
$fn$;

do $st$
begin
  if to_regclass('storage.objects') is null then
    raise notice 'storage.objects not present; correction photo policy skipped';
    return;
  end if;
  execute 'drop policy if exists stock_correction_photos_read on storage.objects';
  execute $p$create policy stock_correction_photos_read on storage.objects as restrictive for select to authenticated
    using (bucket_id <> 'tyre-photos' or split_part(name, '/', 2) <> 'stock_corrections'
           or public.inv_entry_correction_photo_can_read(name, owner))$p$;
end $st$;

-- Grants: PUBLIC first, then anon by name (Supabase grants EXECUTE to anon at create time).
revoke all on function public._inv_corr_event(uuid, uuid, text, jsonb), public._inv_corr_photos_ok(uuid, uuid, jsonb)
  from public;
revoke all on function public._inv_corr_event(uuid, uuid, text, jsonb), public._inv_corr_photos_ok(uuid, uuid, jsonb)
  from anon, authenticated;
revoke all on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb), public.inv_entry_correction_list(jsonb),
  public.inv_entry_correction_can_read(text, text, uuid), public.inv_entry_correction_photo_can_read(text, uuid)
  from public;
revoke all on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb), public.inv_entry_correction_list(jsonb),
  public.inv_entry_correction_can_read(text, text, uuid), public.inv_entry_correction_photo_can_read(text, uuid)
  from anon;
grant execute on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb), public.inv_entry_correction_list(jsonb),
  public.inv_entry_correction_can_read(text, text, uuid), public.inv_entry_correction_photo_can_read(text, uuid)
  to authenticated, service_role;

commit;
