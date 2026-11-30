-- =============================================================================
-- 20261130180000_inv_transfer_move_replay.sql
-- STATUS: AUTHORED, NOT APPLIED TO ANY DATABASE. Apply only on the owner's yes.
--         Rollback: supabase/rollbacks/20261130180000_inv_transfer_move_replay_ROLLBACK.sql
--
-- DEFECT (read in the repository, 2026-11-30; the live database was not read)
--   inv_transfer_receive -> _inv_transfer_receive -> _inv_transfer_move.
--   A retry of a receipt with the same idempotency_key (lost answer, double tap):
--   the two ledger legs replay and move no stock, but _inv_transfer_move still adds
--   the quantity to stock_transfer_lines.qty_received again. After a PARTIAL receipt
--   the line is counted twice, the transfer can read "completed" and the rest stays
--   in transit. A retry of a COMPLETED receipt is refused ("nothing left in
--   transit"), so the user is told the receipt failed when it succeeded.
--
-- FIX
--   Request-level replay on receive, in the permission wrapper _inv_transfer_receive,
--   the same way inv_transfer_return_remaining already works (20261122110000):
--   _inv_req_begin runs after the permission check and BEFORE the status and
--   remaining-quantity checks; _inv_req_end stores the answer after the move.
--     same key + same payload  -> the stored answer with replayed = true, no writes
--     same key + other payload -> refused 23505
--     refused receipt          -> nothing stored, the key can be used again
--
-- SCOPE FIRST AND SCOPE LAST (receive and return: _inv_transfer_gate)
--   First: no answer that depends on the request key or the request content is given
--   before the caller's permission and site scope are checked: receive = the
--   destination site (to_site) and country, return = the source site and country. So
--   an outsider gets the same 42501 for a stored answer, a pre-apply receipt, a key
--   reused with other content, a repeated line and an unused key. A transfer that is
--   not the company's is refused P0002 the same way (fails closed). Receive: first
--   statement of _inv_transfer_receive. Return: a block inserted into the live
--   function right after its permission check (before the reason line).
--   Last: a call can wait on many locks (request key, transfer, lines, balances,
--   ledger keys). The public functions inv_transfer_receive and
--   inv_transfer_return_remaining therefore check again when the call ends, whatever
--   it ends in (stored answer, new move or error): access removed meanwhile means
--   42501 instead of that answer, and a move made in that call is rolled back. Left:
--   access removed in the instant between that check and the commit, as in every
--   function. New calls keep the live functions' own checks; an out-of-scope caller
--   now gets 42501 instead of a format or status answer.
--   The shared mover _inv_transfer_move is NOT changed and not wrapped: return
--   already records its own request, so wrapping the mover would record it twice.
--   (The return function gets the gate, the old-key check and the repeated-line
--   refusal below.)
--   Fixes web and phone; both already send one key per receipt and reuse it on retry.
--
-- SECOND DEFECT, SAME DOUBLE COUNT (receive and return)
--   One request that names the same line_id twice with the same quantity moves the
--   stock once (the ledger key repeats) but counts the line twice. No current client
--   builds such a request, so it is refused whole (22023, nothing posted, nothing
--   stored, the key stays usable) instead of being merged, which would hide a client
--   bug. Ids are compared as uuid, so another spelling of the same id is also caught.
--   Receive: in _inv_transfer_receive. Return: a block inserted into the LIVE
--   _inv_transfer_return_remaining (pg_get_functiondef, anchored, nothing retyped,
--   so the 20261124091000 changes stay), after its replay answer and before any
--   reservation release or posting. Both come after the gate and the old-key check, so
--   a used old key is always answered 23505 or replayed, never with this refusal.
--
-- TRANSITION: receipts and returns posted BEFORE this file is applied (a key with no
--             stored request)
--   Old receipts, and returns made before 20261122110000, stored no request, but the
--   ledger holds their key: every moved line is posted as 'trf:' || key || ':' ||
--   line_id || ':out' and ':in' (reason 'receive <ref>' or 'return <ref>'), all in one
--   transaction. Clients cannot forge it ('trf:' keys are refused from the generic
--   posting RPCs by 20261124091000). Receive and return call _inv_transfer_prior,
--   which locks the transfer and reads EVERY stock posting the company has under that
--   key: transfer postings (any transfer, any line; legs ':out', ':in', ':transit',
--   ':rel') and any other posting whose ledger key is the key itself or carries it as
--   a whole ':'-separated part ('<key>', 'grn:<key>:1', 'iss:<key>', 'put:<key>:in'):
--     nothing                                          -> a new request, posted
--     what is there is exactly this request: posted at one moment, on this transfer, this
--       direction, the ':out' and ':in' leg of each requested line and nothing else,
--       the same quantities and resulting condition    -> replayed = true with the
--       current status; nothing posted, counted or stored. The ledger stays the only
--       record of an old key, so no later request can displace its genuine retry.
--     anything else (an extra posting under the key on this or another transfer, a
--       dispatch, the other direction, more, fewer, changed, repeated or other lines,
--       unreadable ids or quantities, "all remaining") -> refused 23505, nothing
--       posted or stored; a used key sent without a
--       return reason is refused 23505 too (an unused one keeps the reason 22023)
--   So if one old key was used for two different moves, neither retry is answered:
--   both are refused and nothing moves again. (Two moves made inside one database
--   transaction cannot be told apart; no app can do that, one call per request.) A request with its own new key is never
--   affected. "remarks" and the return "reason" are not recorded per posting, so they
--   are not compared. The row lock makes a retry wait for an old move that already
--   holds the transfer.
--
-- OLD CALL STILL RUNNING WHEN THIS FILE IS APPLIED
--   A call that started on the old wrapper does not look at the ledger. If its
--   retry reaches the transfer first, the old call replays the two ledger legs and
--   would still add the quantity to the line. A lock in the new wrapper cannot stop
--   that, so the rule is also enforced on the table: a BEFORE UPDATE trigger lets
--   qty_received / qty_returned grow only by what THIS transaction posted for that
--   line (its 'trf:...:<line>:in' ledger rows, created_at = now()). A replayed
--   posting adds no row, so the late call is refused whole (23505, nothing changed).
--   A trigger applies to every function version from the commit on: creating it
--   waits for transactions that already updated a line, and later updates fire it.
--   Lines already over-counted are not checked and can still be received normally.
--   Each increase uses up what was posted (a transaction-local running total per
--   line and direction), so one posting can never be counted twice, also not by an
--   old call that names one line twice.
--   Left over: lines counted twice by retries made before the apply stay as they are
--   (run the over-count check); a retry of a request that already mixed new and
--   repeated lines under one old key is refused, not replayed. No client change is
--   needed.
--
-- PRE-FLIGHT (.claude/skills/database-migration-safety)
--   Writers        the only writer of qty_received / qty_returned on
--                  stock_transfer_lines in the repository is _inv_transfer_move. Any
--                  other writer that raises them without posting stock is now
--                  refused; lowering them (an approved repair) is not affected.
--   Preconditions  aborts, changing nothing, unless the helpers exist, the mover has
--                  the 20261122110000 empty-lines refusal, the receive wrapper body is
--                  the expected old one (or already this one) and the return function
--                  holds its reason line and its replay line exactly once each (or
--                  already the blocks), and the two public transfer functions are the
--                  one-line wrappers of 20261120107000 (or already these). Re-running is
--                  safe. Two new internal functions, _inv_transfer_gate and
--                  _inv_transfer_prior (no client EXECUTE).
--   Data loss      none. No DROP, DELETE, TRUNCATE, type or column change; no backfill.
--   Rename/removal none. Signature and return keys of the public RPC are unchanged; a
--                  replay adds "replayed": true, as other stock RPCs do. New
--                  refusals: 22023 on receive and return for a repeated line_id;
--                  23505 for a receipt or return key already used for anything else.
--   CHECK/FK/index none. Uses the existing table inventory_rpc_requests. The old-key
--                  lookup reads the company's ledger rows once per request that has no
--                  stored answer (organisation index, then the key prefix).
--   Locks          seven CREATE OR REPLACE FUNCTION and one CREATE OR REPLACE TRIGGER
--                  (SHARE ROW EXCLUSIVE on stock_transfer_lines: reads go on, writes
--                  wait for the commit). lock_timeout 3s; if it times out nothing is
--                  applied and the file can be run again.
--   Triggers       one added: inv_transfer_line_posted_guard, BEFORE UPDATE, only
--                  when a received or returned count grows. None fired by this file.
--   RLS            unchanged.
--   DEFINER        stays SECURITY DEFINER, search_path = public, pg_temp. CREATE OR
--                  REPLACE keeps the grants; the revoke is re-asserted. A replay
--                  answers only a caller who holds the permission AND the site scope
--                  (see SCOPE FIRST AND SCOPE LAST), with the identical key and payload (a
--                  recognised pre-apply move: matched on key and posted content).
--   PostgREST      no 40001.
--   Duration       instant. Rollback: see the rollback file.
--
-- VERIFY (expect: t, f, t, t, f, t, t, f, t, t, f, f, t, t)
--   select position('_inv_req_begin' in pg_get_functiondef('public._inv_transfer_receive(jsonb)'::regprocedure)) > 0,
--          has_function_privilege('authenticated','public._inv_transfer_receive(jsonb)','EXECUTE'),
--          has_function_privilege('authenticated','public.inv_transfer_receive(jsonb)','EXECUTE'),
--          position('20261130180000 begin' in pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure)) > 0,
--          has_function_privilege('authenticated','public._inv_transfer_return_remaining(jsonb)','EXECUTE'),
--          has_function_privilege('authenticated','public.inv_transfer_return_remaining(jsonb)','EXECUTE'),
--          exists (select 1 from pg_trigger where tgrelid = 'public.stock_transfer_lines'::regclass
--                   and tgname = 'inv_transfer_line_posted_guard' and tgenabled = 'O'),
--          has_function_privilege('authenticated','public._inv_transfer_line_posted_guard()','EXECUTE'),
--          position('_inv_transfer_gate' in pg_get_functiondef('public._inv_transfer_receive(jsonb)'::regprocedure)) > 0,
--          position('20261130180000 scope begin' in pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure)) > 0,
--          has_function_privilege('authenticated','public._inv_transfer_prior(jsonb,text)','EXECUTE'),
--          has_function_privilege('authenticated','public._inv_transfer_gate(jsonb,text)','EXECUTE'),
--          position('_inv_transfer_gate' in pg_get_functiondef('public.inv_transfer_receive(jsonb)'::regprocedure)) > 0,
--          position('_inv_transfer_gate' in pg_get_functiondef('public.inv_transfer_return_remaining(jsonb)'::regprocedure)) > 0;
--
-- OVER-COUNT CHECK (READ ONLY; run as a privileged reader, before or after apply)
--   Lists transfer lines whose received or returned count differs from what the
--   stock ledger really posted for that line. received_over > 0 = counted twice;
--   that quantity is normally still on the in-transit balance. It changes nothing:
--   any repair is a separate, owner-approved step. No row = nothing over-counted.
-- >>> over-count check
--   with posted as (
--     select l.id as line_id,
--            coalesce(sum(m.qty_change) filter (where m.reason like 'receive %'), 0) as received_posted,
--            coalesce(sum(m.qty_change) filter (where m.reason like 'return %'), 0) as returned_posted
--       from public.stock_transfer_lines l
--       left join public.stock_movements m
--         on m.organisation_id = l.organisation_id
--        and m.source_doc_type = 'stock_transfer' and m.source_doc_id = l.transfer_id::text
--        and m.movement_type = 'transfer_in'
--        and m.idempotency_key like 'trf:%:' || l.id::text || ':in'
--      group by l.id)
--   select t.organisation_id, t.country, t.ref, t.status, l.line_no, l.id as line_id, l.transit_stock_id,
--          l.qty_dispatched,
--          l.qty_received, p.received_posted, l.qty_received - p.received_posted as received_over,
--          l.qty_returned, p.returned_posted, l.qty_returned - p.returned_posted as returned_over
--     from public.stock_transfer_lines l
--     join public.stock_transfers t on t.id = l.transfer_id
--     join posted p on p.line_id = l.id
--    where l.qty_received <> p.received_posted or l.qty_returned <> p.returned_posted
--    order by t.ref, l.line_no;
-- <<< over-count check
--
-- Behaviour: supabase/tests/inventory_transfer_return_remaining.test.mjs (PGlite).
-- =============================================================================

