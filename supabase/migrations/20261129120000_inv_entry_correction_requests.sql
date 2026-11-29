-- 20261129120000_inv_entry_correction_requests.sql
-- STATUS: AUTHORED, NOT APPLIED. Needs the owner's yes before it is applied to the live database.
--
-- PURPOSE
--   A Store Keeper who sent a count line, or posted a stock movement, and then sees it was
--   wrong has no way to say so today: a submitted count line is read only on the phone, and
--   only an approver ("adjustment_approve") can reverse a movement (_inv_reverse_movement).
--   The existing card-correction table (material_correction_requests) only accepts the
--   catalogue targets 'canonical' / 'variant', so it cannot point at a count line or a
--   movement.
--
--   This adds a REQUEST, never an edit:
--   * inventory_entry_corrections: one row per request. The original record is never
--     changed. The counter's count line stays as sent; the movement stays posted.
--   * inv_entry_correction_request(p_payload): the person who counted the line (counter_id)
--     or posted the movement (created_by / actor_id) asks for a correction, with a reason and
--     optionally the quantity they believe is right. Idempotent on client_uuid; one open
--     request per entry. A count line may be named by the phone's own line client_uuid
--     (target_client_uuid) because the phone never learns the server row id.
--   * inv_entry_correction_cancel(p_payload): the requester withdraws their own open request.
--   * inv_entry_correction_decide(p_payload): a DIFFERENT person holding "adjustment_approve",
--     in scope for the site, accepts or rejects (a rejection needs a note). Accepting records
--     the decision only. The stock itself is still corrected through the existing governed
--     paths (recount assignment, discrepancy review, movement reversal), so segregation of
--     duties is unchanged: the counter can never overwrite their own count.
--
--   RLS on; RESTRICTIVE org isolation; readable by the requester and by approvers in scope;
--   no direct client write (only the SECURITY DEFINER functions write).
--
-- VERIFY (after apply)
--   select to_regclass('public.inventory_entry_corrections') is not null;                          -- true
--   select relrowsecurity from pg_class where relname = 'inventory_entry_corrections';              -- true
--   select has_function_privilege('anon', 'public.inv_entry_correction_request(jsonb)', 'EXECUTE');  -- false
--   select has_function_privilege('authenticated', 'public.inv_entry_correction_request(jsonb)', 'EXECUTE'); -- true
--   select has_table_privilege('authenticated', 'public.inventory_entry_corrections', 'INSERT');     -- false
--
-- ROLLBACK
--   begin;
--   drop function if exists public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
--     public.inv_entry_correction_decide(jsonb), public.inv_entry_correction_can_read(text, text, uuid);
--   drop table if exists public.inventory_entry_corrections;  -- only while it holds no decided rows you need
--   commit;

begin;

create table if not exists public.inventory_entry_corrections (
  id uuid primary key default gen_random_uuid(),
  organisation_id uuid not null references public.organisations(id),
  client_uuid uuid not null,
  target_kind text not null check (target_kind in ('count_line', 'stock_movement')),
  target_id uuid not null,
  country text,
  site text,
  item_id uuid,
  audit_id uuid,
  stock_id uuid,
  recorded_qty numeric,
  proposed_qty numeric check (proposed_qty is null or (proposed_qty >= 0 and proposed_qty <= 1000000)),
  reason text not null check (length(btrim(reason)) between 3 and 1000),
  status text not null default 'submitted' check (status in ('submitted', 'approved', 'rejected', 'cancelled')),
  requested_by uuid not null,
  requested_at timestamptz not null default now(),
  decided_by uuid,
  decided_at timestamptz,
  decision_note text check (decision_note is null or length(decision_note) <= 1000),
  constraint inventory_entry_corrections_self_chk check (decided_by is null or decided_by <> requested_by),
  constraint inventory_entry_corrections_client_key unique (organisation_id, client_uuid)
);

create unique index if not exists inventory_entry_corrections_one_open
  on public.inventory_entry_corrections (organisation_id, target_kind, target_id)
  where status = 'submitted';
