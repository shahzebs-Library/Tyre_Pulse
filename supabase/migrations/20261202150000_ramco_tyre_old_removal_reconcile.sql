-- Keep Ramco's removed-tyre readings on the old serial, not the replacement.
-- This migration only changes the reconciliation RPC definition when applied.
CREATE OR REPLACE FUNCTION public.tyre_import_reconcile(
  p_rows jsonb,
  p_country text DEFAULT NULL::text,
  p_dry_run boolean DEFAULT true
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'public'
AS $function$
DECLARE
  v_org uuid := public.app_current_org();
  v_batch uuid := gen_random_uuid();
  v_country text := nullif(btrim(coalesce(p_country, '')), '');
  r jsonb;
  v_res jsonb;
  v_status text;
  v_moved int := 0;
  v_counts jsonb := '{}'::jsonb;
  v_review jsonb := '[]'::jsonb;
  v_asset text;
  v_pos text;
  v_old_serial text;
  v_old_remove_date date;
  v_old_remove_km numeric;
  v_old_remove_hrs numeric;
  v_active_count int;
  v_prev public.tyre_records%rowtype;
  v_prev_date date;
  v_tyre_id uuid;
  v_rem_date date;
  v_rem_km numeric;
  v_rem_hrs numeric;
  v_total_km numeric;
  v_total_hrs numeric;
  v_new jsonb;
BEGIN
  IF v_org IS NULL THEN RAISE EXCEPTION 'No organisation in session' USING errcode = '42501'; END IF;
  IF NOT public.app_is_elevated() THEN
    RAISE EXCEPTION 'You do not have permission to reconcile tyre replacements' USING errcode = '42501';
  END IF;
  IF v_country IS NOT NULL AND lower(v_country) = 'all' THEN v_country := NULL; END IF;
  IF v_country IS NULL THEN RETURN jsonb_build_object('ok', false, 'reason', 'country_required'); END IF;
  v_country := public.normalize_country(v_country);
  IF NOT public.app_can_see_country(v_country) THEN RETURN jsonb_build_object('ok', false, 'reason', 'forbidden'); END IF;
  IF jsonb_typeof(p_rows) IS DISTINCT FROM 'array' THEN RETURN jsonb_build_object('ok', false, 'reason', 'rows_must_be_array'); END IF;

  FOR r IN
    SELECT e FROM jsonb_array_elements(p_rows) e
    WHERE nullif(btrim(coalesce(e->>'removal_date', '')), '') IS NULL
    ORDER BY (e->>'issue_date') NULLS LAST
  LOOP
    BEGIN
      v_res := NULL;
      v_old_serial := nullif(upper(btrim(coalesce(r->>'old_serial_no', ''))), '');
      v_old_remove_date := NULL;
      v_old_remove_km := public._to_num(r->>'old_removal_km');
      v_old_remove_hrs := public._to_num(r->>'old_removal_hrs');
      IF nullif(btrim(coalesce(r->>'old_removal_date', '')), '') IS NOT NULL THEN
        BEGIN
          v_old_remove_date := (r->>'old_removal_date')::date;
        EXCEPTION WHEN others THEN
          v_res := jsonb_build_object('status', 'error', 'message', 'invalid_old_removal_date');
        END;
      END IF;

      v_asset := nullif(upper(regexp_replace(coalesce(r->>'asset_no', ''), '\s+', '', 'g')), '');
      v_pos := nullif(upper(btrim(coalesce(r->>'tyre_position', r->>'position', ''))), '');

      IF v_res IS NULL AND v_asset IS NOT NULL AND v_pos IS NOT NULL THEN
        SELECT count(*) INTO v_active_count
        FROM public.tyre_records t
        WHERE t.organisation_id IS NOT DISTINCT FROM v_org
          AND coalesce(t.country, '') = coalesce(v_country, '')
          AND upper(regexp_replace(coalesce(t.asset_no, t.asset_number, ''), '\s+', '', 'g')) = v_asset
          AND upper(btrim(coalesce(t.tyre_position, t.position, ''))) = v_pos
          AND public.tyre_status_is_active(t.status);

        IF v_active_count = 1 THEN
          SELECT t.* INTO v_prev
          FROM public.tyre_records t
          WHERE t.organisation_id IS NOT DISTINCT FROM v_org
            AND coalesce(t.country, '') = coalesce(v_country, '')
            AND upper(regexp_replace(coalesce(t.asset_no, t.asset_number, ''), '\s+', '', 'g')) = v_asset
            AND upper(btrim(coalesce(t.tyre_position, t.position, ''))) = v_pos
            AND public.tyre_status_is_active(t.status)
          FOR UPDATE;
          v_prev_date := coalesce(v_prev.issue_date, v_prev.fitment_date);

          IF v_old_serial IS NOT NULL AND upper(btrim(coalesce(v_prev.serial_no, ''))) <> v_old_serial THEN
            v_res := jsonb_build_object('status', 'ambiguous_old_serial_mismatch', 'tyre_id', v_prev.id);
          ELSIF v_old_remove_date IS NOT NULL AND (
            v_prev_date IS NULL
            OR v_old_remove_date < v_prev_date
            OR v_old_remove_date > nullif(r->>'issue_date', '')::date
          ) THEN
            v_res := jsonb_build_object('status', 'ambiguous_old_removal_date', 'tyre_id', v_prev.id);
          ELSIF v_old_remove_km > 1 AND (
            (v_prev.km_at_fitment > 1 AND v_old_remove_km < v_prev.km_at_fitment)
            OR (public._to_num(r->>'km_at_fitment') > 1 AND v_old_remove_km > public._to_num(r->>'km_at_fitment'))
          ) THEN
            v_res := jsonb_build_object('status', 'ambiguous_old_removal_km', 'tyre_id', v_prev.id);
          ELSIF v_old_remove_hrs > 0 AND (
            (v_prev.hrs_at_fitment > 0 AND v_old_remove_hrs < v_prev.hrs_at_fitment)
            OR (public._to_num(r->>'hrs_at_fitment') > 0 AND v_old_remove_hrs > public._to_num(r->>'hrs_at_fitment'))
          ) THEN
            v_res := jsonb_build_object('status', 'ambiguous_old_removal_hours', 'tyre_id', v_prev.id);
          END IF;
        END IF;
      END IF;

      IF v_res IS NULL THEN
        v_res := public._tyre_close_replaced(
          v_org, v_country, r->>'asset_no', coalesce(r->>'tyre_position', r->>'position'),
          r->>'serial_no', nullif(r->>'issue_date', '')::date,
          public._to_num(r->>'km_at_fitment'), public._to_num(r->>'hrs_at_fitment'),
          'erp_intake', v_batch, p_dry_run, false
        );
      END IF;

      IF v_res->>'status' IN ('closed', 'no_previous', 'not_applicable', 'would_close') THEN
        v_moved := v_moved + public._tyre_close_serial_elsewhere(
          v_org, v_country, r->>'asset_no', r->>'serial_no',
          nullif(r->>'issue_date', '')::date, 'erp_intake', v_batch, p_dry_run
        );
      END IF;

      v_tyre_id := nullif(v_res->>'tyre_id', '')::uuid;
      IF NOT p_dry_run
         AND v_res->>'status' = 'closed'
         AND v_tyre_id IS NOT NULL
         AND (v_old_remove_date IS NOT NULL OR v_old_remove_km > 1 OR v_old_remove_hrs > 0) THEN
        SELECT t.* INTO v_prev FROM public.tyre_records t WHERE t.id = v_tyre_id FOR UPDATE;
        v_rem_date := coalesce(v_old_remove_date, v_prev.removal_date);
        v_rem_km := CASE WHEN v_old_remove_km > 1 THEN v_old_remove_km ELSE v_prev.km_at_removal END;
        v_rem_hrs := CASE WHEN v_old_remove_hrs > 0 THEN v_old_remove_hrs ELSE v_prev.hrs_at_removal END;
        v_total_km := public.tyre_km_life(v_prev.km_at_fitment, v_rem_km, NULL, v_prev.vehicle_type);
        IF v_rem_hrs IS NOT NULL AND v_prev.hrs_at_fitment IS NOT NULL THEN
          v_total_hrs := v_rem_hrs - v_prev.hrs_at_fitment;
        ELSE
          v_total_hrs := v_prev.total_hrs;
        END IF;
        v_new := jsonb_strip_nulls(jsonb_build_object(
          'removal_date', v_rem_date, 'km_at_removal', v_rem_km,
          'hrs_at_removal', v_rem_hrs, 'total_km', v_total_km,
          'total_hrs', v_total_hrs, 'status', 'Removed'
        ));
        UPDATE public.tyre_records t
        SET removal_date = v_rem_date,
            km_at_removal = coalesce(v_rem_km, t.km_at_removal),
            hrs_at_removal = coalesce(v_rem_hrs, t.hrs_at_removal),
            total_km = coalesce(v_total_km, t.total_km),
            total_hrs = coalesce(v_total_hrs, t.total_hrs),
            status = 'Removed'
        WHERE t.id = v_tyre_id;
        UPDATE public.tyre_replacement_log l
        SET replaced_on = v_rem_date, new_values = v_new
        WHERE l.batch_id = v_batch AND l.tyre_id = v_tyre_id;
      END IF;
    EXCEPTION WHEN others THEN
      v_res := jsonb_build_object('status', 'error', 'message', sqlerrm);
    END;

    v_status := v_res->>'status';
    v_counts := jsonb_set(v_counts, ARRAY[v_status], to_jsonb(coalesce((v_counts->>v_status)::int, 0) + 1));
    IF NOT p_dry_run AND (v_status LIKE 'ambiguous%' OR v_status = 'error') THEN
      INSERT INTO public.stg_monthly_tyres_audit(country, organisation_id, action, reason, payload, tyre_record_id)
      VALUES (
        v_country, v_org, 'rejected', 'replacement_needs_review:' || v_status,
        jsonb_strip_nulls(jsonb_build_object(
          'source', 'erp_intake', 'country', v_country, 'veh_no', r->>'asset_no',
          'tyre_position', coalesce(r->>'tyre_position', r->>'position'),
          'tyre_no', r->>'serial_no', 'tyre_fix_date', r->>'issue_date',
          'fixed_km', r->>'km_at_fitment', 'fixed_hrs', r->>'hrs_at_fitment',
          'job_card_no', r->>'job_card', 'veh_type', r->>'vehicle_type',
          'item_tyre', r->>'size', 'brand', r->>'brand',
          'old_serial_no', r->>'old_serial_no', 'old_removal_date', r->>'old_removal_date',
          'old_removal_km', r->>'old_removal_km', 'old_removal_hrs', r->>'old_removal_hrs'
        )),
        v_tyre_id
      );
    END IF;
    IF (v_status LIKE 'ambiguous%' OR v_status IN ('error', 'same_tyre')) THEN
      v_review := v_review || jsonb_build_array(jsonb_build_object(
        'asset_no', r->>'asset_no', 'position', coalesce(r->>'tyre_position', r->>'position'),
        'serial_no', r->>'serial_no', 'issue_date', r->>'issue_date', 'status', v_status,
        'old_serial_no', r->>'old_serial_no', 'old_removal_date', r->>'old_removal_date',
        'old_removal_km', r->>'old_removal_km'
      ));
    END IF;
  END LOOP;

  RETURN jsonb_build_object(
    'ok', true, 'dry_run', p_dry_run,
    'batch_id', CASE WHEN p_dry_run THEN NULL ELSE v_batch END,
    'counts', v_counts, 'moved_from_other_vehicle', v_moved,
    'review', (SELECT coalesce(jsonb_agg(q.e), '[]'::jsonb) FROM (SELECT e FROM jsonb_array_elements(v_review) e LIMIT 200) q),
    'review_total', jsonb_array_length(v_review), 'held', v_review,
    'source_removal_details_supported', true
  );
END;
$function$;
