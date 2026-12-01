/**
 * Inventory report catalogue (pure).
 *
 * Every export carries a report reference, the filters it was run with and a
 * snapshot timestamp, so a file found weeks later says exactly what it covers.
 * Money columns always sit beside their currency; nothing is blended.
 *
 * A column is [rowKey, englishHeader, headerKey?]; headerKey is only needed
 * when two reports head the same rowKey differently. `values` names, per
 * column, the `inventory.<group>` labels of the stored tokens. Stored values
 * stay English; only what is shown or printed is translated.
 */

export const REPORTS = [
  {
    key: 'register', titleKey: 'inventory.reports.register', source: 'balances', dated: false,
    values: { condition: 'reports.values.condition', ownership: 'reports.values.ownership' },
    columns: [
      ['item_code', 'Item code'], ['description', 'Description'], ['site', 'Site'], ['location_code', 'Location'],
      ['condition', 'Condition'], ['ownership', 'Ownership'], ['qty_on_hand', 'On hand'], ['qty_reserved', 'Reserved'],
      ['avg_unit_cost', 'Average unit cost'], ['currency', 'Currency'],
    ],
  },
  {
    key: 'movements', titleKey: 'inventory.reports.movements', source: 'movements', dated: true,
    values: { movement_type: 'reports.values.movementType', source_doc_type: 'reports.values.sourceDoc' },
    columns: [
      ['posted_at', 'Posted'], ['movement_type', 'Type'], ['item_code', 'Item code'], ['site', 'Site'],
      ['location_code', 'Location'], ['qty_change', 'Quantity change'], ['unit_cost', 'Unit cost'],
      ['value_change', 'Value change'], ['currency', 'Currency'], ['source_doc_type', 'Source document'],
      ['source_doc_id', 'Source reference'], ['reason', 'Reason'],
    ],
  },
  {
    key: 'audits', titleKey: 'inventory.reports.audits', source: 'audits', dated: true,
    values: { audit_type: 'auditTypes', status: 'auditStatus' },
    columns: [
      ['ref', 'Audit reference'], ['audit_type', 'Type'], ['site', 'Site'], ['status', 'Status'],
      ['due_at', 'Due'], ['snapshot_at', 'Snapshot taken'], ['created_at', 'Created'],
    ],
  },
  {
    key: 'discrepancies', titleKey: 'inventory.reports.discrepancies', source: 'discrepancies', dated: true,
    values: { category: 'discCategories', status: 'discStatus' },
    columns: [
      ['audit_ref', 'Audit'], ['item_code', 'Item code'], ['location_code', 'Location'], ['category', 'Category'],
      ['variance_qty', 'Variance quantity'], ['value_impact', 'Value impact'], ['currency', 'Currency'],
      ['status', 'Status'], ['created_at', 'Raised', 'raised_at'],
    ],
  },
  {
    key: 'tyres', titleKey: 'inventory.reports.tyres', source: 'tyreItems', dated: false,
    values: { custody_state: 'custody' },
    columns: [
      ['serial_no', 'Serial'], ['custody_state', 'Custody state'], ['site', 'Site'], ['location_code', 'Location'],
      ['asset_no', 'Asset'], ['position', 'Position'], ['purchase_cost', 'Purchase cost'], ['currency', 'Currency'],
    ],
  },
  {
    key: 'conflicts', titleKey: 'inventory.reports.conflicts', source: 'conflicts', dated: false,
    values: { conflict_type: 'reports.values.conflictType', status: 'reports.values.conflictStatus' },
    columns: [
      ['serial_no', 'Serial'], ['conflict_type', 'Conflict'], ['status', 'Status'], ['detected_at', 'Detected'],
      ['evidence_text', 'Evidence'],
    ],
  },
]

export const reportByKey = (key) => REPORTS.find((r) => r.key === key) || null

const pad = (x) => String(x).padStart(2, '0')

