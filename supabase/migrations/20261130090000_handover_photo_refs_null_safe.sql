-- 20261130090000_handover_photo_refs_null_safe.sql
-- STATUS: APPLIED LIVE 2026-11-30 with the owner's yes, after a rolled-back test on the live schema (all
-- VERIFY cases passed); recorded in supabase_migrations.
--
-- WHY (GitHub review of PR 631): on a signed handover, handover_photo_refs_kept compared
-- (new -> 'photo') = (old -> 'photo'). When the key was REMOVED the comparison was NULL, bool_and
-- ignored it, and the removal was accepted. The damage photos' key (photo_url) was also not treated
-- as a photo reference, so a late damage photo could not be filled in after signing.
--
-- WHAT: the check is NULL-safe (an existing reference that is missing or different returns false),
-- and photo_url joins photo / photo_ref: it may be filled while empty, never removed or replaced.
-- Only these two immutable helpers change; guard_handover_record_integrity is untouched.
--
-- VERIFY: removing or replacing photo / photo_ref / photo_url / photos -> false; filling an empty
--   one -> true and handover_strip_photo_refs(old) = handover_strip_photo_refs(new).
-- ROLLBACK: re-run the two functions from 20261129090000_handover_receipt_fix.sql.

begin;

create or replace function public.handover_strip_photo_refs(p jsonb)
returns jsonb language sql immutable set search_path = '' as $$
  select coalesce(jsonb_agg(case when jsonb_typeof(e) = 'object' then e - 'photo' - 'photos' - 'photo_ref' - 'photo_url' else e end order by o), '[]'::jsonb)
    from jsonb_array_elements(case when jsonb_typeof(p) = 'array' then p else '[]'::jsonb end) with ordinality as t(e, o)
$$;

-- true when every photo ref that was set in OLD is unchanged in NEW.
create or replace function public.handover_photo_refs_kept(p_old jsonb, p_new jsonb)
returns boolean language sql immutable set search_path = '' as $$
  select coalesce(bool_and(
           (coalesce(o.e ->> 'photo', '') = '' or (n.e -> 'photo') is not distinct from (o.e -> 'photo'))
       and (coalesce(o.e ->> 'photo_ref', '') = '' or (n.e -> 'photo_ref') is not distinct from (o.e -> 'photo_ref'))
       and (coalesce(o.e ->> 'photo_url', '') = '' or (n.e -> 'photo_url') is not distinct from (o.e -> 'photo_url'))
       and (o.e ->> 'photos' is null or coalesce((n.e -> 'photos') @> (o.e -> 'photos'), false))), true)
    from jsonb_array_elements(case when jsonb_typeof(p_old) = 'array' then p_old else '[]'::jsonb end) with ordinality as o(e, i)
    join jsonb_array_elements(case when jsonb_typeof(p_new) = 'array' then p_new else '[]'::jsonb end) with ordinality as n(e, j) on i = j
   where jsonb_typeof(o.e) = 'object'
$$;

commit;
