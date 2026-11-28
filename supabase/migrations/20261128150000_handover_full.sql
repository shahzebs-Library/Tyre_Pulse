-- Vehicle handover, full version (owner 2026-11-28).
-- STATUS: AUTHORED, NOT APPLIED. Apply only on the owner's explicit OK.
--
-- Why:
--  * Phone handovers could never sync: the app upserts on `client_uuid`,
--    a column the table never had, so every phone handover failed.
--  * Handover was only checkout/checkin. Fleets also hand over at shift
--    change (day <-> night driver on the same vehicle), to/from the workshop,
--    between sites and through the yard.
--  * Missing fields: shift, AdBlue, walk-around checklist, equipment counts,
--    documents carried, fit/unfit to drive, receiver accept/refuse, the
--    previous shift's open issues.
--  * Readings never reached the meter logs; an "unfit" vehicle alerted nobody.
--
-- Everything is additive. Old rows keep working (new columns are nullable or
-- defaulted). Rollback at the bottom.

begin;

-- 1. Sync key (the bug that blocked every phone handover) ------------------
alter table public.handover_reports add column if not exists client_uuid uuid;
-- Plain (not partial) unique index: PostgREST `on_conflict=client_uuid`
-- needs one. NULLs stay distinct, so web rows without a uuid are unaffected.
create unique index if not exists ux_handover_reports_client_uuid
  on public.handover_reports (client_uuid);

-- 2. Handover types ---------------------------------------------------------
alter table public.handover_reports drop constraint if exists handover_reports_handover_type_check;
alter table public.handover_reports add constraint handover_reports_handover_type_check
  check (handover_type = any (array[
    'checkout','checkin',            -- kept for existing rows / old clients
    'shift_change',                  -- day <-> night driver, same vehicle
    'reassignment',                  -- permanent change of driver
    'to_workshop','from_workshop',   -- workshop drop-off / return after repair
    'site_transfer',                 -- site A -> site B
    'yard_in','yard_out'             -- pool / yard
  ]));

-- 3. New fields --------------------------------------------------------------
alter table public.handover_reports
  add column if not exists shift text,
  add column if not exists adblue_pct numeric,
  add column if not exists checklist jsonb not null default '[]'::jsonb,
  add column if not exists equipment jsonb not null default '[]'::jsonb,
  add column if not exists documents jsonb not null default '[]'::jsonb,
  add column if not exists defects jsonb not null default '[]'::jsonb,
  add column if not exists fit_to_drive boolean,
  add column if not exists to_site text,
  add column if not exists receiver_decision text not null default 'pending',
  add column if not exists receiver_note text,
  add column if not exists receiver_decided_at timestamptz,
  add column if not exists open_issues_reviewed boolean not null default false,
  add column if not exists previous_handover_id uuid references public.handover_reports(id) on delete set null,
  add column if not exists accept_due_at timestamptz,
  add column if not exists escalated_at timestamptz;

alter table public.handover_reports drop constraint if exists handover_reports_shift_chk;
alter table public.handover_reports add constraint handover_reports_shift_chk
  check (shift is null or shift = any (array['day','night']));
alter table public.handover_reports drop constraint if exists handover_reports_adblue_chk;
alter table public.handover_reports add constraint handover_reports_adblue_chk
  check (adblue_pct is null or (adblue_pct >= 0 and adblue_pct <= 100));
alter table public.handover_reports drop constraint if exists handover_reports_receiver_decision_chk;
alter table public.handover_reports add constraint handover_reports_receiver_decision_chk
  check (receiver_decision = any (array['pending','accepted','accepted_with_notes','refused']));
alter table public.handover_reports drop constraint if exists handover_reports_refusal_reason_chk;
alter table public.handover_reports add constraint handover_reports_refusal_reason_chk
  check (receiver_decision <> 'refused' or nullif(btrim(receiver_note), '') is not null);