begin;
set local lock_timeout = '3s';

do $pre$
declare v_src text;
  -- body of 20261120103000 (renamed to _inv_transfer_receive by 20261120107000), white space removed
  v_old text := regexp_replace($old$
declare p jsonb := p_payload;
begin
  if not public.is_approved_and_unlocked() or not (public.inv_can('transfer') or public.inv_can('receive')) then
    raise exception 'Stock permission "transfer" or "receive" is required.' using errcode = '42501';
  end if;
  return public._inv_transfer_move(p, 'receive');
end $old$, '\s+', '', 'g');
begin
  if to_regprocedure('public._inv_transfer_receive(jsonb)') is null
     or to_regprocedure('public._inv_transfer_move(jsonb,text)') is null
     or to_regprocedure('public._inv_req_begin(text,jsonb,boolean)') is null
     or to_regprocedure('public._inv_req_end(text,jsonb,jsonb)') is null then
    raise exception 'Precondition: a transfer or request-replay function is missing. Nothing applied.';
  end if;
  if position('jsonb_array_length' in pg_get_functiondef('public._inv_transfer_move(jsonb,text)'::regprocedure)) = 0 then
    raise exception 'Precondition: 20261122110000 is not applied. Nothing applied.';
  end if;
  select regexp_replace(prosrc, '\s+', '', 'g') into v_src
    from pg_proc where oid = 'public._inv_transfer_receive(jsonb)'::regprocedure;
  if v_src <> v_old and position('_inv_req_begin(''inv_transfer_receive''' in v_src) = 0 then
    raise exception 'Precondition: _inv_transfer_receive is not the expected body. Nothing applied.';
  end if;
  if exists (select 1 from (values ('public.inv_transfer_receive(jsonb)', 'selectpublic._inv_transfer_receive(p_payload)'),
                                   ('public.inv_transfer_return_remaining(jsonb)', 'selectpublic._inv_transfer_return_remaining(p_payload)'))
               w(fn, body)
              left join pg_proc p on p.oid = to_regprocedure(w.fn)
             where p.oid is null or (regexp_replace(p.prosrc, '\s+', '', 'g') <> w.body
                    and position('_inv_transfer_gate' in p.prosrc) = 0)) then
    raise exception 'Precondition: a public transfer function is not the expected wrapper. Nothing applied.';
  end if;