create index if not exists inventory_entry_corrections_org_status
  on public.inventory_entry_corrections (organisation_id, status, requested_at desc);
create index if not exists inventory_entry_corrections_requester
  on public.inventory_entry_corrections (requested_by, requested_at desc);

alter table public.inventory_entry_corrections enable row level security;

create or replace function public.inv_entry_correction_can_read(p_country text, p_site text, p_requested_by uuid)
returns boolean language sql stable security definer set search_path = public, pg_temp as $fn$
  select p_requested_by = auth.uid()
      or (coalesce(public.inv_can('adjustment_approve'), false)
          and coalesce(public._inv_scope_ok(p_country, p_site), false))
$fn$;
revoke all on function public.inv_entry_correction_can_read(text, text, uuid) from public;
revoke all on function public.inv_entry_correction_can_read(text, text, uuid) from anon;
grant execute on function public.inv_entry_correction_can_read(text, text, uuid) to authenticated, service_role;

drop policy if exists inventory_entry_corrections_org_isolation on public.inventory_entry_corrections;
create policy inventory_entry_corrections_org_isolation on public.inventory_entry_corrections
  as restrictive for all to authenticated
  using (organisation_id = (select public.app_current_org()))
  with check (organisation_id = (select public.app_current_org()));
drop policy if exists inventory_entry_corrections_read on public.inventory_entry_corrections;
create policy inventory_entry_corrections_read on public.inventory_entry_corrections
  for select to authenticated
  using (public.inv_entry_correction_can_read(country, site, requested_by));

revoke all on public.inventory_entry_corrections from public, anon;
revoke insert, update, delete, truncate on public.inventory_entry_corrections from authenticated;
grant select on public.inventory_entry_corrections to authenticated;

