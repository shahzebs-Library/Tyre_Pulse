/**
 * Vehicle Washing service (V270) - wash_records is the log of every vehicle
 * wash. RLS enforces org isolation (read for any active member; write for
 * Admin/Manager/Director) plus country + site scoping. This layer keeps an
 * explicit least-privilege column list and null-safe country scoping, mirroring
 * pmPrograms.js / gatePasses.js.
 *
 * Before the migration is applied the lister degrades to [] so the page can
 * surface an "apply MIGRATIONS_V270_WASH_MODULE.sql" hint instead of throwing.
 */
import { supabase, unwrap, applyCountry, fetchAllPages, isMissingRelation, isMissingColumn, ServiceError } from './_client'
import { toUserMessage } from '../safeError'
import { validateWashDetails, canonicalWashValue, comparableWashDetails } from '../washDetails'
import { mapSettled, settledValue, chunkArray } from '../concurrency'

// Chunked export reads in flight at once. Each chunk already pages through
// fetchAllPages, so this stays small. Results are replayed in chunk order, so
// rows and the first failure are the same as the one-at-a-time loops.
const EXPORT_CHUNK_CONCURRENCY = 3

export const COLS =
  'id,organisation_id,country,site,area,asset_no,vehicle_type,wash_date,wash_time,' +
  'wash_type,bay,washed_by,water_liters,cost,duration_min,status,odometer_km,notes,photos,' +
  'created_by,created_at,updated_at,wash_details,captured_at,entry_name,entry_username,completed_by,completed_at'

/**
 * Supervisor verification + next wash due
 * (supabase/migrations/20261127182119_wash_supervisor_verification.sql).
 * Read with a fallback to COLS: PostgREST refuses the whole request for an
 * unknown column, so the page keeps working before that migration lands.
 */
export const VERIFICATION_COLS =
  ',verification_status,verified_by,verified_at,verification_note,next_wash_due'

/** Record a supervisor's verification. Server stamps who and when. */
export async function verifyWashRecord(id, note = '') {
  const { data, error } = await supabase.rpc('verify_wash_record', {
    p_id: id,
    p_note: textOrNull(note, 500),
  })
  if (error) throw new ServiceError(toUserMessage(error, 'Could not verify this wash.'), error.code, error)
  return data
}

/** Controlled vocabularies (mirror the DB CHECK constraints). */
export const WASH_TYPES = ['Exterior', 'Interior', 'Full', 'Engine Bay', 'Undercarriage', 'Steam', 'Waterless']
/**
 * The wash types a new wash or plan is logged with. A wash always covers the
 * whole vehicle, so only Exterior (outside) and Full (outside plus the cabin)
 * are offered; they are the only two values the fleet has recorded. The rest
 * of WASH_TYPES stays valid so older records still read, filter and correct.
 * Mirrors kWashFormTypes in the phone app; change both.
 */
export const WASH_FORM_TYPES = ['Exterior', 'Full']
/**
 * Full DB CHECK vocabulary (V534c). 'In Progress' IS a member - the mobile app
 * has always written it, and V534 briefly excluded it, which would have failed
 * every driver's wash save. A status arriving as 'In Progress' is preserved,
 * never quietly promoted to 'Completed': the machine is still in the bay, and
 * rewriting that would report an unfinished wash as work done.
 *
 * Only 'Completed' counts as compliance - see NON_WORK_STATUSES in
 * washAnalytics.js, which mirrors this list. Change both together.
 */
export const WASH_STATUSES = ['Completed', 'In Progress', 'Scheduled', 'Missed', 'Cancelled']
/** The statuses a supervisor picks when logging a wash. Default = first. */
export const WASH_STATUS_CHOICES = ['Completed', 'Missed', 'Cancelled']
/** Fields correct_wash_record accepts. Anything else is ignored by the RPC. */
export const CORRECTABLE_FIELDS = [
  'asset_no', 'vehicle_type', 'site', 'area', 'wash_date', 'wash_time',
  'wash_type', 'bay', 'washed_by', 'status', 'odometer_km', 'notes', 'cost',
]

// Photos live in the PRIVATE `tyre-photos` bucket (module-scoped), matching the
// mobile driver app so a wash's photos resolve identically on both surfaces. We
// store `tp-storage://<bucket>/<path>` refs (never a public URL); the UI resolves
// them to short-lived signed URLs via src/lib/storageRefs.js on display.
const PHOTO_BUCKET = 'tyre-photos'
const PHOTO_MIME_EXT = Object.freeze({
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
  'image/heic': 'heic',
})
const MAX_PHOTO_BYTES = 20 * 1024 * 1024