end $pre$;

-- A line count may only grow by stock this same transaction posted for that line.
create or replace function public._inv_transfer_line_posted_guard()
returns trigger language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_received numeric; v_returned numeric; v_in_used numeric; v_back_used numeric;
  v_in text := 'inv.trf_in_' || replace(new.id::text, '-', ''); v_back text := 'inv.trf_back_' || replace(new.id::text, '-', '');
begin
  select coalesce(sum(m.qty_change) filter (where m.reason like 'receive %'), 0),
         coalesce(sum(m.qty_change) filter (where m.reason like 'return %'), 0)
    into v_received, v_returned
    from public.stock_movements m
   where m.organisation_id = new.organisation_id and m.item_id = new.item_id
     and m.source_doc_type = 'stock_transfer' and m.source_doc_id = new.transfer_id::text
     and m.movement_type = 'transfer_in' and m.idempotency_key like 'trf:%:' || new.id || ':in'
     and m.created_at = now();  -- posted by this transaction
  -- each increase uses up what was posted: the running total lives for this transaction
  v_in_used := coalesce(nullif(current_setting(v_in, true), ''), '0')::numeric
             + greatest(new.qty_received - old.qty_received, 0);
  v_back_used := coalesce(nullif(current_setting(v_back, true), ''), '0')::numeric
             + greatest(new.qty_returned - old.qty_returned, 0);
  if (new.qty_received > old.qty_received and v_in_used > v_received)
     or (new.qty_returned > old.qty_returned and v_back_used > v_returned) then
    raise exception 'This stock movement was already counted. Nothing changed. Open the transfer again.'
      using errcode = '23505';
  end if;
  perform set_config(v_in, v_in_used::text, true);
  perform set_config(v_back, v_back_used::text, true);
  return new;
