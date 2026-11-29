-- Handover fixes found by the independent check (2026-11-29).
-- Applies on top of 20261128150000_handover_full.sql (already live).
--
-- 1. SECURITY: decide_handover_receipt let ANY company user decide a pending
--    handover. `to_driver_id = auth.uid() or ...` is NULL when the receiver is
--    unset, and `if not NULL` does not refuse. Also to_driver_id is a
--    drivers.id, not a user id, so the receiver check never matched a real
--    driver. Now: the receiver is the account linked to that driver
--    (driver_account_links), the account that signed as receiver, or a
--    supervisor (app_is_elevated); always coalesced to false. A decision is
--    only possible once the handing driver has signed.
-- 2. The "waiting for you to accept" notice went to profiles.id = drivers.id
--    (never anyone). It now goes to the linked account.
-- 3. A defect photo that finishes uploading after signing was refused by the
--    freeze guard, because the app also fills the photo ref inside checklist /
--    defects / damages. Those three may now change after signing ONLY by
--    filling a photo that was empty; nothing else in them may change, and an
--    existing photo may never be replaced.

begin;

create or replace function public.handover_is_receiver(r public.handover_reports)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce(
       (r.to_signed_by is not null and r.to_signed_by = auth.uid())
    or (r.to_driver_id is not null and exists (
          select 1 from public.driver_account_links l
           where l.driver_id = r.to_driver_id and l.user_id = auth.uid()
             and l.organisation_id = r.organisation_id))
    or public.app_is_elevated(),
    false)
$$;
revoke all on function public.handover_is_receiver(public.handover_reports) from public, anon;
grant execute on function public.handover_is_receiver(public.handover_reports) to authenticated, service_role;

