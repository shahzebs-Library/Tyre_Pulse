/**
 * Imports service - the only place the Data Intake Center talks to the import_*
 * staging tables (V45) and the commit RPCs (V46). Thin Supabase wrappers with
 * explicit columns; every method throws on error.
 */
import { supabase } from '../supabase'
import { ServiceError, unwrap, fetchAllPages, fetchAllRpcPages, isNotProvisioned } from './_client'
import { toUserMessage } from '../safeError'
import { allInOrder } from '../concurrency'
import { MODULE_FIELDS, MODULE_TABLES, normaliseToken } from '../import/synonyms'
import { naturalKey } from '../import/validate'
import { queryClient } from '../queryClient'

const BUCKET = 'import-files'
const MAX_IMPORT_FILE_BYTES = 100 * 1024 * 1024
const IMPORT_EXTENSIONS = new Set(['xlsx', 'xls', 'xlsm', 'xlsb', 'ods', 'csv', 'tsv', 'txt'])

function extensionOf(name = '') {
  const clean = String(name).trim().toLowerCase()
  const dot = clean.lastIndexOf('.')
  return dot > -1 ? clean.slice(dot + 1) : ''
}

/** Client preflight only; storage limits and database guards remain authoritative. */
export async function validateImportFile(file) {
  if (!file || typeof file.arrayBuffer !== 'function') throw new ServiceError('Choose a valid import file.', 'IMPORT_FILE_REQUIRED')
  const ext = extensionOf(file.name)
  if (!IMPORT_EXTENSIONS.has(ext)) throw new ServiceError('Only XLSX, XLS, XLSM, XLSB, ODS, CSV, TSV, or TXT files are allowed.', 'IMPORT_FILE_TYPE')
  if (!Number.isFinite(file.size) || file.size <= 0) throw new ServiceError('The selected file is empty.', 'IMPORT_FILE_EMPTY')
  if (file.size > MAX_IMPORT_FILE_BYTES) throw new ServiceError('The import file exceeds the 100 MB limit.', 'IMPORT_FILE_TOO_LARGE')
  const head = new Uint8Array(await file.slice(0, 8).arrayBuffer())
  const zip = head[0] === 0x50 && head[1] === 0x4b && [0x03, 0x05, 0x07].includes(head[2])
  const ole = head[0] === 0xd0 && head[1] === 0xcf && head[2] === 0x11 && head[3] === 0xe0
  const binaryExt = ['xlsx', 'xlsm', 'xlsb', 'ods'].includes(ext)
  if (binaryExt && !zip) throw new ServiceError('The file contents do not match the selected spreadsheet type.', 'IMPORT_FILE_SIGNATURE')
  if (ext === 'xls' && !ole) throw new ServiceError('The file contents are not a valid legacy XLS file.', 'IMPORT_FILE_SIGNATURE')
  if (['csv', 'tsv', 'txt'].includes(ext) && head.includes(0)) throw new ServiceError('The text import contains binary data.', 'IMPORT_FILE_SIGNATURE')
  return { extension: ext, size: file.size }
}