/**
 * Validate a user-supplied wash image before upload. Returns the canonical
 * extension derived from the (trusted) MIME type, never the raw filename, so a
 * spoofed extension cannot influence the storage path. Throws on invalid input.
 */
export function validateWashPhoto(file) {
  if (!file || typeof file !== 'object') throw new Error('No image file was provided.')
  const ext = PHOTO_MIME_EXT[file.type]
  if (!ext) throw new Error('Only JPEG, PNG, WebP, or HEIC images are allowed.')
  if (Number(file.size) > MAX_PHOTO_BYTES) throw new Error('Image must be 20 MB or smaller.')
  return ext
}

/**
 * Upload one wash photo to the private bucket and return a tp-storage:// ref.
 * Path is collision-resistant: modules/wash/<uid>/<timestamp>_<index>_<rand>.<ext>
 */
export async function uploadWashPhoto(file, index = 0) {
  const ext = validateWashPhoto(file)
  const { data: { user } = {} } = await supabase.auth.getUser()
  const uid = (user?.id || 'anon').slice(0, 8)
  const rand = Math.random().toString(36).slice(2, 6)
  const path = `modules/wash/${uid}/${Date.now()}_${index}_${rand}.${ext}`
  const { error } = await supabase.storage.from(PHOTO_BUCKET).upload(path, file, {
    upsert: false, contentType: file.type || 'image/jpeg', cacheControl: '3600',
  })
  if (error) throw new ServiceError(toUserMessage(error, 'Photo upload failed.'), error.code, error)
  return `tp-storage://${PHOTO_BUCKET}/${path}`
}

/** Coerce a value to a finite number or null (empty string / null / NaN -> null). */
function numOrNull(v) {
  if (v === '' || v == null) return null
  const n = Number(v)
  return Number.isFinite(n) ? n : null
}

/** Trim + slice a text value, or null when empty. */
function textOrNull(v, max = 200) {
  if (v == null) return null
  const s = String(v).trim()
  return s ? s.slice(0, max) : null
}


/**
 * List wash records (newest wash first). All filters optional. Country-scoped
 * (null-safe). Returns [] when the table is missing so the UI prompts for the
 * migration rather than erroring.
 * @param {{country?:string, from?:string, to?:string, site?:string, area?:string,
 *   type?:string, assetNo?:string, status?:string, limit?:number }} [opts]
 */
export async function listWashRecords({
  country, from, to, site, area, type, assetNo, status, limit = Infinity,
} = {}) {
  const pageFn = (cols) => (pFrom, pTo) => {
    let q = supabase.from('wash_records').select(cols)
    q = applyCountry(q, country)
    if (from) q = q.gte('wash_date', String(from).slice(0, 10))
    if (to) q = q.lte('wash_date', String(to).slice(0, 10))
    if (site && site !== 'All') q = q.eq('site', site)
    if (area && area !== 'All') q = q.eq('area', area)
    if (type && type !== 'All') q = q.eq('wash_type', type)
    if (assetNo) q = q.eq('asset_no', assetNo)
    if (status && status !== 'All') q = q.eq('status', status)
    return q
      .order('wash_date', { ascending: false })
      .order('created_at', { ascending: false })
      .order('id', { ascending: false })
      .range(pFrom, pTo)
  }
  try {
    let { data, error, truncated } = await fetchAllPages(pageFn(COLS + VERIFICATION_COLS), { pageSize: 1000, max: limit })
    if (error && isMissingColumn(error)) {
      ({ data, error, truncated } = await fetchAllPages(pageFn(COLS), { pageSize: 1000, max: limit }))
    }
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    if (truncated) throw new Error('Wash history exceeds the reporting limit. Narrow the date range before reporting.')
    return data || []
  } catch (err) {
    if (isMissingRelation(err)) return []
    throw err
  }
}

/**
 * Sanitize a photos value into a bounded array of string refs. Always an array:
 * wash_records.photos is NOT NULL (default '[]'), so "no photos" is [] - a null
 * here was refused by the database with 23502.
 */
function photoArray(v) {
  if (!Array.isArray(v)) return []
  return v.filter((x) => typeof x === 'string' && x.trim() !== '').map((x) => x.trim().slice(0, 500)).slice(0, 12)
}

/**
 * Whitelist + coerce a create/update payload against the wash_records schema.
 * water_liters / cost / duration_min are DELIBERATELY not written (removed per
 * field-feedback); the columns remain in the DB for legacy rows but are never
 * set from the app.
 */