create or replace function public.inv_entry_correction_request(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare
  v_org uuid := public.app_current_org();
  v_cu uuid; v_kind text := lower(btrim(coalesce(p_payload->>'target_kind', '')));
  v_target uuid; v_reason text := btrim(coalesce(p_payload->>'reason', ''));
  v_prop numeric; v_row public.inventory_entry_corrections%rowtype;
  v_country text; v_site text; v_item uuid; v_audit uuid; v_stock uuid; v_qty numeric; v_owner uuid;
  v_audit_status text; v_mtype text; v_line_cu uuid;
begin
  if not public.is_approved_and_unlocked() then
    raise exception 'Your account is not approved to send stock requests.' using errcode = '42501';
  end if;
  begin
    v_cu := nullif(btrim(p_payload->>'client_uuid'), '')::uuid;
    v_target := nullif(btrim(p_payload->>'target_id'), '')::uuid;
    -- The phone knows a count line by the client_uuid it minted, not the server id.
    v_line_cu := nullif(btrim(p_payload->>'target_client_uuid'), '')::uuid;
  exception when invalid_text_representation then
    raise exception 'A valid client_uuid and target_id are required.' using errcode = '22023';
  end;
  if v_target is null and v_line_cu is not null and v_kind = 'count_line' then
    select l.id into v_target from public.inventory_count_lines l
     where l.organisation_id = v_org and l.client_uuid = v_line_cu and l.counter_id = auth.uid()
     order by l.counted_at desc nulls last limit 1;
    if v_target is null then raise exception 'Count line not found. Send it first.' using errcode = 'P0002'; end if;
  end if;
  if v_cu is null or v_target is null then
    raise exception 'A valid client_uuid and target_id are required.' using errcode = '22023';
  end if;
  if v_kind not in ('count_line', 'stock_movement') then
    raise exception 'target_kind must be count_line or stock_movement.' using errcode = '22023';
  end if;
  if length(v_reason) < 3 or length(v_reason) > 1000 then
    raise exception 'Say what is wrong (3 to 1000 characters).' using errcode = '22023';
  end if;
  if nullif(btrim(coalesce(p_payload->>'proposed_qty', '')), '') is not null then
    begin v_prop := (p_payload->>'proposed_qty')::numeric;
    exception when others then raise exception 'The correct quantity must be a number.' using errcode = '22023'; end;
    if v_prop < 0 or v_prop > 1000000 then
      raise exception 'The correct quantity must be zero or more.' using errcode = '22023';
    end if;
  end if;

  perform pg_advisory_xact_lock(hashtextextended(v_org::text || ':entry-correction:' || v_cu::text, 0));
  select * into v_row from public.inventory_entry_corrections where organisation_id = v_org and client_uuid = v_cu;
  if found then
    if v_row.requested_by <> auth.uid() then
      raise exception 'This request key was already used by someone else.' using errcode = '42501';
    end if;
    return jsonb_build_object('id', v_row.id, 'status', v_row.status, 'replayed', true);
  end if;

  if v_kind = 'count_line' then
    select l.counter_id, l.item_id, l.audit_id, l.stock_id, l.counted_qty, a.country, a.site, a.status
      into v_owner, v_item, v_audit, v_stock, v_qty, v_country, v_site, v_audit_status
      from public.inventory_count_lines l
      join public.inventory_audits a on a.id = l.audit_id
     where l.id = v_target and l.organisation_id = v_org;
    if not found then raise exception 'Count line not found.' using errcode = 'P0002'; end if;
    if v_owner is distinct from auth.uid() then
      raise exception 'Only the person who counted this line can ask for a correction.' using errcode = '42501';
    end if;
    if v_audit_status in ('closed', 'cancelled') then
      raise exception 'This count is already closed; ask the approver to open a new count.' using errcode = '22023';
    end if;
  else
    select coalesce(m.actor_id, m.created_by), m.item_id, m.stock_id, m.qty_change, m.country, m.site, m.movement_type
      into v_owner, v_item, v_stock, v_qty, v_country, v_site, v_mtype
      from public.stock_movements m
     where m.id = v_target and m.organisation_id = v_org;
    if not found then raise exception 'Movement not found.' using errcode = 'P0002'; end if;
    if v_owner is distinct from auth.uid() then
      raise exception 'Only the person who recorded this movement can ask for a correction.' using errcode = '42501';
    end if;
    if v_mtype = 'reversal' or exists (select 1 from public.stock_movements where reverses_movement_id = v_target) then
      raise exception 'This movement was already reversed.' using errcode = '22023';
    end if;
  end if;
  if not coalesce(public._inv_scope_ok(v_country, v_site), false) then
    raise exception 'This record is outside your country or site scope.' using errcode = '42501';
  end if;

  begin
    insert into public.inventory_entry_corrections(organisation_id, client_uuid, target_kind, target_id, country, site,
      item_id, audit_id, stock_id, recorded_qty, proposed_qty, reason, requested_by)
    values (v_org, v_cu, v_kind, v_target, v_country, v_site, v_item, v_audit, v_stock, v_qty, v_prop, v_reason, auth.uid())
    returning * into v_row;
  exception when unique_violation then
    raise exception 'A correction request is already open for this entry.' using errcode = '23505';
  end;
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
  return jsonb_build_object('id', v_id, 'status', 'cancelled');
end $fn$;

create or replace function public.inv_entry_correction_decide(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_row public.inventory_entry_corrections%rowtype; v_id uuid;
  v_decision text := lower(btrim(coalesce(p_payload->>'decision', '')));
  v_note text := nullif(btrim(coalesce(p_payload->>'note', '')), '');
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
  select * into v_row from public.inventory_entry_corrections
   where id = v_id and organisation_id = public.app_current_org() for update;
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
  update public.inventory_entry_corrections
     set status = case when v_decision = 'approve' then 'approved' else 'rejected' end,
         decided_by = auth.uid(), decided_at = now(), decision_note = v_note
   where id = v_id;
  return jsonb_build_object('id', v_id, 'status', case when v_decision = 'approve' then 'approved' else 'rejected' end);
end $fn$;

-- Grants: PUBLIC first, then anon by name (Supabase grants EXECUTE to anon at create time).
revoke all on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb) from public;
revoke all on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb) from anon;
grant execute on function public.inv_entry_correction_request(jsonb), public.inv_entry_correction_cancel(jsonb),
  public.inv_entry_correction_decide(jsonb) to authenticated, service_role;

commit;