alter table public.handover_reports drop constraint if exists handover_reports_json_shape_chk;
alter table public.handover_reports add constraint handover_reports_json_shape_chk
  check (jsonb_typeof(checklist) = 'array' and jsonb_typeof(equipment) = 'array'
     and jsonb_typeof(documents) = 'array' and jsonb_typeof(defects) = 'array');

create index if not exists idx_handover_reports_asset_at
  on public.handover_reports (organisation_id, asset_no, handover_at desc);
create index if not exists idx_handover_reports_pending_accept
  on public.handover_reports (accept_due_at)
  where receiver_decision = 'pending' and accept_due_at is not null;

-- 4. Stamp previous handover + acceptance deadline on insert ----------------
create or replace function public.handover_before_insert()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_minutes int;
begin
  if new.previous_handover_id is null then
    select h.id into new.previous_handover_id
      from public.handover_reports h
     where h.organisation_id = new.organisation_id
       and upper(btrim(h.asset_no)) = upper(btrim(new.asset_no))
       and h.handover_at < coalesce(new.handover_at, now())
     order by h.handover_at desc limit 1;
  end if;
  if new.accept_due_at is null and new.handover_type in ('shift_change','reassignment','from_workshop','yard_out') then
    select coalesce(nullif(value,'')::int, 30) into v_minutes
      from public.system_config where key = 'handover_accept_minutes';
    new.accept_due_at := coalesce(new.handover_at, now()) + make_interval(mins => coalesce(v_minutes, 30));
  end if;
  return new;
exception when others then
  return new;  -- never block a handover over a convenience stamp
end $$;

drop trigger if exists trg_handover_before_insert on public.handover_reports;
create trigger trg_handover_before_insert before insert on public.handover_reports
  for each row execute function public.handover_before_insert();

-- 5. After insert: meters into the meter logs, alert on unfit ---------------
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
             'handover_report', new.id::text, 'handover-unfit-' || new.id || '-' || p.id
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

  if new.to_driver_id is not null and new.receiver_decision = 'pending' then
    begin
      insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
      select p.id, 'action', 'Vehicle ' || new.asset_no || ' is waiting for you to accept',
             'Check the vehicle and accept or refuse the handover.', 'handover_report', new.id::text,
             'handover-accept-' || new.id
        from public.profiles p where p.id = new.to_driver_id
      on conflict do nothing;
    exception when others then null;
    end;
  end if;
  return new;
end $$;

drop trigger if exists trg_handover_after_insert on public.handover_reports;
create trigger trg_handover_after_insert after insert on public.handover_reports
  for each row execute function public.handover_after_insert();

-- 6. Receiver accepts / refuses (only the named receiver, or elevated) -----
create or replace function public.decide_handover_receipt(
  p_id uuid, p_decision text, p_note text default null, p_reviewed_open_issues boolean default false)
returns jsonb language plpgsql security definer set search_path = public as $$
declare r public.handover_reports;
begin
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
  if not (r.to_driver_id = auth.uid() or r.to_signed_by = auth.uid() or public.app_is_elevated()) then
    return jsonb_build_object('ok', false, 'reason', 'forbidden');
  end if;
  if r.receiver_decision <> 'pending' then
    return jsonb_build_object('ok', false, 'reason', 'already_decided', 'decision', r.receiver_decision);
  end if;
  if r.previous_handover_id is not null and not p_reviewed_open_issues then
    return jsonb_build_object('ok', false, 'reason', 'review_open_issues');
  end if;
  update public.handover_reports
     set receiver_decision = p_decision, receiver_note = nullif(btrim(p_note), ''),
         receiver_decided_at = now(), open_issues_reviewed = p_reviewed_open_issues, updated_at = now()
   where id = p_id;
  if p_decision = 'refused' then
    insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
    select p.id, 'alert', 'Handover of ' || r.asset_no || ' was refused', p_note, 'handover_report', p_id::text,
           'handover-refused-' || p_id || '-' || p.id
      from public.profiles p
     where p.organisation_id = r.organisation_id and coalesce(p.approved,false) and not coalesce(p.locked,false)
       and lower(p.role) in ('admin','manager','director','fleet supervisor')
    on conflict do nothing;
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- 7. Open issues from the previous handovers of a vehicle -------------------
-- Defects and new damage from the last handover, so the next driver sees
-- them before signing. Uses the caller's RLS (invoker).
create or replace function public.get_vehicle_open_handover_issues(p_asset_no text)
returns jsonb language sql stable security invoker set search_path = public as $$
  select coalesce(jsonb_build_object(
      'handover_id', h.id, 'document_no', h.document_no, 'handover_at', h.handover_at,
      'from_driver', h.from_driver, 'to_driver', h.to_driver, 'shift', h.shift,
      'fit_to_drive', h.fit_to_drive, 'defects', h.defects, 'damages', h.damages,
      'odometer_km', h.odometer_km, 'hour_meter', h.hour_meter, 'fuel_level_pct', h.fuel_level_pct,
      'equipment', h.equipment, 'notes', h.notes), '{}'::jsonb)
    from public.handover_reports h
   where upper(btrim(h.asset_no)) = upper(btrim(p_asset_no))
   order by h.handover_at desc limit 1