function buildPayload(values = {}) {
  const washType = WASH_TYPES.includes(values.wash_type) ? values.wash_type : null
  const status = WASH_STATUSES.includes(values.status) ? values.status : 'Completed'
  return {
    asset_no: textOrNull(values.asset_no, 120),
    vehicle_type: textOrNull(values.vehicle_type, 120),
    site: textOrNull(values.site, 120),
    area: textOrNull(values.area, 120),
    wash_date: values.wash_date || null,
    wash_time: textOrNull(values.wash_time, 20),
    wash_type: washType,
    bay: textOrNull(values.bay, 60),
    washed_by: textOrNull(values.washed_by, 120),
    status,
    odometer_km: numOrNull(values.odometer_km),
    notes: textOrNull(values.notes, 4000),
    photos: photoArray(values.photos),
    ...(Object.hasOwn(values, 'wash_details') ? { wash_details: validateWashDetails(values.wash_details) } : {}),
    country: values.country ?? null,
  }
}

/** Create a wash record. `asset_no` is required. */
export async function createWashRecord(values = {}) {
  const payload = buildPayload(values)
  payload.captured_at = new Date().toISOString()
  if (values.client_uuid) payload.client_uuid = String(values.client_uuid).slice(0,120)
  if (!payload.asset_no) throw new Error('An asset number is required.')
  if (!payload.wash_date) payload.wash_date = new Date().toISOString().slice(0, 10)
  if (payload.client_uuid) {
    const result = await supabase.from('wash_records').upsert(payload, { onConflict: 'client_uuid', ignoreDuplicates: true }).select(COLS).maybeSingle()
    const created = unwrap(result)
    if (created) return created
    const existing = unwrap(await supabase.from('wash_records').select(COLS).eq('client_uuid', payload.client_uuid).single())
    // wash_details is compared through comparableWashDetails so a stored row
    // that predates the `checklist` key still matches an identical retry.
    const compare = (key, value) => JSON.stringify(
      key === 'wash_details' ? comparableWashDetails(value) : canonicalWashValue(value))
    if (Object.entries(payload).some(([key, value]) =>
      !['client_uuid', 'captured_at'].includes(key) && compare(key, value) !== compare(key, existing[key]))) {
      throw new Error('This wash was already saved with different details. Open its record to correct it.')
    }
    return existing
  }
  return unwrap(await supabase.from('wash_records').insert(payload).select(COLS).single())
}

/** Patch a wash record. Immutable / generated columns are stripped. */
export async function updateWashRecord(id, patch = {}) {
  if (!id) throw new Error('A record id is required.')
  const clean = buildPayload(patch)
  // Only send keys that were actually present in the patch (avoid nulling
  // untouched columns), while keeping the coercion above.
  const out = {}
  for (const k of Object.keys(clean)) {
    if (Object.prototype.hasOwnProperty.call(patch, k) || (k === 'status' && 'status' in patch)) {
      out[k] = clean[k]
    }
  }
  // country is only sent when explicitly provided.
  if (!('country' in patch)) delete out.country
  return unwrap(await supabase.from('wash_records').update(out).eq('id', id).select(COLS).single())
}

/**
 * Schedule a wash for a future date. This is a PLAN, not work done: it is
 * written with status 'Scheduled', and every count in washAnalytics excludes
 * that status so a plan can never be reported as a wash performed.
 */
export async function scheduleWash(values = {}) {
  const payload = buildPayload({ ...values, status: 'Scheduled' })
  if (!payload.asset_no) throw new Error('An asset number is required.')
  if (!payload.wash_date) throw new Error('A date is required to schedule a wash.')
  // A scheduled wash has not happened, so it carries no time of day and no
  // operator - writing either would describe work nobody has done.
  payload.wash_time = null
  payload.washed_by = null
  return unwrap(await supabase.from('wash_records').insert(payload).select(COLS).single())
}

/**
 * Correct a wash record through the V534 RPC. The RPC writes one
 * wash_record_corrections row per genuinely changed field IN THE SAME
 * transaction as the update, so the original value is never lost: a correction
 * is recorded AGAINST the record rather than silently overwriting it.
 *
 * Returns the RPC envelope verbatim - {ok:true, changed:N} or
 * {ok:false, reason:'forbidden'|'not_found'|'no_org'} - so the caller can say
 * what actually happened instead of assuming success.
 *
 * @param {string} id
 * @param {object} patch fields to restate; anything outside the RPC allowlist is ignored
 * @param {string} reason short justification, stored on every correction row
 */
