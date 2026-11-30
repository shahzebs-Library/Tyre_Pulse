-- =============================================================================
-- 20261130180000_inv_transfer_move_replay_ROLLBACK.sql
-- Restores public._inv_transfer_receive(jsonb) to its body before the migration
-- (20261120103000, renamed by 20261120107000). CREATE OR REPLACE keeps the grants.
-- Also removes the two marked blocks (gate; old-key check and repeated-line refusal)
-- from public._inv_transfer_return_remaining, cutting only those blocks out of the
-- live body (other changes to it stay), and drops _inv_transfer_gate and
-- _inv_transfer_prior. Restores the two public one-line wrappers of 20261120107000.
-- Drops the line-count guard trigger and its function (an editor or tool that asks
-- to confirm DROP statements must be confirmed, or nothing is rolled back).
-- Rows written to inventory_rpc_requests by the new body are harmless and kept.
-- After this rollback a retried receipt can be counted twice again, and a receipt
-- or a return that names the same line twice is accepted and counted twice again,
-- and a replayed return or receipt answers without checking the site scope again.
-- =============================================================================

begin;
set local lock_timeout = '3s';

drop trigger if exists inv_transfer_line_posted_guard on public.stock_transfer_lines;
drop function if exists public._inv_transfer_line_posted_guard();

create or replace function public._inv_transfer_receive(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare p jsonb := p_payload;
begin
  if not public.is_approved_and_unlocked() or not (public.inv_can('transfer') or public.inv_can('receive')) then
    raise exception 'Stock permission "transfer" or "receive" is required.' using errcode = '42501';
  end if;
  return public._inv_transfer_move(p, 'receive');
end $fn$;

revoke all on function public._inv_transfer_receive(jsonb) from public, anon, authenticated;

do $ret$
declare v_def text; v_a int; v_b int; v_found boolean := false;
  v_scope_end text := '-- 20261130180000 scope end'; v_end text := '-- 20261130180000 end';
begin
  v_def := pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure);
  -- scope block: inserted as whole lines BEFORE the reason line (cut with its newline)
  v_a := strpos(v_def, '  -- 20261130180000 scope begin');
  if v_a > 0 then
    v_b := strpos(v_def, v_scope_end);
    if v_b < v_a then raise exception 'Return scope end marker not found. Nothing changed.'; end if;
    v_def := substr(v_def, 1, v_a - 1) || substr(v_def, v_b + length(v_scope_end) + 1);
    v_found := true;
  end if;
  -- old-key and repeated-line block: inserted AFTER the replay line (cut with the newline before it)
  v_a := strpos(v_def, chr(10) || '  -- 20261130180000 begin');
  if v_a > 0 then
    v_b := strpos(v_def, v_end);
    if v_b < v_a then raise exception 'Return block end marker not found. Nothing changed.'; end if;
    v_def := substr(v_def, 1, v_a - 1) || substr(v_def, v_b + length(v_end));
    v_found := true;
  end if;
  if v_found then execute v_def; end if; -- otherwise nothing to remove
end $ret$;

revoke all on function public._inv_transfer_return_remaining(jsonb) from public, anon, authenticated;

create or replace function public.inv_transfer_receive(p_payload jsonb) returns jsonb
language sql security definer set search_path = public, pg_temp as $$ select public._inv_transfer_receive(p_payload) $$;
create or replace function public.inv_transfer_return_remaining(p_payload jsonb) returns jsonb
language sql security definer set search_path = public, pg_temp as $$ select public._inv_transfer_return_remaining(p_payload) $$;

-- every caller is restored above
drop function if exists public._inv_transfer_prior(jsonb, text);
drop function if exists public._inv_transfer_gate(jsonb, text);

commit;
