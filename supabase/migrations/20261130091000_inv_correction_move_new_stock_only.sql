-- 20261130091000_inv_correction_move_new_stock_only.sql
-- STATUS: APPLIED LIVE 2026-11-30 with the owner's yes, after a rolled-back test on the live schema (all
-- VERIFY cases passed); recorded in supabase_migrations.
--
-- WHY (GitHub review of PR 631): a correction on a used or supplier-owned stock line that named a
-- "found elsewhere" location posted the found quantity as NEW, company-OWNED stock, because the
-- destination posting carries no condition / ownership / supplier. Live the same day: 0 correction
-- requests, so nothing was converted.
--
-- WHAT: a move is accepted only when the source line is new company stock. Both the request and the
-- approval refuse otherwise. Patched into the live function bodies (each anchor must occur once), so
-- nothing else in them changes.
--
-- VERIFY: request with move_to_location_id from a used line -> 22023; from a new owned line ->
--   unchanged; approving such a stored request -> 22023.
-- ROLLBACK: re-run inv_entry_correction_request from 20261129190000 and
--   inv_entry_correction_decide from 20261129120000.

begin;

do $patch$
declare
  v_anchor constant text := 'v_cur := coalesce(v_rec.qty_on_hand, 0);';
  v_msg constant text := 'Stock found elsewhere can only be reported for new company stock. Correct each location on its own.';
  r record; v_def text; v_guard text;
begin
  for r in select * from (values
      ('public.inv_entry_correction_request(jsonb)', 'v_move_loc'),
      ('public.inv_entry_correction_decide(jsonb)', 'v_row.move_to_location_id')) t(fn, move_ref)
  loop
    v_def := pg_get_functiondef(r.fn::regprocedure);
    if position(v_msg in v_def) > 0 then continue; end if;  -- already patched
    if (length(v_def) - length(replace(v_def, v_anchor, ''))) / length(v_anchor) <> 1 then
      raise exception 'Anchor not found exactly once in %', r.fn;
    end if;
    v_guard := format(
      'if %s is not null and v_rec.id is not null' || chr(10)
      || '     and (v_rec.condition is distinct from ''new'' or v_rec.ownership is distinct from ''owned''' || chr(10)
      || '          or v_rec.owner_supplier_id is not null) then' || chr(10)
      || '    raise exception %L using errcode = ''22023'';' || chr(10)
      || '  end if;' || chr(10) || '  ', r.move_ref, v_msg);
    execute replace(v_def, v_anchor, v_guard || v_anchor);
  end loop;
end $patch$;

commit;