/** INV-REGISTER-202611191430 - stable, sortable, unique to the minute. */
export function makeReportRef(key, now = new Date()) {
  const d = now instanceof Date ? now : new Date(now)
  const stamp = `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}${pad(d.getHours())}${pad(d.getMinutes())}`
  return `INV-${String(key || 'REPORT').toUpperCase()}-${stamp}`
}

/**
 * Download name without extension. Like exportUtils.reportFileName (words and
 * single spaces, no separators) but it keeps letters and digits of any script,
 * so an Arabic or Urdu report name stays in the file name.
 */
export function reportDownloadName(...parts) {
  return parts
    .filter((p) => p != null && String(p).trim() !== '')
    .join(' ')
    .replace(/[^\p{L}\p{M}\p{N} ()]+/gu, ' ')
    .replace(/\s+/g, ' ')
    .trim()
}

/** The translation of `key`, or `fallback` when there is no translator or no entry. */
function text(t, key, fallback, vars) {
  if (!t) return fallback
  const v = t(key, vars)
  return v && v !== key ? v : fallback
}

const TOKEN = /^[A-Za-z0-9_]+$/

/** "createdAfterScrapMark" / "asset_no" -> "Created after scrap mark" / "Asset no". */
function words(key) {
  const w = String(key).replace(/_+/g, ' ').replace(/([a-z0-9])([A-Z])/g, '$1 $2').trim().toLowerCase()
  return w ? w.charAt(0).toUpperCase() + w.slice(1) : String(key)
}

/**
 * Label of a stored token ("in_progress") from `inventory.<group>`. An unknown
 * token reads as its words; anything that is not a token is left untouched.
 */
export function valueLabel(t, group, token) {
  if (typeof token !== 'string' || !TOKEN.test(token)) return token
  return text(t, `inventory.${group}.${token}`, token.replace(/_/g, ' '))
}

/** Column headers of a report, in column order. */
export function reportHeaders(report, t) {
  return (report?.columns || []).map(([key, english, headerKey]) => text(t, `inventory.reports.col.${headerKey || key}`, english))
}

/** "Country: KSA | Site: NHC | From 2026-11-01 to 2026-11-19". Never empty. */
export function describeFilters(f = {}, t, report) {
  const line = (key, english, vars) => text(t, `inventory.reports.filters.${key}`, english, vars)
  const parts = []
  const country = f.country && f.country !== 'All' ? f.country : line('allCountries', 'All countries')
  parts.push(line('country', `Country: ${country}`, { value: country }))
  if (f.site && f.site !== 'all') parts.push(line('site', `Site: ${f.site}`, { value: f.site }))
  if (f.status && f.status !== 'all') {
    const group = report?.values?.status
    const status = group ? valueLabel(t, group, f.status) : f.status
    parts.push(line('status', `Status: ${status}`, { value: status }))
  }
  if (f.from || f.to) {
    const from = f.from || line('start', 'start')
    const to = f.to || line('today', 'today')
    parts.push(line('range', `From ${from} to ${to}`, { from, to }))
  }
  return parts.join(' | ')
}

// ── Evidence as text ─────────────────────────────────────────────────────────

/** Record references: kept for traceability, printed after the readable fields. */
const ID_KEY = /(^id$|_id$|[a-z]Id$)/
const DATE_KEY = /(^at$|_at$|[a-z]At$|_date$|[a-z]Date$)/
/** A full timestamp WITH its zone; the groups keep the seconds and the stored fraction. */
const DATE_TIME = /^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}(?::\d{2}(\.\d+)?)?(?:Z|[+-]\d{2}(?::?\d{2})?)$/
/** Evidence keys whose values are stored tokens, with the group that names them. */
const EVIDENCE_TOKENS = { custody_state: 'custody', operation: 'reports.values.operation' }

const isEmpty = (v) => v === null || v === undefined || v === ''

