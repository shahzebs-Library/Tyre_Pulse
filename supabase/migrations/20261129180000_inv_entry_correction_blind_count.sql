-- 20261129180000_inv_entry_correction_blind_count.sql
-- STATUS: APPLIED LIVE 2026-11-29 with the owner's yes. Tested first in a rolled-back run (counter read the
-- quantity before; 0 rows, 0 events, empty list after; visible again once the count closed). Function body
-- checked against the live database by md5 after apply.
--
-- WHY (Codex merge review 2026-11-29): a counter with an open BLIND count could raise a correction from a
-- count line without a quantity; the server stored the hidden balance and the requester could then read it
-- on their own request row and its 'submitted' event. Sending a guessed quantity was also compared with
-- the balance. Live check the same day: 3 open blind counts, 0 correction requests, so nothing was shown.
--
-- WHAT: (1) while the balance is hidden from a user, their correction rows for that line are hidden too
-- (the events policy and inv_entry_correction_list read through the same RLS); they reappear when the count
-- closes. (2) The request function ignores the sent quantity for such a line and refuses a second location.
-- Approval is unchanged. The function body is otherwise identical to 20261129120000.
--
-- VERIFY (rolled back, as a counter with an open blind audit): request from the count line succeeds;
--   select count(*) from inventory_entry_corrections -> 0 for that line; same for events and the list RPC;
--   a super admin still sees it. As a user with no open blind audit: unchanged.
-- ROLLBACK: drop policy inventory_entry_corrections_blind_count; re-run the function from 20261129120000.

begin;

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
  -- A counter whose open blind count covers this line must learn nothing about it: the quantity they send
  -- is not compared (that would answer "is it N?") and no second location is accepted.
  if coalesce(public.inv_blind_hides_balance(v_org, v_l.site, v_loc, v_item), false) then
    v_seen := null;
    if v_move_loc is not null or v_move_qty is not null then
      raise exception 'Report stock found elsewhere after the blind count is reviewed.' using errcode = '22023';
    end if;
  end if;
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

drop policy if exists inventory_entry_corrections_blind_count on public.inventory_entry_corrections;
create policy inventory_entry_corrections_blind_count on public.inventory_entry_corrections
  as restrictive for select to authenticated
  using ((not (select public.inv_user_has_open_blind_audit()))
         or (not public.inv_blind_hides_balance(organisation_id, site, location_id, item_id)
             and (move_to_location_id is null or not public.inv_blind_hides_balance(
                    organisation_id,
                    (select l.site from public.inventory_locations l where l.id = move_to_location_id),
                    move_to_location_id, item_id))));

commit;