create or replace function public.decide_handover_receipt(
  p_id uuid, p_decision text, p_note text default null, p_reviewed_open_issues boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r public.handover_reports;
begin
  if auth.uid() is null then
    return jsonb_build_object('ok', false, 'reason', 'forbidden');
  end if;
  if p_decision not in ('accepted','accepted_with_notes','refused') then
    return jsonb_build_object('ok', false, 'reason', 'invalid_decision');
  end if;
  if p_decision = 'refused' and nullif(btrim(p_note), '') is null then
    return jsonb_build_object('ok', false, 'reason', 'reason_required');
  end if;
  select * into r from public.handover_reports where id = p_id for update;
  if not found or r.organisation_id is distinct from public.app_current_org() then
    return jsonb_build_object('ok', false, 'reason', 'not_found');
  end if;
  if not public.handover_is_receiver(r) then
    return jsonb_build_object('ok', false, 'reason', 'forbidden');
  end if;
  if r.from_signed_at is null then
    return jsonb_build_object('ok', false, 'reason', 'not_signed_yet');
  end if;
  if r.receiver_decision <> 'pending' then
    return jsonb_build_object('ok', false, 'reason', 'already_decided', 'decision', r.receiver_decision);
  end if;
  if r.previous_handover_id is not null and not coalesce(p_reviewed_open_issues, false) then
    return jsonb_build_object('ok', false, 'reason', 'review_open_issues');
  end if;
  update public.handover_reports
     set receiver_decision = p_decision, receiver_note = nullif(btrim(p_note), ''),
         receiver_decided_at = now(), open_issues_reviewed = coalesce(p_reviewed_open_issues, false), updated_at = now()
   where id = p_id;
  if p_decision = 'refused' then
    insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
    select p.id, 'alert', 'Handover of ' || r.asset_no || ' was refused', p_note, 'handover_report', p_id,
           'handover-refused-' || p_id || '-' || p.id
      from public.profiles p
     where p.organisation_id = r.organisation_id and coalesce(p.approved,false) and not coalesce(p.locked,false)
       and lower(p.role) in ('admin','manager','director','fleet supervisor')
    on conflict do nothing;
  end if;
  return jsonb_build_object('ok', true);
end $$;
revoke all on function public.decide_handover_receipt(uuid,text,text,boolean) from public, anon;
grant execute on function public.decide_handover_receipt(uuid,text,text,boolean) to authenticated, service_role;

-- 2. Notice to the linked receiving account.
create or replace function public.handover_notify_receiver()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.to_driver_id is not null and new.receiver_decision = 'pending' then
    insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
    select l.user_id, 'action', 'Vehicle ' || new.asset_no || ' is waiting for you to accept',
           'Check the vehicle and accept or refuse the handover.', 'handover_report', new.id,
           'handover-accept-' || new.id || '-' || l.user_id
      from public.driver_account_links l
     where l.driver_id = new.to_driver_id and l.organisation_id = new.organisation_id
    on conflict do nothing;
  end if;
  return new;
exception when others then
  return new;
end $$;
revoke all on function public.handover_notify_receiver() from public, anon, authenticated;
drop trigger if exists trg_handover_notify_receiver on public.handover_reports;
create trigger trg_handover_notify_receiver after insert on public.handover_reports
  for each row execute function public.handover_notify_receiver();

-- The old receiver notice inside handover_after_insert compared a user id with
-- a driver id and never matched; drop that block by redefining the function
-- without it (meters + unfit alert unchanged).
create or replace function public.handover_after_insert()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  begin
    if new.odometer_km is not null then
      insert into public.odometer_logs (organisation_id, country, asset_no, odometer_km, reading_date, source, site, notes, created_by)
      values (new.organisation_id, new.country, new.asset_no, new.odometer_km, coalesce(new.handover_at, now())::date,
              'handover', new.site, 'From handover ' || coalesce(new.document_no, new.id::text), new.created_by);
    end if;
    if new.hour_meter is not null then
      insert into public.engine_hours_logs (organisation_id, country, asset_no, engine_hours, reading_date, source, site, notes, created_by)
      values (new.organisation_id, new.country, new.asset_no, new.hour_meter, coalesce(new.handover_at, now())::date,
              'handover', new.site, 'From handover ' || coalesce(new.document_no, new.id::text), new.created_by);
    end if;
  exception when others then
    insert into public.system_logs (organisation_id, module_id, severity, source, message, detail)
    values (new.organisation_id, 'handover', 'warning', 'handover_after_insert',
            'Handover meter reading could not be logged', jsonb_build_object('handover_id', new.id, 'error', sqlerrm));
  end;

  if new.fit_to_drive is false then
    begin
      insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
      select p.id, 'alert',
             'Vehicle ' || new.asset_no || ' handed over as unfit to drive',
             coalesce((select string_agg(d->>'item', ', ') from jsonb_array_elements(new.defects) d), 'See the handover for the defects.'),
             'handover_report', new.id, 'handover-unfit-' || new.id || '-' || p.id
        from public.profiles p
       where p.organisation_id = new.organisation_id
         and coalesce(p.approved, false) and not coalesce(p.locked, false)
         and lower(p.role) in ('admin','manager','director','workshop supervisor','maintenance supervisor','fleet supervisor')
      on conflict do nothing;
    exception when others then
      insert into public.system_logs (organisation_id, module_id, severity, source, message, detail)
      values (new.organisation_id, 'handover', 'warning', 'handover_after_insert',
              'Unfit-vehicle alert could not be sent', jsonb_build_object('handover_id', new.id, 'error', sqlerrm));
    end;
  end if;
  return new;
end $$;
revoke all on function public.handover_after_insert() from public, anon, authenticated;

-- 3. Photo refs inside checklist / defects / damages: fill-only after signing.
create or replace function public.handover_strip_photo_refs(p jsonb)
returns jsonb language sql immutable set search_path = '' as $$
  select coalesce(jsonb_agg(case when jsonb_typeof(e) = 'object' then e - 'photo' - 'photos' - 'photo_ref' else e end order by o), '[]'::jsonb)
    from jsonb_array_elements(case when jsonb_typeof(p) = 'array' then p else '[]'::jsonb end) with ordinality as t(e, o)
$$;

-- true when every photo ref that was set in OLD is unchanged in NEW.
create or replace function public.handover_photo_refs_kept(p_old jsonb, p_new jsonb)
returns boolean language sql immutable set search_path = '' as $$
  select coalesce(bool_and(
           (o.e -> 'photo' is null or o.e -> 'photo' = 'null'::jsonb or o.e ->> 'photo' = '' or (n.e -> 'photo') = (o.e -> 'photo'))
       and (o.e -> 'photo_ref' is null or o.e -> 'photo_ref' = 'null'::jsonb or o.e ->> 'photo_ref' = '' or (n.e -> 'photo_ref') = (o.e -> 'photo_ref'))
       and (o.e -> 'photos' is null or coalesce(n.e -> 'photos', '[]'::jsonb) @> (o.e -> 'photos'))), true)
    from jsonb_array_elements(case when jsonb_typeof(p_old) = 'array' then p_old else '[]'::jsonb end) with ordinality as o(e, i)
    join jsonb_array_elements(case when jsonb_typeof(p_new) = 'array' then p_new else '[]'::jsonb end) with ordinality as n(e, j) on i = j
   where jsonb_typeof(o.e) = 'object'
$$;

create or replace function public.guard_handover_record_integrity()
returns trigger language plpgsql security definer set search_path to 'public' as $function$
declare
  v_via      text := coalesce(current_setting('handover.via', true), '');
  v_sendback boolean := coalesce(current_setting('handover.sendback', true), '') = 'on';
  v_sign_cols text[] := array['from_signature','from_signed_name','from_signed_at','from_signed_by',
    'to_signature','to_signed_name','to_signed_at','to_signed_by','latitude','longitude',
    'location_accuracy_m','location_status','location_captured_at','frozen_at',
    'from_on_behalf','to_on_behalf'];
  v_open_cols text[] := array['approval_status','supervisor_name','supervisor_signature','supervisor_at',
    'supervisor_by','incharge_name','incharge_signature','incharge_at','incharge_by','review_note','updated_at',
    'receiver_decision','receiver_note','receiver_decided_at','open_issues_reviewed','escalated_at'];
  v_old jsonb := to_jsonb(old);
  v_new jsonb := to_jsonb(new);
  k text;
begin
  if v_sendback then
    foreach k in array v_sign_cols loop
      if (v_new -> k) is not null and v_new -> k <> 'null'::jsonb then
        raise exception 'Sending a handover back can only clear its signatures.' using errcode = '42501';
      end if;
    end loop;
  elsif v_via <> 'sign' then
    foreach k in array v_sign_cols loop
      if (v_old -> k) is distinct from (v_new -> k) then
        raise exception 'Signatures and location are recorded through the signing step only.' using errcode = '42501';
      end if;
    end loop;
  end if;

  if old.from_signed_at is not null or old.to_signed_at is not null then
    if v_via = 'sign' or v_sendback then
      v_open_cols := v_open_cols || v_sign_cols;
    end if;
    -- Late photos may be ADDED, never removed or replaced.
    if coalesce(v_new -> 'photos', '[]'::jsonb) @> coalesce(v_old -> 'photos', '[]'::jsonb) then
      v_open_cols := v_open_cols || array['photos'];
    end if;
    -- checklist / defects / damages: only empty photo refs may be filled in.
    foreach k in array array['checklist','defects','damages'] loop
      if public.handover_strip_photo_refs(v_old -> k) = public.handover_strip_photo_refs(v_new -> k)
         and public.handover_photo_refs_kept(v_old -> k, v_new -> k) then
        v_open_cols := v_open_cols || array[k];
      end if;
    end loop;
    foreach k in array v_open_cols loop
      v_old := v_old - k;
      v_new := v_new - k;
    end loop;
    if v_old is distinct from v_new then
      raise exception 'This handover has been signed and can no longer be changed.' using errcode = '42501';
    end if;
  end if;
  return new;
end
$function$;

commit;

-- ROLLBACK: re-run sections 6 and 9 of 20261128150000_handover_full.sql and
--   drop trigger trg_handover_notify_receiver on handover_reports;
--   drop function handover_notify_receiver(), handover_is_receiver(handover_reports),
--     handover_strip_photo_refs(jsonb), handover_photo_refs_kept(jsonb,jsonb);
