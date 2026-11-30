/**
 * Stock at each location + stock correction requests (pure).
 *
 * The item window shows every stock_records row of one item: site, the store
 * (root location), the bin, the quantity and when it was last counted / moved.
 * Locations are a flat `inventory_locations` table with `parent_id`; the path
 * is walked to the root defensively (missing parent or a cycle stops the walk).
 */

export const CORRECTION_REASONS = ['miscounted', 'found_elsewhere', 'damaged', 'missing', 'wrong_item', 'entry_error', 'other']
export const CORRECTION_STATUSES = ['submitted', 'approved', 'rejected', 'cancelled']
export const PHOTO_BUCKET = 'tyre-photos'

const num = (v) => {
  if (v === null || v === undefined || v === '') return null
  const n = Number(v)
  return Number.isFinite(n) ? n : null
}

/** proposed - current, or null when either side is unknown. */
export function correctionDiff(row) {
  const cur = num(row?.current_qty)
  const pro = num(row?.proposed_qty)
  if (cur === null || pro === null) return null
  return Math.round((pro - cur) * 1000) / 1000
}

/** Tone for a signed difference: up = good, down = bad, none = muted. */
export function diffTone(diff) {
  if (diff === null || diff === undefined) return 'muted'
  if (diff > 0) return 'good'
  if (diff < 0) return 'bad'
  return 'muted'
}

/** A stored photo path (bucket tyre-photos) as a storage reference. */
export function correctionPhotoRefs(photos) {
  const list = Array.isArray(photos) ? photos : []
  return list
    .map((p) => (typeof p === 'string' ? p : p?.path))
    .filter((p) => typeof p === 'string' && p.trim())
    .map((p) => (p.startsWith('tp-storage://') ? p : `tp-storage://${PHOTO_BUCKET}/${p.replace(/^\/+/, '')}`))
}

/** Location chain from root to the location itself: [root, ..., self]. */
export function locationChain(locationId, byId) {
  const chain = []
  const seen = new Set()
  let cur = locationId ? byId.get(locationId) : null
  while (cur && !seen.has(cur.id)) {
    seen.add(cur.id)
    chain.unshift(cur)
    cur = cur.parent_id ? byId.get(cur.parent_id) : null
  }
  return chain
}

const label = (l) => (l ? (l.code && l.name && l.code !== l.name ? `${l.code} ${l.name}` : (l.code || l.name || '')) : '')

/** The newest of the movement timestamps, ISO string or null. */
export function lastMovedAt(rec) {
  let best = null
  for (const v of [rec?.last_receipt_at, rec?.last_issue_at, rec?.updated_at]) {
    if (!v) continue
    const t = new Date(v).getTime()
    if (Number.isFinite(t) && (best === null || t > best)) best = t
  }
  return best === null ? null : new Date(best).toISOString()
}

/**
 * Rows for the "Stock at each location" table, sorted by site then store then
 * bin, with a total. `store` is the root location, `bin` the location itself
 * (blank when the stock sits on the root itself, or has no location at all).
 */
export function buildItemLocationRows(records, locations) {
  const byId = new Map((locations || []).filter((l) => l?.id).map((l) => [l.id, l]))
  const rows = (records || []).map((r) => {
    const chain = locationChain(r.location_id, byId)
    const root = chain[0] || null
    const self = chain[chain.length - 1] || null
    return {
      id: r.id,
      site: r.site || root?.site || '',
      store: label(root),
      bin: self && root && self.id !== root.id ? label(self) : '',
      path: chain.slice(1).map(label).join(' / '),
      locationType: self?.location_type || '',
      locationKnown: !!r.location_id,
      qty: num(r.qty_on_hand ?? r.stock_qty) ?? 0,
      condition: r.condition || '',
      lastCounted: r.last_counted_at || null,
      lastMoved: lastMovedAt(r),
    }
  })
  rows.sort((a, b) => a.site.localeCompare(b.site) || a.store.localeCompare(b.store, 'en', { numeric: true })
    || a.bin.localeCompare(b.bin, 'en', { numeric: true }))
  const total = Math.round(rows.reduce((s, r) => s + r.qty, 0) * 1000) / 1000
  return { rows, total }
}

/** Client filter for the approver list (the RPC filters by item/status only). */
export function filterCorrections(rows, { country, site } = {}) {
  return (rows || []).filter((r) => (!country || country === 'All' || country === 'all' || !r.country || r.country === country)
    && (!site || site === 'all' || r.site === site))
}

/** The approver may act: still waiting, not their own, and holds the right. */
export function canDecideCorrection(row, { canApprove, userId } = {}) {
  if (!canApprove || !row || row.status !== 'submitted') return false
  if (row.mine === true) return false
  if (userId && row.requested_by === userId) return false
  return true
}

/**
 * Readable label of a ledger movement type ("issue" -> "Issue" / "صرف"),
 * from stock.movementTypes. An unknown type falls back to its words, never to
 * a raw dotted key path.
 */
export function movementTypeLabel(t, type) {
  if (!type) return ''
  const key = `stock.movementTypes.${type}`
  const v = typeof t === 'function' ? t(key) : ''
  return v && v !== key ? v : String(type).replace(/_/g, ' ')
}
