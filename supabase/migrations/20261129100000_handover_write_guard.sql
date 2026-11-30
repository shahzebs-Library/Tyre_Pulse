-- Handover write guard (2026-11-29), found by the final independent check.
-- 1. HIGH: the accept/refuse columns could be written directly (table UPDATE
--    or INSERT) by any user in the organisation, skipping every rule in
--    decide_handover_receipt. Now they can only change through that function
--    (it sets handover.via = 'receipt'); a new row always starts 'pending'.
-- 2. MEDIUM: any user could edit someone else's UNSIGNED draft. Now only its
--    creator or a supervisor (app_is_elevated) may edit an unsigned handover;
--    signing and the receipt step keep their own checks. Server jobs (no
--    signed-in user, e.g. the overdue escalation) are unaffected.
-- Applied after a rolled-back proof. ROLLBACK at the bottom.

begin;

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
  perform set_config('handover.via', 'receipt', true);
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

create or replace function public.guard_handover_receipt_writes()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_via text := coalesce(current_setting('handover.via', true), '');
begin
  if tg_op = 'INSERT' then
    new.receiver_decision := 'pending';
    new.receiver_note := null;
    new.receiver_decided_at := null;
    new.escalated_at := null;
    return new;
  end if;
  if v_via <> 'receipt' and (
       new.receiver_decision is distinct from old.receiver_decision
    or new.receiver_note is distinct from old.receiver_note
    or new.receiver_decided_at is distinct from old.receiver_decided_at) then
    raise exception 'Accept or refuse a handover through the receiving step only.' using errcode = '42501';
  end if;
  if old.from_signed_at is null and old.to_signed_at is null
     and v_via not in ('sign', 'receipt')
     and auth.uid() is not null
     and not coalesce(old.created_by = auth.uid() or public.app_is_elevated(), false) then
    raise exception 'Only the person who started this handover or a supervisor can change it.' using errcode = '42501';
  end if;
  return new;
end $$;
revoke all on function public.guard_handover_receipt_writes() from public, anon, authenticated;

drop trigger if exists trg_a3_guard_handover_receipt on public.handover_reports;
create trigger trg_a3_guard_handover_receipt before insert or update on public.handover_reports
  for each row execute function public.guard_handover_receipt_writes();

commit;

-- ROLLBACK:
--   drop trigger trg_a3_guard_handover_receipt on handover_reports;
--   drop function guard_handover_receipt_writes();
--   re-run decide_handover_receipt from 20261129090000_handover_receipt_fix.sql.