/**
 * A stored timestamp in local time as "YYYY-MM-DD HH:mm:ss.ffffff +03:00". The
 * seconds, the stored fraction and the offset stay, so the order of two events
 * can still be read. A value that cannot be read is printed as stored.
 */
function localDateTime(v, fraction = '') {
  const d = new Date(v)
  if (Number.isNaN(d.getTime())) return v
  const off = -d.getTimezoneOffset()
  const zone = `${off < 0 ? '-' : '+'}${pad(Math.floor(Math.abs(off) / 60))}:${pad(Math.abs(off) % 60)}`
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}:${pad(d.getSeconds())}${fraction} ${zone}`
}

function scalarText(key, v, t) {
  if (typeof v === 'boolean') return text(t, `inventory.reports.evidence.${v ? 'yes' : 'no'}`, v ? 'Yes' : 'No')
  if (typeof v !== 'string') return String(v)
  if (EVIDENCE_TOKENS[key]) return valueLabel(t, EVIDENCE_TOKENS[key], v)
  const stamp = DATE_KEY.test(key) ? DATE_TIME.exec(v) : null
  return stamp ? localDateTime(v, stamp[1]) : v
}

/**
 * A stored evidence value (object, list or note) as readable text: labelled
 * fields, numbered list entries, no braces. Empty fields are left out, record
 * references follow the readable fields, and free text such as a reason is
 * printed as written.
 */
export function evidenceText(value, t, key = '') {
  if (isEmpty(value)) return ''
  if (Array.isArray(value)) {
    const items = value.map((v) => evidenceText(v, t, key)).filter(Boolean)
    return items.length > 1 ? items.map((s, i) => `(${i + 1}) ${s}`).join('; ') : items[0] || ''
  }
  if (typeof value !== 'object') return scalarText(key, value, t)
  const parts = []
  let nested = false
  const entries = Object.entries(value).sort(([a], [b]) => Number(ID_KEY.test(a)) - Number(ID_KEY.test(b)))
  for (const [k, v] of entries) {
    if (isEmpty(v)) continue
    const body = evidenceText(v, t, k)
    if (!body) continue
    if (typeof v === 'object') nested = true
    parts.push(`${text(t, `inventory.reports.evidence.${k}`, words(k))}: ${body}`)
  }
  // Sections that hold their own lists are separated more strongly than fields.
  return parts.join(nested ? ' | ' : ', ')
}

/** Columns that hold quantities or money. Every other report column is text. */
const NUMBER_COLUMNS = new Set([
  'qty_on_hand', 'qty_reserved', 'avg_unit_cost', 'qty_change', 'unit_cost', 'value_change', 'variance_qty',
  'value_impact', 'purchase_cost',
])

/**
 * Columns and rows for the PDF export. The shared exporter treats any text that
 * contains digits as a number and reprints it (a date becomes "2,026"), except
 * in a column whose key reads as an identifier (the word "no"). Text columns
 * are keyed that way so dates, codes and evidence print as written.
 */
export function pdfTable(report, rows, headers) {
  const source = (report?.columns || []).map(([k]) => k)
  const keys = source.map((k) => (NUMBER_COLUMNS.has(k) ? k : `${k}__no`))
  return {
    columns: keys.map((key, i) => ({ key, header: headers[i] })),
    rows: (rows || []).map((r) => Object.fromEntries(source.map((k, i) => [keys[i], r[k]]))),
  }
}

/** Rows -> plain export rows: translated status values, evidence as readable text. */
export function exportRowsFor(report, rows, t) {
  const keys = (report?.columns || []).map(([k]) => k)
  const blank = text(t, 'inventory.reports.na', 'N/A')
  return (rows || []).map((r) => {
    const o = {}
    for (const k of keys) {
      let v = k === 'evidence_text' ? r.evidence : r[k]
      if (v && typeof v === 'object') v = evidenceText(v, t)
      else if (t && v && report.values?.[k]) v = valueLabel(t, report.values[k], v)
      o[k] = isEmpty(v) ? blank : v
    }
    return o
  })
}