$$;

-- 8. Escalate handovers nobody accepted in time (every 5 minutes) ----------
create or replace function public.escalate_overdue_handovers()
returns int language plpgsql security definer set search_path = public as $$
declare n int := 0; r record;
begin
  for r in select * from public.handover_reports
            where receiver_decision = 'pending' and accept_due_at < now() and escalated_at is null
            limit 200 loop
    insert into public.notifications (user_id, type, title, body, entity_type, entity_id, dedupe_key)
    select p.id, 'alert', 'Handover of ' || r.asset_no || ' not accepted in time',
           'The receiving driver has not accepted or refused yet.', 'handover_report', r.id::text,
           'handover-overdue-' || r.id || '-' || p.id
      from public.profiles p
     where p.organisation_id = r.organisation_id and coalesce(p.approved,false) and not coalesce(p.locked,false)
       and lower(p.role) in ('admin','manager','director','fleet supervisor')
    on conflict do nothing;
    update public.handover_reports set escalated_at = now() where id = r.id;
    n := n + 1;
  end loop;
  return n;
end $$;

-- 9. Freeze guard: a signed handover stays frozen, except for what happens
--    AFTER signing by design: the receiver's accept/refuse, the overdue
--    escalation stamp, and photos that finish uploading late (append only).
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

revoke all on function public.handover_before_insert() from public, anon, authenticated;
revoke all on function public.handover_after_insert() from public, anon, authenticated;
revoke all on function public.escalate_overdue_handovers() from public, anon, authenticated;
grant execute on function public.decide_handover_receipt(uuid,text,text,boolean) to authenticated, service_role;
revoke all on function public.decide_handover_receipt(uuid,text,text,boolean) from public, anon;
grant execute on function public.get_vehicle_open_handover_issues(text) to authenticated, service_role;
revoke all on function public.get_vehicle_open_handover_issues(text) from public, anon;

insert into public.system_config (key, value) values ('handover_accept_minutes', '30')
on conflict (key) do nothing;

select cron.schedule('handover-accept-escalation', '*/5 * * * *', 'select public.escalate_overdue_handovers()');

commit;

-- VERIFY (rolled back):
--   insert a shift_change row with client_uuid, odometer_km, fit_to_drive=false
--   -> 1 odometer_logs row source 'handover', notifications to elevated users,
--      previous_handover_id + accept_due_at stamped; second upsert with the same
--      client_uuid inserts nothing.
-- ROLLBACK:
--   select cron.unschedule('handover-accept-escalation');
--   drop trigger trg_handover_after_insert, trg_handover_before_insert on handover_reports;
--   drop function decide_handover_receipt, get_vehicle_open_handover_issues,
--     escalate_overdue_handovers, handover_after_insert, handover_before_insert;
--   new columns can stay (nullable/defaulted) or be dropped.