export async function correctWashRecord(id, patch = {}, reason = '') {
  if (!id) throw new Error('A record id is required.')
  const clean = {}
  if (Object.hasOwn(patch, 'wash_details')) clean.wash_details = validateWashDetails(patch.wash_details)
  for (const k of CORRECTABLE_FIELDS) {
    if (!Object.prototype.hasOwnProperty.call(patch, k)) continue
    const v = patch[k]
    clean[k] = v === null || v === undefined ? '' : String(v)
  }
  if (!Object.keys(clean).length) return { ok: true, changed: 0 }
  try {
    const data = await unwrap(await supabase.rpc('correct_wash_record', {
      p_id: id,
      p_patch: clean,
      p_reason: String(reason || '').trim() || null,
    }))
    return data && typeof data === 'object' ? data : { ok: false, reason: 'unavailable' }
  } catch (err) {
    if (isMissingRelation(err)) return { ok: false, reason: 'unavailable' }
    throw err
  }
}

/**
 * The correction history for one wash record, newest first. Degrades to [] when
 * the table is absent so the edit dialog still opens.
 */
export async function listWashCorrections(washId) {
  if (!washId) return []
  try {
    const { data, error } = await supabase
      .from('wash_record_corrections')
      .select('id,wash_id,field,old_value,new_value,reason,corrected_by,corrected_at')
      .eq('wash_id', washId)
      .order('corrected_at', { ascending: false })
      .limit(200)
    if (error) throw new ServiceError(toUserMessage(error), error.code, error)
    return data || []
  } catch (err) {
    if (isMissingRelation(err)) return []
    throw err
  }
}

/** Delete a wash record by id. */
export async function deleteWashRecord(id) {
  if (!id) throw new Error('A record id is required.')
  return unwrap(await supabase.from('wash_records').delete().eq('id', id))
}

/** Distinct non-empty site values from a set of loaded rows (sorted). */
export function distinctSites(rows) {
  return distinctField(rows, 'site')
}

/** Distinct non-empty area values from a set of loaded rows (sorted). */
export function distinctAreas(rows) {
  return distinctField(rows, 'area')
}

function distinctField(rows, key) {
  const set = new Set()
  for (const r of Array.isArray(rows) ? rows : []) {
    const v = r && r[key]
    if (v != null && String(v).trim() !== '') set.add(String(v).trim())
  }
  return [...set].sort((a, b) => a.localeCompare(b))
}

// Fetch current identity only for the selected export vehicles. Existing RLS
// applies, and callers match organisation/country as well as the asset number.
export async function washExportFleet(rows) {
  const assets = [...new Set(rows.map(r => r.asset_no).filter(Boolean))]
  const fleet = []
  const results = await mapSettled(chunkArray(assets, 100), EXPORT_CHUNK_CONCURRENCY, (part) =>
    fetchAllPages((from, to) => supabase.from('vehicle_fleet')
      .select('id,organisation_id,country,asset_no,registration_no,region')
      .in('asset_no', part).order('id').range(from, to)))
  for (const entry of results) {
    const result = settledValue(entry)
    if (result.truncated) throw new Error('Vehicle details could not be loaded completely. Narrow the export filters.')
    fleet.push(...(unwrap(result) || []))
  }
  return fleet
}

export async function enrichWashPeople(rows) {
  const people = new Map()
  const missing = rows.filter(r => r.created_by && !r.entry_name && !r.entry_username)
  // People and corrections are independent reads; both go out together, each
  // chunked with bounded concurrency, and are replayed in the old order.
  const [peopleResults, correctionResults] = await Promise.all([
    mapSettled(chunkArray(missing, 500), EXPORT_CHUNK_CONCURRENCY, (part) =>
      supabase.rpc('wash_entry_people', { p_ids: part.map(r => r.id) })),
    mapSettled(chunkArray(rows, 500), EXPORT_CHUNK_CONCURRENCY, (part) =>
      fetchAllPages((from,to) => supabase.from('wash_record_corrections').select('id,wash_id,corrected_by').in('wash_id',part.map(r=>r.id)).order('id').range(from,to))),
  ])
  for (const entry of peopleResults) {
    const data = unwrap(settledValue(entry))
    for (const p of data || []) people.set(p.id, p)
  }
  const corrected = new Map()
  for (const entry of correctionResults) {
    const result = settledValue(entry)
    if(result.truncated) throw new Error('Correction history could not be loaded completely.')
    for(const c of unwrap(result) || []) corrected.set(c.wash_id,[...new Set([...(corrected.get(c.wash_id) || []),c.corrected_by].filter(Boolean))])
  }
  return rows.map(r => ({ ...r, entry_name: r.entry_name || people.get(r.created_by)?.full_name || null, entry_username: r.entry_username || people.get(r.created_by)?.username || null, corrected_by_ids: corrected.get(r.id) || [] }))
}