function uuid() {
  return (crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`)
}

async function currentUser() {
  const { data, error } = await supabase.auth.getUser()
  if (error || !data?.user) throw new ServiceError('Your session is no longer valid. Sign in and retry.', 'AUTH_REQUIRED', error)
  return data.user
}

/** The caller's organisation_id (for storage paths); falls back to default org.
 * Reads BOTH mirror columns and prefers organisation_id, falling back to org_id,
 * so a row where only one is populated still resolves a real org. */
async function currentOrgId(userId) {
  if (!userId) throw new ServiceError('An authenticated user is required.', 'AUTH_REQUIRED')
  const { data, error } = await supabase.from('profiles').select('organisation_id,org_id,approved,locked').eq('id', userId).maybeSingle()
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  if (!data || data.approved === false || data.locked === true) throw new ServiceError('This account is not active for imports.', 'IMPORT_ACCOUNT_INACTIVE')
  const org = data.organisation_id ?? data.org_id
  if (!org) throw new ServiceError('Your account is not assigned to an organisation.', 'IMPORT_ORG_REQUIRED')
  return org
}

/**
 * The storage path the import pipeline uses for a file:
 * `<org>/<country|NA>/<module>/<uuid>/<safe name>`. The import_files identity
 * trigger refuses any path whose first segment is not the caller's org, so a
 * metadata-only record (an upload whose bytes are not kept, e.g. Cost/M3) must
 * still carry a path in this shape.
 */
export async function importStoragePath({ country, module, filename } = {}) {
  const user = await currentUser()
  const org = await currentOrgId(user?.id)
  const safeName = String(filename || 'upload').replace(/[^\w.\-]+/g, '_')
  return `${org}/${country || 'NA'}/${module || 'import'}/${uuid()}/${safeName}`
}

/**
 * Look up a previously-uploaded file by content hash and tell whether it was
 * ever committed. Used to recover gracefully from duplicate-hash uploads instead
 * of dead-ending the user.
 */
async function findFileBySha(sha256) {
  if (!sha256) return null
  const { data: f } = await supabase.from('import_files')
    .select('id,storage_path').eq('sha256', sha256).maybeSingle()
  if (!f) return null
  const { data: b } = await supabase.from('import_batches')
    .select('id').eq('file_id', f.id).eq('import_status', 'committed').limit(1).maybeSingle()
  return { id: f.id, storagePath: f.storage_path, committedBatchId: b?.id ?? null }
}

/**
 * Upload the original file to the PRIVATE import-files bucket and record it.
 * Path: <org>/<country>/<module>/<uuid>/<filename>. Returns file metadata.
 *
 * Duplicate-hash recovery: the same bytes may already have a file row (e.g. an
 * earlier attempt that never finished). Rather than dead-ending with "already
 * imported", we: (a) remove the redundant object we just stored, (b) if the
 * prior upload was actually COMMITTED, block with a pointer to History, else
 * (c) REUSE the orphaned prior file and let the import continue.
 */
export async function uploadOriginalFile(file, { module, country, sha256 }) {
  await validateImportFile(file)
  const user = await currentUser()
  const org = await currentOrgId(user?.id)
  const safeName = (file.name || 'upload').replace(/[^\w.\-]+/g, '_')
  const path = `${org}/${country || 'NA'}/${module}/${uuid()}/${safeName}`

  const { error: upErr } = await supabase.storage.from(BUCKET).upload(path, file, {
    contentType: file.type || 'application/octet-stream',
    upsert: false,
  })
  if (upErr) throw new ServiceError(toUserMessage(upErr, 'Could not upload the file.'), upErr.statusCode, upErr)

  const row = {
    country: country || null,
    storage_bucket: BUCKET,
    storage_path: path,
    original_filename: file.name || safeName,
    mime_type: file.type || null,
    size_bytes: file.size ?? null,
    sha256: sha256 ?? null,
    created_by: user?.id ?? null,
  }
  const { data, error } = await supabase.from('import_files').insert(row).select('id').single()
  if (error) {
    // 23505 = duplicate sha256 for this org - recover instead of dead-ending.
    if (error.code === '23505') {
      await supabase.storage.from(BUCKET).remove([path]).catch(() => {})
      const prior = await findFileBySha(sha256)
      if (prior?.committedBatchId) {
        const e = new ServiceError(
          'This file was already imported and committed. Open it from Import History instead of re-importing.',
          '23505', error,
        )
        e.alreadyCommitted = true
        e.batchId = prior.committedBatchId
        throw e
      }
      // Orphaned earlier upload (never committed) → reuse it and continue.
      return { fileId: prior?.id ?? null, bucket: BUCKET, path: prior?.storagePath ?? path, sha256, reused: true }
    }
    await supabase.storage.from(BUCKET).remove([path]).catch(() => {})
    throw new ServiceError(toUserMessage(error), error.code, error)
  }
  return { fileId: data.id, bucket: BUCKET, path, sha256 }
}

/**
 * Upload one extracted attachment (from an accident evidence ZIP) to the PRIVATE
 * import-files bucket and record it in import_files. We reuse the import-files
 * bucket (not accident-photos) so EVERY artefact of an import - the source
 * workbook and its evidence package - lives under one org/country/batch path,
 * shares one RLS surface, and is governed by one retention policy. Downloads are
 * always via short-lived signed URLs; no public URL is ever produced.
 *
 * Path: <org>/<country>/accident/<batchId>/attachments/<uuid>/<filename>.
 *
 * @param {File|Blob} file            Extracted file (a Blob carries no .name).
 * @param {Object}    opts
 * @param {string}    opts.batchId    Owning import batch.
 * @param {string}    [opts.country]  Country scope for the storage path.
 * @param {string}    [opts.filename] Original filename (required when file is a Blob).
 * @param {string}    [opts.sha256]   Optional content hash for dedupe.
 * @returns {Promise<{ fileId: string|null, bucket: string, path: string }>}
 */
export async function uploadAttachment(file, { batchId, country, filename, sha256 } = {}) {
  const user = await currentUser()
  const org = await currentOrgId(user?.id)
  const name = filename || file?.name || 'attachment'
  const safeName = name.replace(/[^\w.\-]+/g, '_')
  const path = `${org}/${country || 'NA'}/accident/${batchId || 'unbatched'}/attachments/${uuid()}/${safeName}`

  const { error: upErr } = await supabase.storage.from(BUCKET).upload(path, file, {
    contentType: file?.type || 'application/octet-stream',
    upsert: false,
  })
  if (upErr) throw new ServiceError(toUserMessage(upErr, 'Could not upload the file.'), upErr.statusCode, upErr)

  // Metadata and bytes are one logical unit. If metadata fails, remove the bytes
  // so an untraceable object can never remain in storage.
  let fileId = null
  try {
    const row = {
      country: country || null,
      storage_bucket: BUCKET,
      storage_path: path,
      original_filename: name,
      mime_type: file?.type || null,
      size_bytes: file?.size ?? null,
      sha256: sha256 ?? null,
      created_by: user?.id ?? null,
    }
    const { data, error } = await supabase.from('import_files').insert(row).select('id').single()
    if (error?.code === '23505') {
      await supabase.storage.from(BUCKET).remove([path]).catch(() => {})
      const prior = await findFileBySha(sha256)
      return { fileId: prior?.id ?? null, bucket: BUCKET, path: prior?.storagePath ?? null, reused: true }
    }
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    fileId = data?.id ?? null
  } catch (err) {
    await supabase.storage.from(BUCKET).remove([path]).catch(() => {})
    throw err
  }

  return { fileId, bucket: BUCKET, path }
}

/**
 * Bulk-insert attachment match records (V45 import_attachment_matches). Columns
 * are explicit and real: batch_id, file_id, match_key, match_kind,
 * matched_entity_type, matched_entity_id, status. organisation_id is set by the
 * table default + RLS (app_current_org), never by the client.
 *
 * @param {Array<{ batchId?: string, fileId?: string|null, matchKey?: string,
 *   matchKind?: string, matchedEntityType?: string|null,
 *   matchedEntityId?: string|null, status?: string }>} rows
 * @returns {Promise<number>} number of rows recorded
 */
export async function recordAttachmentMatches(rows) {
  if (!rows?.length) return 0
  const payload = rows.map((r) => ({
    batch_id: r.batchId ?? null,
    file_id: r.fileId ?? null,
    match_key: r.matchKey ?? null,
    match_kind: r.matchKind ?? null,
    matched_entity_type: r.matchedEntityType ?? null,
    matched_entity_id: r.matchedEntityId ?? null,
    status: r.status ?? 'unmatched',
  }))
  const { error } = await supabase.from('import_attachment_matches').insert(payload)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return payload.length
}

/** Create a staging batch for one sheet/module/country. Returns the batch id. */
export async function createBatch(b) {
  const user = await currentUser()
  const row = {
    country: b.country,
    module: b.module,
    file_id: b.fileId ?? null,
    sheet: b.sheet ?? null,
    source_system: b.sourceSystem ?? null,
    header_row_detected: b.headerRowDetected ?? null,
    header_row_confirmed: b.headerRowConfirmed ?? null,
    mapping_profile_id: b.mappingProfileId ?? null,
    date_format: b.dateFormat ?? null,
    timezone: b.timezone ?? null,
    source_currency: b.sourceCurrency ?? null,
    unit_system: b.unitSystem ?? null,
    uploader: user?.id ?? null,
    created_by: user?.id ?? null,
    approval_status: 'draft',
    import_status: 'staged',
  }
  const { data, error } = await supabase.from('import_batches').insert(row).select('id').single()
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data.id
}

export async function saveSheets(batchId, sheets) {
  if (!sheets?.length) return
  const rows = sheets.map((s, i) => ({
    batch_id: batchId,
    sheet_name: s.name,
    sheet_order: s.sheetOrder ?? i,
    header_row: s.headerRow ?? null,
    total_rows: s.rows?.length ?? s.totalRows ?? 0,
    selected: s.selected ?? true,
    source_columns: s.columns ?? [],
    summary: s.summary ?? {},
  }))
  const { error } = await supabase.from('import_batch_sheets').insert(rows)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

/** Bulk-insert staged rows (chunked to stay within request limits). */
// Insert one chunk, self-healing around transient / oversized requests. A big or
// wide file (four JSONB blobs per row) can drop a POST with a bare "Failed to
// fetch" or hit a statement timeout, which used to abort the whole import and
// leave the batch staged with 0 rows. Strategy:
//   1. Retry transient network/timeout failures with jittered backoff.
//   2. If retries are exhausted AND the chunk is still splittable, BISECT it and
//      retry the halves — a smaller request almost always succeeds where a large
//      one was dropped or timed out, so the import shrinks itself instead of
//      failing. Recurses down toward a single row.
//   3. Deterministic DB errors (RLS, constraint, validation) are NOT retried or
//      bisected — they surface immediately with their real message, never the
//      misleading "request too large" guess.
const TRANSIENT_RE = /failed to fetch|network|load failed|timeout|statement timeout|too large|request entity|payload|413|econnreset|connection|fetch failed/i

function isTransient(e) {
  // Read the ORIGINAL error too: a ServiceError carries a sanitised message for
  // display and keeps the driver's own text on `.cause`, which is what names a
  // dropped connection or a timeout.
  return e?.name === 'TypeError' || e?.cause?.name === 'TypeError'
    || TRANSIENT_RE.test(e?.message || '') || TRANSIENT_RE.test(e?.cause?.message || '')
}

async function insertRowChunk(chunk, { attempts = 5, depth = 0 } = {}) {
  for (let a = 1; a <= attempts; a++) {
    try {
      const { error } = await supabase.from('import_rows').insert(chunk)
      if (error) throw new ServiceError(toUserMessage(error), error.code, error)
      return
    } catch (e) {
      // Deterministic server-side rejection — retrying/bisecting can't help.
      if (!isTransient(e)) {
        throw new ServiceError(toUserMessage(e, 'Could not stage the rows.'), e?.code, e)
      }
      if (a < attempts) {
        // Jittered exponential backoff: ~0.3s, 0.9s, 1.8s, 3.0s (+ up to 250ms)
        // so parallel retries don't resynchronise onto the same instant.
        const wait = 300 * a * a + Math.floor(Math.random() * 250)
        await new Promise((res) => setTimeout(res, wait))
        continue
      }
      // Retries exhausted. Split the request in half and let each half retry
      // from scratch — the dominant cause (oversized body / slow chunk) vanishes
      // once the request is small enough. depth guard is a runaway backstop.
      if (chunk.length > 1 && depth < 16) {
        const mid = Math.ceil(chunk.length / 2)
        await insertRowChunk(chunk.slice(0, mid), { attempts, depth: depth + 1 })
        await insertRowChunk(chunk.slice(mid), { attempts, depth: depth + 1 })
        return
      }
      // A single row still cannot be saved after every retry — surface the real
      // cause so it is actionable, not a generic "too large" message.
      throw new ServiceError(
        `Could not save a row after repeated attempts: ${toUserMessage(e, 'the connection dropped')}. `
        + 'The connection looks unstable; check your network and retry from Intake History.',
        e?.code, e,
      )
    }
  }
}

async function verifyStagedRows(batchId, expectedRows) {
  if (!expectedRows) return
  const { count, error } = await supabase.from('import_rows')
    .select('id', { count: 'exact', head: true })
    .eq('batch_id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  if (Number(count || 0) !== expectedRows) {
    throw new ServiceError(
      `${Number(count || 0).toLocaleString('en-US')} of ${expectedRows.toLocaleString('en-US')} expected row(s) are staged. The batch was stopped before commit to prevent missing or duplicated records.`,
      'IMPORT_STAGING_INCOMPLETE',
    )
  }
}

export async function stageRows(batchId, rows, { onProgress } = {}) {
  // Conservative initial request size — small enough to clear gateway limits and
  // finish well inside the statement timeout on the first try. If a chunk still
  // fails transiently, insertRowChunk bisects it further, so these are ceilings,
  // not a reliability cliff.
  const MAX_ROWS = 300          // hard cap per request (byte budget still applies)
  const MAX_BYTES = 800_000     // ~0.8 MB serialized budget per request
  const payload = rows.map((r) => ({
    batch_id: batchId,
    sheet_name: r.sheetName ?? null,
    source_row_no: r.sourceRowNo ?? null,
    raw_source_data: r.raw ?? {},
    mapped_data: r.mapped ?? {},
    transformed_data: r.transformed ?? {},
    custom_data: r.custom ?? {},
    validation_status: r.validationStatus ?? 'pending',
    dup_status: r.dupStatus ?? 'none',
    action: r.action ?? 'insert',
    row_fingerprint: r.fingerprint ?? null,
    // A preview match is only a candidate. The commit RPC re-reads this exact
    // live row and compares every supplied target field before dropping it.
    target_record_id: r.liveRecordId ?? null,
  }))

  // Size-bounded chunking: grow each chunk until it hits the row cap or the byte
  // budget, so no single request body can get large enough to be dropped.
  let i = 0
  while (i < payload.length) {
    let end = i
    let bytes = 0
    while (end < payload.length && (end - i) < MAX_ROWS) {
      const sz = JSON.stringify(payload[end]).length
      if (end > i && bytes + sz > MAX_BYTES) break
      bytes += sz
      end++
    }
    await insertRowChunk(payload.slice(i, end))
    i = end
    // This is the longest phase of a large import by a wide margin. Reporting
    // it is what turns a multi-minute static spinner into something a person
    // can tell apart from a hang.
    onProgress?.(i, payload.length)
  }
  await verifyStagedRows(batchId, payload.length)
}

export async function saveRowIssues(issues) {
  if (!issues?.length) return
  const { error } = await supabase.from('import_row_issues').insert(issues)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

export async function setBatchCounts(batchId, c) {
  const { error } = await supabase.from('import_batches').update({
    total_rows: c.total ?? 0,
    ready_rows: c.ready ?? 0,
    warning_rows: c.warning ?? 0,
    error_rows: c.error ?? 0,
    duplicate_rows: c.duplicate ?? 0,
    conflict_rows: c.conflict ?? 0,
  }).eq('id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

export async function submitForApproval(batchId) {
  const { error } = await supabase.from('import_batches')
    .update({ approval_status: 'pending_approval' }).eq('id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

export async function approveBatch(batchId) {
  const user = await currentUser()
  const { error } = await supabase.from('import_batches')
    .update({ approval_status: 'approved', approver: user?.id ?? null, approved_at: new Date().toISOString() })
    .eq('id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

// Tunable company limits for post-import automation. Overridable via opts.limits
// so thresholds can move to a per-org config table later with no code change.
const AUTOMATION_LIMITS = { TREAD_MIN_MM: 3, PRESSURE_MIN: 90, PRESSURE_LOW_REPEAT: 2 }

/**
 * Value-producing automation (directive §20). After a batch commits, generate
 * org/country-scoped operational alerts + corrective actions from the just-
 * committed rows. Best-effort and idempotent (skips assets already alerted /
 * with an open action); NEVER throws - the commit result stays authoritative.
 *
 * @returns {Promise<{alerts:number, actions:number, skipped:number, error?:string}>}
 */
export async function runPostImportAutomation(batchId, module, opts = {}) {
  const limits = { ...AUTOMATION_LIMITS, ...(opts.limits || {}) }
  try {
    if (module !== 'tyre') return { alerts: 0, actions: 0, skipped: 0 }
    // The batch header, its rows and the signed-in user are independent reads:
    // send them together (one round trip instead of three).
    const [batch, rows, user] = await allInOrder([
      () => getBatch(batchId), () => getBatchRows(batchId, 5000), () => currentUser(),
    ])
    const scopeCountry = batch?.country ?? opts.country ?? null
    // Only act on rows that actually became live records.
    const live = rows
      .filter((r) => r.target_record_id != null && r.dup_status !== 'duplicate')
      .map((r) => r.transformed_data || {})

    // ── Alerts: critical risk or low tread ───────────────────────────────────
    const alertCand = []
    for (const t of live) {
      if (!t.asset_no) continue
      const critical = String(t.risk_level || '').toLowerCase() === 'critical'
      const tread = Number(t.tread_depth)
      const lowTread = Number.isFinite(tread) && tread < limits.TREAD_MIN_MM
      if (!critical && !lowTread) continue
      const bits = [t.serial_no && `serial ${t.serial_no}`, lowTread && `tread ${tread}mm`, critical && 'risk Critical'].filter(Boolean)
      alertCand.push({
        asset_no: t.asset_no, alert_type: 'tyre_risk', severity: critical ? 'critical' : 'high',
        message: `Imported tyre on ${t.asset_no}${bits.length ? ' - ' + bits.join(', ') : ''}.`,
        site: t.site ?? null, country: scopeCountry ?? t.country ?? null,
        resolved: false, is_active: true, created_by: user?.id ?? null,
      })
    }

    // ── Corrective actions: repeated low pressure on one asset ────────────────
    const byAsset = new Map()
    for (const t of live) {
      if (!t.asset_no) continue
      const p = Number(t.pressure_reading)
      if (!(Number.isFinite(p) && p < limits.PRESSURE_MIN)) continue
      const a = byAsset.get(t.asset_no) || { count: 0, site: t.site ?? null, serial: t.serial_no ?? null }
      a.count++
      byAsset.set(t.asset_no, a)
    }
    const actionCand = []
    for (const [asset, a] of byAsset) {
      if (a.count < limits.PRESSURE_LOW_REPEAT) continue
      actionCand.push({
        title: `Repeated low tyre pressure - asset ${asset}`, priority: 'high',
        site: a.site, region: null,
        description: `${a.count} tyres on asset ${asset} imported with pressure below ${limits.PRESSURE_MIN}.`,
        root_cause: 'Under-inflation', asset_no: asset, tyre_serial: a.serial,
        status: 'open', country: scopeCountry, due_date: null, created_by: user?.id ?? null,
      })
    }

    let skipped = 0
    // Idempotency: skip assets already alerted / with an open action (RLS org-scoped).
    if (alertCand.length) {
      const assets = [...new Set(alertCand.map((c) => c.asset_no))]
      let eq = supabase.from('alerts').select('asset_no').eq('alert_type', 'tyre_risk').eq('is_active', true).in('asset_no', assets)
      if (scopeCountry) eq = eq.eq('country', scopeCountry)
      const { data: existing } = await eq
      const seen = new Set((existing || []).map((e) => e.asset_no))
      const fresh = alertCand.filter((c) => !seen.has(c.asset_no))
      skipped += alertCand.length - fresh.length
      alertCand.length = 0; alertCand.push(...fresh)
    }
    if (actionCand.length) {
      const assets = [...new Set(actionCand.map((c) => c.asset_no))]
      let eq = supabase.from('corrective_actions').select('asset_no').eq('status', 'open').in('asset_no', assets)
      if (scopeCountry) eq = eq.eq('country', scopeCountry)
      const { data: existing } = await eq
      const seen = new Set((existing || []).map((e) => e.asset_no))
      const fresh = actionCand.filter((c) => !seen.has(c.asset_no))
      skipped += actionCand.length - fresh.length
      actionCand.length = 0; actionCand.push(...fresh)
    }

    let alerts = 0
    let actions = 0
    if (alertCand.length) {
      const { error } = await supabase.from('alerts').insert(alertCand)
      if (error) console.warn('[automation] alerts insert failed:', error.message)
      else alerts = alertCand.length
    }
    if (actionCand.length) {
      const { error } = await supabase.from('corrective_actions').insert(actionCand)
      if (error) console.warn('[automation] corrective_actions insert failed:', error.message)
      else actions = actionCand.length
    }
    return { alerts, actions, skipped }
  } catch (err) {
    console.warn('[automation] post-import automation failed:', err?.message || err)
    return { alerts: 0, actions: 0, skipped: 0, error: err?.message || String(err) }
  }
}

/** Rows committed per RPC call. Sized so a chunk finishes far inside the 120s
 * statement timeout, letting 50k+ row ERP exports commit reliably. */
export const COMMIT_CHUNK_ROWS = 1000

/**
 * Commit an approved batch into live tables via the secure server RPC.
 * V93: commits in chunks (`p_max_rows`) and loops until the server reports no
 * pending rows remain, so batch size is unbounded. Returns the aggregated
 * totals in the same shape as the old single-shot call, plus `remaining` (0
 * on success). `onProgress` receives the running totals after every chunk.
 */
export async function commitBatch(batchId, { chunkSize = COMMIT_CHUNK_ROWS, onProgress } = {}) {
  const totals = { status: 'committed', inserted: 0, skipped: 0, exact_duplicates: 0, failed: 0, merged: 0, errors: [], remaining: 0, target: null }
  let stalls = 0
  for (;;) {
    const { data, error } = await supabase.rpc('import_commit_batch', {
      p_batch_id: batchId,
      p_max_rows: chunkSize,
    })
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    const d = data || {}
    totals.inserted += d.inserted || 0
    totals.skipped  += d.skipped  || 0
    totals.exact_duplicates += d.exact_duplicates || 0
    totals.failed   += d.failed   || 0
    totals.merged   += d.merged   || 0
    if (Array.isArray(d.errors) && d.errors.length) totals.errors = totals.errors.concat(d.errors).slice(0, 20)
    totals.target = d.target ?? totals.target
    totals.remaining = d.remaining ?? 0
    totals.status = d.status || totals.status
    // Why rows were not even attempted. Without this the page can only say "0",
    // and "everything is already in the system" reads the same as "everything
    // failed on an earlier attempt" - opposite problems with opposite fixes.
    if (d.not_eligible && typeof d.not_eligible === 'object') totals.not_eligible = d.not_eligible
    onProgress?.({ ...totals })
    if (d.status !== 'partial' || !(d.remaining > 0)) {
      const verification = await verifyBatchLanding(batchId)
      totals.verification = verification
      if (Number(verification?.dangling || 0) > 0) {
        throw new ServiceError(
          `${verification.dangling} committed destination record(s) could not be verified in ${verification.target_table}. The batch remains traceable in Import History.`,
          'IMPORT_LANDING_MISMATCH',
        )
      }
      // Make the committed canonical rows visible immediately across active
      // dashboards and detail pages, regardless of which screen initiated it.
      await queryClient.invalidateQueries()
      if (typeof window !== 'undefined') {
        window.dispatchEvent(new CustomEvent('tyrepulse:data-changed', {
          detail: { source: 'import', batchId, target: verification.target_table },
        }))
      }
      return totals
    }
    // Every chunk must make progress (rows become processed or errored).
    const progressed = (d.inserted || 0) + (d.skipped || 0) + (d.failed || 0) + (d.merged || 0)
    stalls = progressed > 0 ? 0 : stalls + 1
    if (stalls >= 3) {
      throw new ServiceError(`Commit stalled with ${d.remaining} row(s) remaining. Re-open the batch from Intake History to retry.`, 'COMMIT_STALLED')
    }
  }
}

export async function verifyBatchLanding(batchId) {
  const { data, error } = await supabase.rpc('import_verify_landing', { p_batch_id: batchId })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  const counters = ['expected_distinct', 'landed_distinct', 'dangling']
  if (!data || typeof data !== 'object' || Array.isArray(data) || data.batch_id !== batchId ||
      data.scope_verified !== true ||
      !['module', 'target_table', 'status'].every(key => typeof data[key] === 'string' && data[key].trim()) ||
      !counters.every(key => Number.isSafeInteger(data[key]) && data[key] >= 0) ||
      data.landed_distinct > data.expected_distinct ||
      data.dangling !== data.expected_distinct - data.landed_distinct ||
      typeof data.verified_at !== 'string' || !Number.isFinite(Date.parse(data.verified_at))) {
    throw new ServiceError('The server did not confirm destination verification. Refresh the batch and retry.', 'IMPORT_VERIFICATION_UNCONFIRMED')
  }
  return data
}

/** Rows enriched per RPC call — smaller than commit chunks because each row
 * does a live-table natural-key lookup. */
export const ENRICH_CHUNK_ROWS = 400

/**
 * Cross-file refresh. For the batch's `action='update'` rows (rows whose natural
 * key exists live but supplied values differ), apply the non-blank supplied
 * values to the matching record. Returns
 * `{ enriched, skipped, no_match }`.
 * V93: pages through the batch by row id (`p_max_rows` + `p_after_id`) so
 * 50k+ row files never hit the DB statement timeout; a fresh call still
 * retries earlier skipped/no-match rows (e.g. after creating missing assets).
 */
export async function enrichBatch(batchId, { chunkSize = ENRICH_CHUNK_ROWS, onProgress } = {}) {
  const totals = { enriched: 0, skipped: 0, no_match: 0 }
  let after = null
  for (;;) {
    const { data, error } = await supabase.rpc('import_enrich_batch', {
      p_batch_id: batchId,
      p_max_rows: chunkSize,
      p_after_id: after,
    })
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    const d = data || {}
    totals.enriched += d.enriched || 0
    totals.skipped  += d.skipped  || 0
    totals.no_match += d.no_match || 0
    onProgress?.({ ...totals })
    if (d.done !== false) return totals
    if (!d.last_id || d.last_id === after) return totals // cursor safety: never loop in place
    after = d.last_id
  }
}

/**
 * Live-table duplicate detection (V47). Returns the set of natural-key strings
 * already present in the module's live table for the caller's organisation. The
 * Data Intake Center uses these to distinguish same-key candidates before the
 * database verifies exact copies or refreshes changed values. The key is built
 * server-side identically to validate.naturalKey().
 *
 * @param {{ module: 'fleet'|'tyre'|'stock', country?: string }} params
 * @returns {Promise<Set<string>>}
 */
/**
 * PAGED, and this one is data integrity rather than cosmetics.
 *
 * `import_existing_keys` returns SETOF text - ONE ROW PER KEY - so PostgREST
 * caps it at 1,000 exactly as it caps a table read. The Data Intake Center gates
 * its live-duplicate check on `liveKeys.has(key)`, so every key that existed but
 * fell outside that first 1,000 was classified as NOT a duplicate and staged as
 * a fresh INSERT. `existingRecords()` cannot rescue it, because that is only
 * consulted inside the same gate.
 *
 * Measured scale using this project's own recorded counts: the tyre module has
 * 8,432 keys, so 7,432 were invisible; the workorder module is global and
 * unbounded at ~89,913. That is the precise mechanism behind the 8,248
 * duplicate expense rows this codebase has already had to delete once, and for
 * work orders it is worse than duplication - `work_order_no` carries a GLOBAL
 * unique constraint, so the batch aborts on 23505 instead.
 *
 * `MAX_IMPORT_KEYS` is a real ceiling rather than Infinity: an import comparing
 * against more than 200k live keys should be doing it server-side, and a silent
 * unbounded read of that size is its own problem. `truncated` is surfaced so the
 * caller can refuse to guess rather than quietly under-detecting duplicates.
 *
 * @param {{ module: 'fleet'|'tyre'|'stock', country?: string }} params
 * @returns {Promise<Set<string>>}
 */
export const MAX_IMPORT_KEYS = 200000

export async function existingKeys({ module, country }) {
  // Identity-paged: the rows ARE the keys, so a page that adds no new key means
  // the set is complete (or the range was ignored) and asking again is pointless.
  const keyOfRow = (r) => {
    const v = typeof r === 'string' ? r : r?.import_existing_keys
    return typeof v === 'string' && v ? v : null
  }
  const { data, error, truncated } = await fetchAllRpcPages(
    (from, to) => supabase.rpc('import_existing_keys', {
      p_module: module,
      p_country: country ?? null,
    }).range(from, to),
    keyOfRow,
    { max: MAX_IMPORT_KEYS },
  )
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  // RPC returns SETOF text → array of strings (rows) or array of { import_existing_keys }.
  const keys = (data || []).map((r) => (typeof r === 'string' ? r : r?.import_existing_keys)).filter(Boolean)
  const set = new Set(keys)
  // An INCOMPLETE key set silently under-detects duplicates, which is the whole
  // bug. Say so on the object rather than letting the caller assume it is whole.
  set.truncated = !!truncated
  return set
}

const LIVE_PROBE_FIELD = {
  fleet: 'asset_no',
  tyre: 'serial_no',
  stock: 'description',
  accident: 'insurance_claim_no',
  inspection: 'asset_no',
  workorder: 'work_order_no',
  warranty: 'serial_number',
  gatepass: 'asset_no',
  supplier: 'supplier_code',
  driver: 'driver_id',
}

function uniqNonBlank(values) {
  return [...new Set(values.map((v) => String(v ?? '').trim()).filter(Boolean))]
}

/**
 * Fetch live records for the keys present in the upload so the wizard can tell
 * an exact repeat file apart from a same-key row carrying new values.
 *
 * @param {{ module:string, country?:string, rows:Array<Record<string,*>> }} params
 * @returns {Promise<Map<string,Record<string,*>>>} naturalKey -> live row
 */
export async function existingRecords({ module, country, rows = [] }) {
  const table = MODULE_TABLES[module]
  const probe = LIVE_PROBE_FIELD[module]
  if (!table || !probe || !rows.length) return new Map()

  const values = uniqNonBlank(rows.map((r) => r?.[probe]))
  if (!values.length) return new Map()

  // Derived fields are available to the preview only and are not guaranteed to
  // exist in the destination table (for example tyre.total_amount). Selecting
  // one makes PostgREST reject the whole lookup and prevents value-level dedup.
  const fieldKeys = (MODULE_FIELDS[module] || []).filter((f) => !f.derived).map((f) => f.key)
  const cols = [...new Set(['id', 'country', probe, ...fieldKeys])].join(',')
  const out = new Map()

  for (let i = 0; i < values.length; i += 200) {
    let q = supabase.from(table).select(cols).in(probe, values.slice(i, i + 200))
    if (country && country !== 'All' && module !== 'workorder') q = q.eq('country', country)
    const { data, error } = await q
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    for (const rec of data || []) {
      const key = naturalKey(rec, module)
      if (key && !out.has(key)) out.set(key, rec)
    }
  }

  return out
}

export async function reverseBatch(batchId) {
  const { data, error } = await supabase.rpc('import_reverse_batch', { p_batch_id: batchId })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

export async function reprocessRow(rowId) {
  const { error } = await supabase.rpc('import_reprocess_row', { p_row_id: rowId })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

// ── Reads ────────────────────────────────────────────────────────────────────
const BATCH_COLS =
  'id,file_id,country,module,sheet,source_system,approval_status,import_status,total_rows,ready_rows,warning_rows,error_rows,duplicate_rows,imported_rows,skipped_rows,created_at,approved_at,completed_at'

export async function listBatches({ country, module, status, limit = 50 } = {}) {
  if (limit == null) {
    const { data, error } = await fetchAllPages((from, to) => {
      // `created_at` is not unique; the id tiebreak keeps a page boundary from
      // dropping or repeating a batch.
      let q = supabase.from('import_batches').select(BATCH_COLS)
        .order('created_at', { ascending: false }).order('id', { ascending: false })
      if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
      if (module) q = q.eq('module', module)
      if (status) q = q.eq('import_status', status)
      return q.range(from, to)
    })
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    return data
  }
  let q = supabase.from('import_batches').select(BATCH_COLS)
    .order('created_at', { ascending: false }).order('id', { ascending: false }).limit(limit)
  if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
  if (module) q = q.eq('module', module)
  if (status) q = q.eq('import_status', status)
  return unwrap(await q)
}

export async function getBatch(id) {
  return unwrap(await supabase.from('import_batches').select(BATCH_COLS).eq('id', id).maybeSingle())
}

export async function getBatchRows(batchId, limit = 500) {
  if (limit == null) {
    const { data, error } = await fetchAllPages((from, to) => supabase.from('import_rows')
      .select('id,source_row_no,validation_status,dup_status,action,transformed_data,target_record_id,processed_at')
      .eq('batch_id', batchId).order('source_row_no').order('id').range(from, to))
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    return data
  }
  return unwrap(
    await supabase.from('import_rows')
      .select('id,source_row_no,validation_status,dup_status,action,transformed_data,target_record_id,processed_at')
      .eq('batch_id', batchId).order('source_row_no').limit(limit),
  )
}

/** Ids per `in (...)` read when resolving file fingerprints. */
export const FILE_FINGERPRINT_CHUNK = 150

/**
 * File identity (name + sha256 of the bytes) for a set of import_files ids, so
 * the history can tell when the SAME file content was uploaded more than once.
 * Chunked so a long history never builds an over-long `in (...)` URL.
 * Throws on a real failure; returns [] only when the table is not provisioned.
 * @param {string[]} fileIds
 * @returns {Promise<Array<{id:string, original_filename:string|null, sha256:string|null, size_bytes:number|null}>>}
 */
export async function listImportFileFingerprints(fileIds = []) {
  const ids = [...new Set((fileIds || []).filter(Boolean))]
  if (!ids.length) return []
  const out = []
  for (let i = 0; i < ids.length; i += FILE_FINGERPRINT_CHUNK) {
    const chunk = ids.slice(i, i + FILE_FINGERPRINT_CHUNK)
    const { data, error } = await supabase.from('import_files')
      .select('id,original_filename,sha256,size_bytes')
      .in('id', chunk)
    if (error) {
      if (isNotProvisioned(error)) return []
      throw new ServiceError(toUserMessage(error), error.code, error)
    }
    out.push(...(data || []))
  }
  return out
}

/**
 * Permanently delete an import batch and (via ON DELETE CASCADE) its staged
 * rows, sheets and attachment matches. Use for abandoned / draft / staged /
 * rejected batches. A COMMITTED batch must be reversed first (reverseBatch) so
 * the live rows it produced are removed too - this guards against orphaning them.
 */
export async function deleteBatch(batchId) {
  const { error } = await supabase.from('import_batches').delete().eq('id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

/**
 * Recently uploaded original files, each tagged with whether it ever became a
 * batch (hasBatch) / was committed (committed) / is an ORPHAN (uploaded but no
 * batch - e.g. an abandoned attempt). Surfaces files that would otherwise be
 * invisible in the batch-centric views.
 */
export async function listFiles({ country, limit = 25 } = {}) {
  let q = supabase.from('import_files')
    .select('id,original_filename,country,mime_type,size_bytes,created_at')
    .order('created_at', { ascending: false }).limit(limit)
  if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
  const files = unwrap(await q)
  if (!files.length) return files
  const ids = files.map((f) => f.id)
  const { data: batches } = await supabase.from('import_batches').select('file_id,import_status').in('file_id', ids)
  const withBatch = new Set((batches || []).map((b) => b.file_id))
  const committed = new Set((batches || []).filter((b) => b.import_status === 'committed').map((b) => b.file_id))
  return files.map((f) => ({ ...f, hasBatch: withBatch.has(f.id), committed: committed.has(f.id), orphan: !withBatch.has(f.id) }))
}

/**
 * Delete an uploaded file record and its stored object. Intended for ORPHAN
 * cleanup (a file with a batch is protected by the FK); the stored object is
 * removed first so no private bytes are left behind.
 */
export async function deleteFile(fileId) {
  const { data: f } = await supabase.from('import_files')
    .select('storage_bucket,storage_path').eq('id', fileId).maybeSingle()
  if (f?.storage_path) {
    await supabase.storage.from(f.storage_bucket || BUCKET).remove([f.storage_path]).catch(() => {})
  }
  const { error } = await supabase.from('import_files').delete().eq('id', fileId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

/** Data Intake batches awaiting an approver's decision (canonical pipeline). */
export async function listForApproval({ country, limit = 100 } = {}) {
  if (limit == null) {
    const { data, error } = await fetchAllPages((from, to) => {
      let q = supabase.from('import_batches').select(BATCH_COLS)
        .eq('approval_status', 'pending_approval')
        .order('created_at', { ascending: false })
      if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
      return q.order('id', { ascending: true }).range(from, to)
    })
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    return data
  }
  let q = supabase.from('import_batches').select(BATCH_COLS)
    .eq('approval_status', 'pending_approval')
    .order('created_at', { ascending: false }).limit(limit)
  if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
  return unwrap(await q)
}

/** Reject a submitted batch without committing it to the live tables. */
export async function rejectBatch(batchId) {
  const user = await currentUser()
  const { error } = await supabase.from('import_batches')
    .update({ approval_status: 'rejected', approver: user?.id ?? null, approved_at: new Date().toISOString() })
    .eq('id', batchId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

export async function getRowIssues(rowId) {
  return unwrap(
    await supabase.from('import_row_issues')
      .select('id,source_field,target_field,severity,issue_code,message,original_value,resolved')
      .eq('row_id', rowId).order('severity'),
  )
}

export async function listProfiles({ module, country } = {}) {
  const { data, error } = await fetchAllPages((from, to) => {
    let q = supabase.from('import_mapping_profiles')
      .select('id,name,module,source_system,country,version,active,last_used_at')
      .eq('active', true).order('last_used_at', { ascending: false, nullsFirst: false }).order('id')
    if (module) q = q.eq('module', module)
    if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
    return q.range(from, to)
  })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

export async function saveProfile(profile, rules = []) {
  const user = await currentUser()
  const { data, error } = await supabase.from('import_mapping_profiles').insert({
    name: profile.name,
    module: profile.module,
    source_system: profile.sourceSystem ?? null,
    country: profile.country ?? null,
    header_fingerprint: profile.headerFingerprint ?? null,
    // The full column list of the file this was built on (V391). Without it we
    // could only ever compare against the columns that happened to be mapped.
    header_columns: Array.isArray(profile.headerColumns) && profile.headerColumns.length
      ? profile.headerColumns : null,
    date_format: profile.dateFormat ?? null,
    source_currency: profile.sourceCurrency ?? null,
    unit_settings: profile.unitSettings ?? {},
    created_by: user?.id ?? null,
  }).select('id').single()
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  if (rules.length) {
    const ruleRows = rules.map((r) => ({
      profile_id: data.id, source_header: r.sourceHeader, target_field: r.target ?? null,
      transform: r.transform ?? {}, alias_rule: r.aliasRule ?? {}, confidence: r.confidence ?? null,
    }))
    const { error: rErr } = await supabase.from('import_mapping_rules').insert(ruleRows)
    if (rErr) throw new ServiceError(toUserMessage(rErr), rErr.code, rErr)
  }
  return data.id
}

/**
 * Exact-format recognition: find the active mapping profile whose header
 * fingerprint matches this upload. When found the wizard applies it
 * automatically - the user's known report formats map with zero clicks.
 */
export async function findProfileByFingerprint({ module, fingerprint }) {
  if (!fingerprint) return null
  let q = supabase.from('import_mapping_profiles')
    .select('id,name,module,country,unit_settings')
    .eq('active', true).eq('header_fingerprint', fingerprint)
    .order('last_used_at', { ascending: false, nullsFirst: false }).limit(1)
  if (module) q = q.eq('module', module)
  const { data, error } = await q.maybeSingle()
  if (error || !data) return null
  const rules = await getProfileRules(data.id).catch(() => [])
  return { ...data, rules }
}

/**
 * Candidate profiles to compare a CHANGED file against, newest use first, each
 * carrying the columns it was built on plus its rules.
 *
 * This is the miss-path sibling of findProfileByFingerprint: the fingerprint
 * did not match, so before falling back to a fresh guess we ask whether this is
 * a file we already know that has simply changed shape. Bounded to a handful -
 * comparing against an old format the user abandoned would only add noise.
 * Best-effort: a failure here must never stop an import, so it returns [].
 */
export async function listProfileCandidates({ module, country, limit = 6 } = {}) {
  let q = supabase.from('import_mapping_profiles')
    .select('id,name,module,country,header_columns,unit_settings,last_used_at')
    .eq('active', true)
    .order('last_used_at', { ascending: false, nullsFirst: false })
    .limit(limit)
  if (module) q = q.eq('module', module)
  if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
  const { data, error } = await q
  if (error || !Array.isArray(data)) return []
  return Promise.all(data.map(async (p) => ({ ...p, rules: await getProfileRules(p.id).catch(() => []) })))
}

/** Mapping rules for a saved profile (source_header → target_field). */
export async function getProfileRules(profileId) {
  return unwrap(
    await supabase.from('import_mapping_rules')
      .select('source_header,target_field,transform,confidence')
      .eq('profile_id', profileId),
  )
}

/** Touch last_used_at when a profile is applied (best-effort, non-blocking). */
export async function touchProfile(profileId) {
  await supabase.from('import_mapping_profiles')
    .update({ last_used_at: new Date().toISOString() }).eq('id', profileId)
}

// ── Data linkage (V87) ────────────────────────────────────────────────────────
/**
 * Cross-table link health: for each business table, how many rows link to a real
 * vehicle by asset_no vs orphaned vs blank, plus the distinct missing assets.
 */
export async function linkAudit() {
  const { data, error } = await supabase.rpc('data_link_audit')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Linkage repair (admin only): create a skeleton vehicle_fleet row for every
 * orphan asset_no found in tyre_records, so tyres/work-orders/inspections link
 * to a real vehicle. Org-scoped, audited. Returns { created }.
 */
export async function linkCreateMissingAssets() {
  const { data, error } = await supabase.rpc('data_link_create_missing_assets')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

// ── Cost control (V88) ────────────────────────────────────────────────────────
/** Fleet budget overview: vehicles, budgets set, total vs actual avg monthly spend. */
export async function costBudgetOverview() {
  const { data, error } = await supabase.rpc('cost_budget_overview')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Admin override: set monthly_tyre_budget for a scope.
 * @param {'all'|'country'|'site'|'asset'} scope
 * @param {string|null} value  country/site/asset value (ignored for 'all')
 * @param {number} amount
 */
export async function costSetMonthlyBudget(scope, value, amount) {
  const { data, error } = await supabase.rpc('cost_set_monthly_budget', { p_scope: scope, p_value: value, p_amount: amount })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/** Admin: set each vehicle's budget to its own actual average monthly spend. */
export async function costApplyActualBudgets() {
  const { data, error } = await supabase.rpc('cost_apply_actual_budgets')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Admin: NULL every tyre cost equal to a suspicious flat value (a
 * default/placeholder, not real market cost) so pages show —/0 instead of a
 * fake number. Audited. Real costs return via re-upload or enrichment.
 */
export async function costClearValue(value) {
  const { data, error } = await supabase.rpc('cost_clear_value', { p_value: value })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Admin: convert existing rows whose cost column held the LINE TOTAL (qty
 * already included, as ERP exports do) into true unit prices
 * (cost_per_tyre := cost / qty), so all qty-aware maths show the file's real
 * totals. Audited. Returns { converted, total_spend }.
 */
/** Per-field data-completeness stats (V92) for the intake scorecard. */
export async function dataCompleteness() {
  const { data, error } = await supabase.rpc('data_completeness')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

export async function costConvertLineTotals() {
  const { data, error } = await supabase.rpc('cost_convert_line_totals')
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Every saved mapping profile for the org (active AND inactive, all modules),
 * newest-used first, with a column-rule count — powers the Saved Mappings
 * manager so users can browse and manage their remembered formats without
 * having to start an upload.
 */
export async function listAllProfiles() {
  const rows = unwrap(
    await supabase.from('import_mapping_profiles')
      .select('id,name,module,source_system,country,active,version,last_used_at,created_at,import_mapping_rules(count)')
      .order('last_used_at', { ascending: false, nullsFirst: false })
      .order('created_at', { ascending: false }),
  )
  return (rows ?? []).map((p) => ({
    ...p,
    rule_count: Array.isArray(p.import_mapping_rules) ? (p.import_mapping_rules[0]?.count ?? 0) : 0,
  }))
}

/** Rename a saved mapping profile. */
export async function renameProfile(profileId, name) {
  const { error } = await supabase.from('import_mapping_profiles')
    .update({ name: String(name).trim() }).eq('id', profileId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

/** Activate / deactivate a saved mapping profile (inactive ones are not auto-suggested). */
export async function setProfileActive(profileId, active) {
  const { error } = await supabase.from('import_mapping_profiles')
    .update({ active: !!active }).eq('id', profileId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

/** Delete a saved mapping profile and its column rules. */
export async function deleteProfile(profileId) {
  // Remove rules first in case the FK is not ON DELETE CASCADE.
  await supabase.from('import_mapping_rules').delete().eq('profile_id', profileId)
  const { error } = await supabase.from('import_mapping_profiles').delete().eq('id', profileId)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

// ── Master-data aliases (directive §9) ───────────────────────────────────────
/** Active raw→canonical aliases for an entity type, country-scoped. */
export async function listAliases({ entityType, country } = {}) {
  const { data, error } = await fetchAllPages((from, to) => {
    let q = supabase.from('import_master_aliases')
      .select('id,entity_type,country,raw_value,canonical_value,canonical_id,active,created_at')
      .eq('active', true).order('raw_value').order('id')
    if (entityType) q = q.eq('entity_type', entityType)
    if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
    return q.range(from, to)
  })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Create or update one alias. Manual upsert (the unique key is on
 * COALESCE(country,'') - a functional index PostgREST can't name for onConflict).
 * organisation_id is set by the table DEFAULT + RLS, never by the client.
 */
export async function saveAlias({ entityType, country, rawValue, canonicalValue, canonicalId } = {}) {
  if (!entityType || !rawValue || !canonicalValue) {
    throw new ServiceError('entityType, rawValue and canonicalValue are required', 'validation')
  }
  const user = await currentUser()
  const norm = normaliseToken(rawValue)
  const scopeCountry = country && country !== 'All' ? country : null
  let sel = supabase.from('import_master_aliases').select('id')
    .eq('entity_type', entityType).eq('raw_value_norm', norm)
  sel = scopeCountry ? sel.eq('country', scopeCountry) : sel.is('country', null)
  const { data: existing } = await sel.maybeSingle()
  const row = {
    entity_type: entityType, country: scopeCountry,
    raw_value: String(rawValue).trim(), raw_value_norm: norm,
    canonical_value: String(canonicalValue).trim(), canonical_id: canonicalId ?? null,
    active: true, created_by: user?.id ?? null,
  }
  if (existing?.id) {
    const { error } = await supabase.from('import_master_aliases')
      .update({ canonical_value: row.canonical_value, canonical_id: row.canonical_id, active: true })
      .eq('id', existing.id)
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    return existing.id
  }
  const { data, error } = await supabase.from('import_master_aliases').insert(row).select('id').single()
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data.id
}

// ── Currency rates (directive §12) ───────────────────────────────────────────
/** Approved (default) or draft FX rates, newest first. */
export async function listCurrencyRates({ baseCurrency, quoteCurrency, approvedOnly = true } = {}) {
  const { data, error } = await fetchAllPages((from, to) => {
    let q = supabase.from('currency_rates')
      .select('id,base_currency,quote_currency,rate,rate_date,source,approved,approved_at,created_at')
      .order('rate_date', { ascending: false }).order('id')
    if (approvedOnly) q = q.eq('approved', true)
    if (baseCurrency) q = q.eq('base_currency', baseCurrency)
    if (quoteCurrency) q = q.eq('quote_currency', quoteCurrency)
    return q.range(from, to)
  })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Preload a { [quoteCurrency]: { rate, rate_date, source } } map of the newest
 * APPROVED rate ≤ today for a base currency - fed into transformRow so currency
 * conversion stays synchronous and only ever uses approved rates.
 */
export async function listApprovedRatesMap({ baseCurrency } = {}) {
  if (!baseCurrency) return {}
  const rows = await listCurrencyRates({ baseCurrency, approvedOnly: true })
  const today = new Date().toISOString().slice(0, 10)
  const map = {}
  for (const r of rows) {
    if (r.rate_date > today) continue
    // rows are date-desc; first seen per quote currency is the newest approved.
    if (!map[r.quote_currency]) map[r.quote_currency] = { rate: Number(r.rate), rate_date: r.rate_date, source: r.source }
  }
  return map
}

/** Insert a draft (unapproved) FX rate. organisation_id set by DB default + RLS. */
export async function saveCurrencyRate({ baseCurrency, quoteCurrency, rate, rateDate, source } = {}) {
  if (!baseCurrency || !quoteCurrency || !(Number(rate) > 0) || !rateDate) {
    throw new ServiceError('baseCurrency, quoteCurrency, a positive rate and rateDate are required', 'validation')
  }
  const user = await currentUser()
  const { data, error } = await supabase.from('currency_rates').insert({
    base_currency: baseCurrency, quote_currency: quoteCurrency, rate: Number(rate),
    rate_date: rateDate, source: source || 'manual', created_by: user?.id ?? null,
  }).select('id').single()
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data.id
}

/** Approve a draft rate (RLS gates this to approved+unlocked users). */
export async function approveCurrencyRate(id) {
  const user = await currentUser()
  const { error } = await supabase.from('currency_rates')
    .update({ approved: true, approved_by: user?.id ?? null, approved_at: new Date().toISOString() })
    .eq('id', id)
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
}

export async function listCustomFields({ module, country } = {}) {
  const { data, error } = await fetchAllPages((from, to) => {
    let q = supabase.from('custom_field_catalog')
      .select('id,module,country,field_name,occurrence_count,example_values,mapping_status,last_seen_at')
      .order('occurrence_count', { ascending: false }).order('id')
    if (module) q = q.eq('module', module)
    if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
    return q.range(from, to)
  })
  if (error) throw new ServiceError(toUserMessage(error), error.code, error)
  return data
}

/**
 * Rich Import Control Dashboard aggregation (directive Section 21). Windowed over
 * the most-recent 1000 org+country-scoped batches; every rate is divide-by-zero
 * guarded and avgApprovalHours is null when no batch has been approved.
 */
export async function importControlStats({ country } = {}) {
  let q = supabase.from('import_batches')
    .select('id,country,module,source_system,approval_status,import_status,total_rows,ready_rows,warning_rows,error_rows,duplicate_rows,conflict_rows,imported_rows,skipped_rows,uploader,created_at,approved_at')
    .order('created_at', { ascending: false }).limit(1000)
  if (country && country !== 'All') q = q.or(`country.eq.${country},country.is.null`)
  const batches = unwrap(await q)

  const bump = (o, k) => { const key = k ?? 'Unassigned'; o[key] = (o[key] || 0) + 1 }
  const s = {
    total: batches.length, byCountry: {}, byModule: {}, bySource: {}, byStatus: {},
    successRate: 0, validationErrorRate: 0, duplicateRate: 0, conflictRate: 0,
    totalRows: 0, errorRows: 0, warningRows: 0, duplicateRows: 0, conflictRows: 0,
    importedRows: 0, skippedRows: 0, failedRows: 0, pendingApproval: 0,
    avgApprovalHours: null, topUploaders: [], latest: [],
  }
  let committed = 0
  let apprMs = 0
  let apprN = 0
  const uploaders = new Map()
  for (const b of batches) {
    bump(s.byCountry, b.country); bump(s.byModule, b.module)
    bump(s.bySource, b.source_system ?? 'Unknown'); bump(s.byStatus, b.import_status)
    if (b.import_status === 'committed') committed++
    if (b.approval_status === 'pending_approval') s.pendingApproval++
    s.totalRows += b.total_rows || 0
    s.errorRows += b.error_rows || 0
    s.warningRows += b.warning_rows || 0
    s.duplicateRows += b.duplicate_rows || 0
    s.conflictRows += b.conflict_rows || 0
    s.importedRows += b.imported_rows || 0
    s.skippedRows += b.skipped_rows || 0
    if (b.approved_at && b.created_at) {
      const ms = new Date(b.approved_at).getTime() - new Date(b.created_at).getTime()
      if (Number.isFinite(ms) && ms >= 0) { apprMs += ms; apprN++ }
    }
    if (b.uploader) uploaders.set(b.uploader, (uploaders.get(b.uploader) || 0) + 1)
  }
  s.failedRows = s.errorRows
  s.successRate = s.total ? Math.round((committed / s.total) * 100) : 0
  s.validationErrorRate = s.totalRows ? Math.round((s.errorRows / s.totalRows) * 100) : 0
  s.duplicateRate = s.totalRows ? Math.round((s.duplicateRows / s.totalRows) * 100) : 0
  s.conflictRate = s.totalRows ? Math.round((s.conflictRows / s.totalRows) * 100) : 0
  s.avgApprovalHours = apprN ? Math.round((apprMs / apprN) / 3600000 * 10) / 10 : null
  s.topUploaders = [...uploaders.entries()]
    .map(([uploader, count]) => ({ uploader, count }))
    .sort((a, b) => b.count - a.count).slice(0, 5)
  s.latest = batches.slice(0, 8).map((b) => ({
    id: b.id, module: b.module, country: b.country, status: b.import_status,
    importedRows: b.imported_rows || 0, totalRows: b.total_rows || 0, createdAt: b.created_at,
  }))
  return s
}

/** Aggregate counts for the import quality dashboard. */
export async function importQualityStats({ country } = {}) {
  const batches = await listBatches({ country, limit: 500 })
  const stat = { total: batches.length, byStatus: {}, byModule: {}, pendingApproval: 0, errorRows: 0, duplicateRows: 0, importedRows: 0 }
  for (const b of batches) {
    stat.byStatus[b.import_status] = (stat.byStatus[b.import_status] || 0) + 1
    stat.byModule[b.module] = (stat.byModule[b.module] || 0) + 1
    if (b.approval_status === 'pending_approval') stat.pendingApproval++
    stat.errorRows += b.error_rows || 0
    stat.duplicateRows += b.duplicate_rows || 0
    stat.importedRows += b.imported_rows || 0
  }
  return stat
}