end $fn$;

revoke all on function public._inv_transfer_line_posted_guard() from public, anon, authenticated;

create or replace trigger inv_transfer_line_posted_guard
  before update on public.stock_transfer_lines
  for each row when (new.qty_received > old.qty_received or new.qty_returned > old.qty_returned)
  execute function public._inv_transfer_line_posted_guard();

-- Permission and site scope for one transfer request, as they stand right now. Called
-- first by the transfer functions and again by the public wrappers when a call ends.
create or replace function public._inv_transfer_gate(p jsonb, p_mode text)
returns void language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_country text; v_site text;
begin
  if not public.is_approved_and_unlocked()
     or not (public.inv_can('transfer') or (p_mode = 'receive' and public.inv_can('receive'))) then
    if p_mode = 'return' then
      raise exception 'Stock permission "transfer" is required.' using errcode = '42501';
    end if;
    raise exception 'Stock permission "transfer" or "receive" is required.' using errcode = '42501';
  end if;
  select t.country, case when p_mode = 'return' then t.site else t.to_site end into v_country, v_site
    from public.stock_transfers t
   where t.id = nullif(p->>'transfer_id', '')::uuid and t.organisation_id = public.app_current_org();
  if not found then raise exception 'Transfer not found.' using errcode = 'P0002'; end if;
  if not public._inv_scope_ok(v_country, v_site) then
    if p_mode = 'return' then
      raise exception 'The source site is outside your scope.' using errcode = '42501';
    end if;
    raise exception 'The destination is outside your scope.' using errcode = '42501';
  end if;
end $fn$;

revoke all on function public._inv_transfer_gate(jsonb, text) from public, anon, authenticated;

-- A request with no stored answer: what does the ledger already hold under its key?
-- null = nothing (a new request); the replay answer = exactly this request, for this
-- transfer and direction; anything else raises 23505. Callers run the gate first.
create or replace function public._inv_transfer_prior(p jsonb, p_mode text)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_org uuid := public.app_current_org(); v_t public.stock_transfers%rowtype;
  v_key text := btrim(p->>'idempotency_key'); v_prefix text := 'trf:' || btrim(p->>'idempotency_key') || ':';
  v_lines jsonb := case when jsonb_typeof(p->'lines') = 'array' then p->'lines' else '[]'::jsonb end;
  v_ids uuid[]; v_posted int; v_sent int; v_asked int; v_distinct int; v_same int; v_exact boolean := false;
begin
  -- the lock waits for a move that already holds the transfer and is still committing
  select * into v_t from public.stock_transfers
   where id = nullif(p->>'transfer_id', '')::uuid and organisation_id = v_org for update;
  if not found then return null; end if; -- the caller's own checks refuse it
  -- every stock posting of the company under this key
  select count(*), count(distinct m.created_at), array_agg(m.id) into v_posted, v_sent, v_ids
    from public.stock_movements m
   where m.organisation_id = v_org
     -- transfer postings, on any transfer; one segment then the leg, so key "a" never
     -- picks up the postings of key "a:b"
     and ((starts_with(m.idempotency_key, v_prefix)
           and substr(m.idempotency_key, length(v_prefix) + 1) ~ '^[^:]+:(out|in|transit|rel)$')
          -- the key itself, or a whole part of another kind of posting's key
          or m.idempotency_key = v_key
          or (not starts_with(m.idempotency_key, 'trf:')
              and position(':' || v_key || ':' in ':' || m.idempotency_key || ':') > 0));
  if v_posted = 0 then return null; end if;
  begin
    with asked as (
      select nullif(x.value->>'line_id', '')::uuid as line_id,
             coalesce(nullif(x.value->>'received_qty', ''), x.value->>'qty')::numeric as qty,
             lower(coalesce(x.value->>'condition', '')) as cond
        from jsonb_array_elements(v_lines) x),
    expected as (  -- the two legs each requested line of this transfer must have posted
      select l.id || ':' || k.side as leg, case k.side when 'in' then a.qty else -a.qty end as qty,
             -- the condition the mover and the ledger would have given the arriving stock
             case when k.side = 'in' then lower(coalesce(nullif(btrim(
               case when a.cond in ('', 'good') then l.condition else a.cond end), ''), 'new')) end as landed
        from asked a
        join public.stock_transfer_lines l on l.id = a.line_id and l.transfer_id = v_t.id
       cross join (values ('out'), ('in')) k(side))
    select count(*), count(distinct a.line_id),
           (select count(*) from public.stock_movements d
              left join public.stock_records s on s.id = d.stock_id
             where d.id = any (v_ids) and starts_with(d.idempotency_key, v_prefix)
               and d.source_doc_type = 'stock_transfer' and d.source_doc_id = v_t.id::text
               and d.reason like p_mode || ' %'
               and exists (select 1 from expected e
                            where e.leg = substr(d.idempotency_key, length(v_prefix) + 1) and e.qty = d.qty_change
                              and (e.landed is null or s.condition = e.landed)))
      into v_asked, v_distinct, v_same
      from asked a;
    v_exact := v_sent = 1 and v_asked > 0 and v_distinct = v_asked and v_posted = 2 * v_asked and v_same = v_posted;
  exception when data_exception then
    v_exact := false; -- an unreadable id or quantity is not the request that was posted
  end;
  if not v_exact then
    if p_mode = 'return' then
      raise exception 'This return was already sent with different lines or quantities. Nothing was returned. Open the transfer again.'
        using errcode = '23505';
    end if;
    raise exception 'This receipt was already sent with different lines or quantities. Nothing was received. Open the transfer again.'
      using errcode = '23505';
  end if;
  -- not stored: the ledger remains the only record of an old key
  return jsonb_build_object('transfer_id', v_t.id, 'status', v_t.status, 'replayed', true);
end $fn$;

revoke all on function public._inv_transfer_prior(jsonb, text) from public, anon, authenticated;

create or replace function public._inv_transfer_receive(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare p jsonb := p_payload; v_req jsonb;
begin
  -- 20261130180000: permission and destination scope before anything that depends on the
  -- key or the content (the public wrapper checks again when the call ends).
  perform public._inv_transfer_gate(p, 'receive');
  -- answer a retry from the stored result, before the mover checks the status or
  -- adds anything to the line.
  v_req := public._inv_req_begin('inv_transfer_receive', p);
  if v_req is not null then return v_req; end if;
  -- No stored request: the key may still be on the ledger from before this file.
  v_req := public._inv_transfer_prior(p, 'receive');
  if v_req is not null then return v_req; end if;
  -- A line named twice would be counted twice while its stock moves once.
  -- (A missing or non-array "lines" is refused by the mover.)
  if jsonb_typeof(p->'lines') = 'array' then
    if exists (select 1 from jsonb_array_elements(p->'lines') x
                where nullif(x.value->>'line_id', '') is not null
                group by (x.value->>'line_id')::uuid having count(*) > 1) then
      raise exception 'The same transfer line is listed more than once. Nothing was received.'
        using errcode = '22023';
    end if;
  end if;
  return public._inv_req_end('inv_transfer_receive', p, public._inv_transfer_move(p, 'receive'));
end $fn$;

revoke all on function public._inv_transfer_receive(jsonb) from public, anon, authenticated;

-- Return: insert the gate before the first request check (reason), and the old-key
-- check plus the repeated-line refusal after the replay answer, of the live body. Each
-- anchor is one line, so it matches whatever line endings the body uses.
do $ret$
declare v_def text; v_anchor text := '  if v_req is not null then return v_req; end if;'; v_n int;
  -- the first line after the permission check
  v_first text := '  if nullif(btrim(p->>''reason''), '''') is null then raise exception ''Give a reason.'' using errcode = ''22023''; end if;';
  v_scope text := $blk$  -- 20261130180000 scope begin
  perform public._inv_transfer_gate(p, 'return');
  -- a used key is answered as one (23505) before a missing reason is: stored request
  -- with other content, or anything on the ledger under the key
  if nullif(btrim(p->>'reason'), '') is null and nullif(btrim(p->>'idempotency_key'), '') is not null then
    perform public._inv_req_begin('inv_transfer_return_remaining', p);
    perform public._inv_transfer_prior(p - 'lines', 'return');
  end if;
  -- 20261130180000 scope end$blk$;
  v_block text := $blk$  -- 20261130180000 begin
  -- a key with no stored request may still be on the ledger: exactly this return
  -- replays, anything else under it is refused
  v_req := public._inv_transfer_prior(p, 'return');
  if v_req is not null then
    return v_req;
  end if;
  if jsonb_typeof(p->'lines') = 'array' then
    if exists (select 1 from jsonb_array_elements(p->'lines') x
                where nullif(x.value->>'line_id', '') is not null
                group by (x.value->>'line_id')::uuid having count(*) > 1) then
      raise exception 'The same transfer line is listed more than once. Nothing was returned.'
        using errcode = '22023';
    end if;
  end if;
  -- 20261130180000 end$blk$;
begin
  if to_regprocedure('public._inv_transfer_return_remaining(jsonb)') is null then
    raise exception 'Precondition: the return function is missing. Nothing applied.';
  end if;
  v_def := pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure);
  if strpos(v_def, '20261130180000 scope begin') > 0 then return; end if;
  v_n := (length(v_def) - length(replace(v_def, v_anchor, ''))) / length(v_anchor);
  if v_n <> 1 then
    raise exception 'Precondition: return replay line found % times. Nothing applied.', v_n;
  end if;
  v_n := (length(v_def) - length(replace(v_def, v_first, ''))) / length(v_first);
  if v_n <> 1 then
    raise exception 'Precondition: return reason line found % times. Nothing applied.', v_n;
  end if;
  v_def := replace(v_def, v_first, v_scope || chr(10) || v_first);
  execute replace(v_def, v_anchor, v_anchor || chr(10) || v_block);
end $ret$;

revoke all on function public._inv_transfer_return_remaining(jsonb) from public, anon, authenticated;

-- The public functions (20261120107000 one-line wrappers; grants are kept by REPLACE).
create or replace function public.inv_transfer_receive(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_res jsonb;
begin
  -- 20261130180000: whatever the call ends in (stored answer, new move or error), it is
  -- released only to a caller who still has permission and scope when it ends.
  begin
    v_res := public._inv_transfer_receive(p_payload);
  exception when others then
    perform public._inv_transfer_gate(p_payload, 'receive');
    raise;
  end;
  perform public._inv_transfer_gate(p_payload, 'receive');
  return v_res;
end $fn$;

create or replace function public.inv_transfer_return_remaining(p_payload jsonb)
returns jsonb language plpgsql security definer set search_path = public, pg_temp as $fn$
declare v_res jsonb;
begin
  -- 20261130180000: whatever the call ends in (stored answer, new move or error), it is
  -- released only to a caller who still has permission and scope when it ends.
  begin
    v_res := public._inv_transfer_return_remaining(p_payload);
  exception when others then
    perform public._inv_transfer_gate(p_payload, 'return');
    raise;
  end;
  perform public._inv_transfer_gate(p_payload, 'return');
  return v_res;
end $fn$;

commit;
