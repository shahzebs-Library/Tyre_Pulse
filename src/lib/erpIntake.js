/**
 * ERP report intake engine - pure detection + mapping for the multi-file Data Intake.
 *
 * The customer's ERP (Ramco) exports several report types that all cover the SAME
 * periods and must be MERGED (never flagged as duplicates): the parts/expense grid,
 * the monthly tyre-consumption report, the vehicle-complaints history, and an
 * open-job-card follow-up list. These exports are messy: the header is often on the
 * 3rd row (a title + date-range band sits above it), values carry trailing spaces/
 * tabs, and the last rows are noise (GRAND TOTAL, "Printed By"/employee id, "Applied
 * filters"). This engine detects the report type, locates the real header row, strips
 * the footer noise, and maps each row to its destination table.
 *
 * COST RULE (from the customer): cost is taken ONLY from the parts/expense grid
 * (parts_consumption). Every other report's cost columns are ignored - the mappers
 * here never emit a cost for tyre_records or work_orders; tyre prices are linked from
 * the grid afterwards by job card + asset.
 *
 * @module erpIntake
 */

const norm = (v) => String(v == null ? '' : v).replace(/\s+/g, ' ').trim().toLowerCase()
const clean = (v) => String(v == null ? '' : v).replace(/["\r\n\t]/g, ' ').replace(/&#[0-9]+;/g, ' ').replace(/ {2,}/g, ' ').trim()

const MONTHS = { jan: 1, feb: 2, mar: 3, apr: 4, may: 5, jun: 6, jul: 7, aug: 8, sep: 9, oct: 10, nov: 11, dec: 12 }

/** Parse a Ramco date cell to ISO 'YYYY-MM-DD', or '' when not a date. Handles
 * YYYY-MM-DD, DD-MM-YYYY, DD/MM/YYYY, DD-Mon-YY / DD-Mon-YYYY, a bare 2-digit-year
 * DD-MM-YY (Egypt/KSA exports), and a 5-digit Excel date serial. */
// The ERP writes 1900-01-01 (Excel day 0/1) into a date cell it has no value for.
// It is a blank, not a date: storing it put 42 job cards "completed in 1900".
const isBlankDateSentinel = (iso) => !iso || Number(iso.slice(0, 4)) < 1901

/** A candidate ISO 'YYYY-MM-DD' that is a real calendar day (rejects 2026-13-32,
 *  31 Feb, etc.) - a regex can match a shape that is not a date. */
function isValidIsoDate(iso) {
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(iso || '')
  if (!m) return false
  const y = +m[1]
  const mo = +m[2]
  const d = +m[3]
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return false
  const dt = new Date(Date.UTC(y, mo - 1, d))
  return dt.getUTCFullYear() === y && dt.getUTCMonth() === mo - 1 && dt.getUTCDate() === d
}

// Excel stores a date as the number of days since 1899-12-30 (the base accounts
// for Excel's phantom 1900 leap day). A date cell exported as a raw serial is a
// 5-digit integer; we only accept the business window (~2000-01-01 to 2099-12-31)
// so a 5-digit meter reading that lands in a date column is not read as a date.
const EXCEL_SERIAL_MIN = 36526 // 2000-01-01
const EXCEL_SERIAL_MAX = 73050 // 2099-12-31
function excelSerialToIso(s) {
  const n = Number(s)
  if (!Number.isFinite(n) || n < EXCEL_SERIAL_MIN || n > EXCEL_SERIAL_MAX) return ''
  const dt = new Date(Date.UTC(1899, 11, 30) + n * 86400000)
  return `${dt.getUTCFullYear()}-${String(dt.getUTCMonth() + 1).padStart(2, '0')}-${String(dt.getUTCDate()).padStart(2, '0')}`
}

export function parseDate(v) {
  const st = parseDateStatus(v)
  return st.value == null ? '' : st.value
}

/**
 * parseDate with a reason. Returns { value, unparsed }:
 *   - blank cell          -> { value: null, unparsed: false }   (nothing to read)
 *   - a real date         -> { value: 'YYYY-MM-DD', unparsed: false }
 *   - the ERP 1900 blank  -> { value: null, unparsed: false }   (a deliberate blank)
 *   - non-empty junk      -> { value: null, unparsed: true }    (could not be read)
 * This is THE single source of the intake "N dates could not be read" count;
 * parseDate() is the string-returning wrapper every other caller already uses.
 */
export function parseDateStatus(v) {
  const s = clean(v)
  if (!s) return { value: null, unparsed: false }
  const iso = parseDateRaw(v)
  if (!iso) return { value: null, unparsed: true }
  if (isBlankDateSentinel(iso)) return { value: null, unparsed: false }
  return { value: iso, unparsed: false }
}

function parseDateRaw(v) {
  const s = clean(v)
  if (!s) return ''
  let cand = ''
  let m = s.match(/^(\d{4})-(\d{2})-(\d{2})/)
  if (m) {
    cand = `${m[1]}-${m[2]}-${m[3]}`
  } else if ((m = s.match(/^(\d{1,2})[-/](\d{1,2})[-/](\d{4})/))) {       // DD-MM-YYYY
    cand = `${m[3]}-${String(m[2]).padStart(2, '0')}-${String(m[1]).padStart(2, '0')}`
  } else if ((m = s.match(/^(\d{1,2})[-/]([A-Za-z]{3})[-/](\d{2,4})/))) { // DD-Mon-YY / DD-Mon-YYYY
    const mo = MONTHS[m[2].toLowerCase()]
    if (mo) {
      let y = Number(m[3]); if (y < 100) y += 2000
      cand = `${y}-${String(mo).padStart(2, '0')}-${String(m[1]).padStart(2, '0')}`
    }
  } else if ((m = s.match(/^(\d{1,2})[-/](\d{1,2})[-/](\d{2})(?!\d)/))) { // DD-MM-YY (2-digit year)
    // Century pivot matches Postgres to_date(..., 'YY') and master_parse_date:
    // 00-69 -> 2000s, 70-99 -> 1900s.
    const yy = Number(m[3])
    const y = yy <= 69 ? 2000 + yy : 1900 + yy
    cand = `${y}-${String(m[2]).padStart(2, '0')}-${String(m[1]).padStart(2, '0')}`
  } else if (/^\d{5}$/.test(s)) {                                        // Excel date serial
    cand = excelSerialToIso(s)
  }
  return isValidIsoDate(cand) ? cand : ''
}

/** Parse a date cell AND tally an unreadable (non-empty junk) cell on `acc`.
 *  Returns the ISO string or null - behaviour-identical to `parseDate(raw) || null`
 *  at every call site, plus the side-effect count the result screen reports. */
function dateCell(raw, acc) {
  const st = parseDateStatus(raw)
  if (st.unparsed && acc) acc.unparsed += 1
  return st.value
}

const numStr = (v) => {
  const s = clean(v).replace(/,/g, '')
  return /^-?\d+(\.\d+)?$/.test(s) ? s : ''
}

/** Report types this engine recognises. */
export const REPORT_TYPES = Object.freeze({
  GRID: 'grid',
  MONTHLY_TYRES: 'monthly_tyres',
  COMPLAINTS: 'complaints',
  COMBINED: 'combined',
  RAMCO_JOB_LINES: 'ramco_job_lines',
  OPEN_WO: 'open_wo',
  ASSETS: 'assets',
})

/** Header signatures: a set of tokens that must all be present on the header row.
 * Order matters - the first full match wins, so the more specific COMBINED job-card +
 * tyre export is checked before the plain OPEN_WO follow-up list. */
const SIGNATURES = [
  { type: REPORT_TYPES.GRID, need: ['work order number', 'item description', 'values', 'spare parts'], target: 'parts_consumption' },
  { type: REPORT_TYPES.MONTHLY_TYRES, need: ['tyre position', 'tyre fix date', 'removed km', 'reason'], target: 'tyre_records' },
  // Ramco job-card line export used by the KSA fleet. Keep its abbreviated
  // headers distinct from the legacy combined report so only Tyres-category
  // lines become tyre fitment events.
  { type: REPORT_TYPES.RAMCO_JOB_LINES, need: ['jc no', 'jc in date', 'old serial no', 'serial no', 'tire position', 'categoy'], target: 'work_orders' },
  { type: REPORT_TYPES.COMPLAINTS, need: ['complaints', 'job done description', 'vehicle in date'], target: 'work_orders' },
  // Combined job-card + tyre-change export (one sheet carries the work order AND the
  // tyre fitment columns). Distinctive: a job card, complaints, and a "job card in date".
  { type: REPORT_TYPES.COMBINED, need: ['job card no', 'complaints', 'job card in date'], target: 'work_orders' },
  { type: REPORT_TYPES.OPEN_WO, need: ['job card no', 'j c status', 'no of days jc open'], target: 'open_work_orders' },
  { type: REPORT_TYPES.ASSETS, need: ['asset desc', 'plate no', 'chassis no'], target: 'vehicle_fleet' },
]

/** Map the free-text ERP work category to a canonical work_orders.work_type token. */
function canonWorkType(v) {
  const s = String(v || '').toLowerCase()
  if (s.includes('preventive')) return 'Preventive Maintenance'
  if (s.includes('service')) return 'Service'
  if (s.includes('inspect')) return 'Inspection'
  return 'Repair'
}

/**
 * Find the header row + report type by scanning the first `scan` rows for a known
 * signature. Returns { type, target, headerRow, headerIndex } or null.
 * @param {Array<Array<any>>} aoa @param {{ scan?:number }} [opts]
 */
export function detectReport(aoa = [], { scan = 8 } = {}) {
  const rows = Array.isArray(aoa) ? aoa : []
  for (let i = 0; i < Math.min(scan, rows.length); i += 1) {
    const cells = (rows[i] || []).map(norm)
    const joined = ' ' + cells.join(' | ') + ' '
    for (const sig of SIGNATURES) {
      if (sig.need.every((tok) => joined.includes(tok))) {
        return { type: sig.type, target: sig.target, headerRow: rows[i], headerIndex: i }
      }
    }
  }
  return null
}

/** A row is footer noise: empty, a totals line, a print/employee stamp, or a filter note. */
export function isFooterRow(cells = []) {
  const joined = norm(cells.join(' '))
  if (!joined) return true
  if (/(grand total|sub total|subtotal)/.test(joined)) return true
  if (/(printed by|printed date|printed on|employee (id|code)|applied filters)/.test(joined)) return true
  // a row whose only content is a bare 6+ digit id (an employee code echoed alone)
  const nonEmpty = cells.filter((c) => String(c).trim() !== '')
  if (nonEmpty.length === 1 && /^\d{5,}$/.test(String(nonEmpty[0]).trim())) return true
  return false
}

/** Build a header -> column-index map from the detected header row. */
function indexByToken(headerRow = []) {
  const idx = {}
  headerRow.forEach((h, i) => { const n = norm(h); if (n && !(n in idx)) idx[n] = i })
  const find = (...tokens) => {
    for (const t of tokens) { if (t in idx) return idx[t] }
    // fallback: contains-match
    for (const [k, v] of Object.entries(idx)) { if (tokens.some((t) => k.includes(t))) return v }
    return -1
  }
  return { find }
}

const cellAt = (row, i) => (i >= 0 && row ? clean(row[i]) : '')

/** Full raw row as { header: value } for every non-empty cell - kept in a jsonb column
 * so no field is ever lost and any future report can read it. */
function rawObject(headerRow, row) {
  const out = {}
  ;(headerRow || []).forEach((h, i) => {
    const key = clean(h)
    const val = clean(row ? row[i] : '')
    if (key && val) out[key] = val
  })
  return out
}
const intVal = (v) => { const s = numStr(v); return s ? String(parseInt(s, 10)) : '' }

/** Ensure fitment <= removal on one axis. Some ERP exports swap the fit/remove date or
 * hours (removal earlier than fitment) while km stays forward; swap a reversed pair so
 * tyre life is computed correctly. Values are ISO date strings or numeric strings. */
function orderFitRemove(fit, rem, numeric) {
  if (fit == null || rem == null || fit === '' || rem === '') return [fit, rem]
  const a = numeric ? Number(fit) : fit
  const b = numeric ? Number(rem) : rem
  if (numeric && (!Number.isFinite(a) || !Number.isFinite(b))) return [fit, rem]
  return b < a ? [rem, fit] : [fit, rem]
}

/** Map a monthly tyre-consumption sheet to tyre_records rows. Cost is NOT taken. */
function mapMonthlyTyres(dataRows, headerRow, country, acc) {
  const pd = (raw) => dateCell(raw, acc)
  const h = indexByToken(headerRow)
  const c = {
    job: h.find('job card no.', 'job card no', 'job card'), veh: h.find('veh.no', 'veh no', 'veh no.'),
    vtype: h.find('veh type/category', 'veh type', 'category'), item: h.find('item/tyre', 'item tyre', 'item'),
    pos: h.find('tyre position', 'position'), serial: h.find('tyre no.', 'tyre no'),
    // The source sheets DO carry a brand column; this mapper simply never read
    // it, which is why tyre_records.brand came in blank for everything loaded
    // through the Monthly Tyres path (mapCombined already maps it). Safe when
    // absent: find() returns -1 and cellAt() yields '' -> null, as before.
    brand: h.find('tyre brand', 'tyre_brand', 'brand'),
    fixd: h.find('tyre fix date', 'fix date'), fixkm: h.find('fixed km'), fixhr: h.find('fixed hrs'),
    remd: h.find('tyre removed date', 'removed date'), remkm: h.find('removed km'), remhr: h.find('removed hrs'),
    reason: h.find('reason'), tkm: h.find('total km'), thr: h.find('total hrs'),
  }
  const out = []
  for (const r of dataRows) {
    const serial = cellAt(r, c.serial)
    const asset = cellAt(r, c.veh)
    if (!serial && !asset) continue
    let [issue, removal] = orderFitRemove(pd(cellAt(r, c.fixd)), pd(cellAt(r, c.remd)), false)
    const [fkm, rkm] = orderFitRemove(numStr(cellAt(r, c.fixkm)) || null, numStr(cellAt(r, c.remkm)) || null, true)
    const [fhr, rhr] = orderFitRemove(numStr(cellAt(r, c.fixhr)) || null, numStr(cellAt(r, c.remhr)) || null, true)
    out.push({
      serial_no: serial, asset_no: asset, job_card: cellAt(r, c.job),
      vehicle_type: cellAt(r, c.vtype), size: cellAt(r, c.item),
      brand: cellAt(r, c.brand) || null,
      position: cellAt(r, c.pos), tyre_position: cellAt(r, c.pos),
      issue_date: issue,
      km_at_fitment: fkm, hrs_at_fitment: fhr,
      removal_date: removal,
      km_at_removal: rkm, hrs_at_removal: rhr,
      total_km: numStr(cellAt(r, c.tkm)) || null, total_hrs: numStr(cellAt(r, c.thr)) || null,
      removal_reason: cellAt(r, c.reason) || null,
      status: removal ? 'Removed' : 'Active',
      extra_fields: rawObject(headerRow, r),
      country,
    })
  }
  return out
}

/** Map a vehicle-complaints history sheet to work_orders rows. Cost is NOT taken. */
function mapComplaints(dataRows, headerRow, country, acc) {
  const pd = (raw) => dateCell(raw, acc)
  const h = indexByToken(headerRow)
  const c = {
    veh: h.find('veh no.', 'veh no'), driver: h.find('driver name'), loc: h.find('location'),
    wshop: h.find('workshop location'), jc: h.find('jc no.', 'jc no'), kmhr: h.find('km/hr', 'km hr'),
    comp: h.find('complaints'), qc: h.find('qc remarks'), done: h.find('job done description'),
    indt: h.find('vehicle in date'), outdt: h.find('vehicle out date'), reason: h.find('reason of repair'),
  }
  const out = []
  for (const r of dataRows) {
    const wo = cellAt(r, c.jc)
    const asset = cellAt(r, c.veh)
    if (!wo && !asset) continue
    const outDate = pd(cellAt(r, c.outdt))
    const rawIn = cellAt(r, c.indt)
    const openedAt = pd(rawIn)
    if (!openedAt) {
      // Same rule as the staging pipe (process_stg_complaints, draft
      // 20261117112000): a complaint row with no readable Vehicle In Date is
      // skipped with a row-level reason. It is never given today's date (that
      // would claim the vehicle came in on the day of the upload) and it never
      // aborts the rest of the file.
      const missing = !String(rawIn ?? '').trim()
      if (acc) {
        acc.rejected = acc.rejected || []
        acc.rejected.push({
          work_order_no: wo || null,
          asset_no: asset || null,
          reason: missing ? 'complaint_missing_vehicle_in_date' : 'complaint_unreadable_vehicle_in_date',
          message: missing
            ? 'Vehicle In Date is blank'
            : `Vehicle In Date "${String(rawIn).trim()}" could not be read`,
        })
      }
      continue
    }
    const notes = [cellAt(r, c.done), cellAt(r, c.qc)].filter(Boolean).join(' | ').slice(0, 1500)
    out.push({
      work_order_no: wo || null, asset_no: asset || null,
      work_type: 'Repair', status: outDate ? 'Completed' : 'In Progress',
      priority: 'Medium', vor: 'false',
      description: (cellAt(r, c.comp) || cellAt(r, c.reason) || '').slice(0, 1000),
      notes: notes || null, site: cellAt(r, c.loc) || null, workshop_name: cellAt(r, c.wshop) || null,
      technician_name: cellAt(r, c.driver) || null,
      odometer: numStr(cellAt(r, c.kmhr)) || null,
      opened_at: openedAt,
      completed_at: outDate || null,
      custom_data: { source: 'Vehicle Complaints History', ...rawObject(headerRow, r) },
      country,
    })
  }
  return out
}

/** Map a COMBINED job-card + tyre export. Each row is a job-card line; some rows also
 * carry a tyre change (srno). Returns BOTH the work_orders rows (deduped downstream by
 * work_order_no) and the tyre_records rows. Ramco tyre-category lines stay visible
 * for review even if key fields are missing, and incomplete rows are held before import.
 * Cost is NOT taken from this file. */
function mapCombined(dataRows, headerRow, country, acc, { ramcoJobLines = false, sourceRows = [] } = {}) {
  const pd = (raw) => dateCell(raw, acc)
  const h = indexByToken(headerRow)
  const c = {
    loc: h.find('asset location'), cat: h.find('category', 'categoy'), jtype: h.find('job type', 'type'),
    jc: h.find('job card no', 'jc no'), indt: h.find('job card in date', 'jc in date'), outdt: h.find('job card out date', 'jc out date'),
    assetNumber: h.find('asset number'), asset: h.find('asset no'), km: h.find('kilometer', 'km'), comp: h.find('complaints'),
    qc: h.find('qc_remarks', 'qc remarks'), done: h.find('work_done_desc', 'work done desc'),
    wshop: h.find('workshop location'), jcrem: h.find('jc remarks'),
    pos: h.find('tire_pos', 'tire pos', 'tire position', 'tyre position'), srno: h.find('srno', 'serial no', 'tyre no', 'tire no'), size: h.find('tire_size', 'tire size', 'tyre size'),
    fixd: h.find('fix_date', 'fix date'), fixkm: h.find('fix_km', 'fix km'), fixhm: h.find('fix_hm', 'fix hm'),
    remd: h.find('remove_date', 'remove date'), remkm: h.find('remove_km', 'remove km'),
    remhm: h.find('remove_hm', 'remove hm'), tkm: h.find('total_km', 'total km'), brand: h.find('tyre_brand', 'tyre brand', 'tire brand'),
  }
  const workOrders = []
  const tyres = []
  for (let rowIndex = 0; rowIndex < dataRows.length; rowIndex += 1) {
    const r = dataRows[rowIndex]
    const sourceRow = sourceRows[rowIndex] ?? null
    const wo = cellAt(r, c.jc)
    const asset = ramcoJobLines ? (cellAt(r, c.assetNumber) || cellAt(r, c.asset)) : cellAt(r, c.asset)
    if (wo || asset) {
      const outDate = pd(cellAt(r, c.outdt))
      const openedAt = pd(cellAt(r, c.indt))
      const notes = [cellAt(r, c.done), cellAt(r, c.qc), cellAt(r, c.jcrem)].filter(Boolean).join(' | ').slice(0, 1500)
      workOrders.push({
        work_order_no: wo || null, asset_no: asset || null,
        work_type: canonWorkType(cellAt(r, c.cat) || cellAt(r, c.jtype)),
        status: outDate ? 'Completed' : 'In Progress', priority: 'Medium', vor: 'false',
        description: (cellAt(r, c.comp) || '').slice(0, 1000),
        notes: notes || null, site: cellAt(r, c.loc) || null, workshop_name: cellAt(r, c.wshop) || null,
        odometer: numStr(cellAt(r, c.km)) || null,
        // opened_at is NOT NULL in work_orders with a now() DEFAULT, and a column
        // default does NOT apply when the client sends an explicit null. A single
        // blank date used to abort the entire batch at zero rows with a sanitized
        // message that never mentioned the column. Omitting the key lets the
        // default do its job; the real value is still preserved in custom_data.
        ...(openedAt ? { opened_at: openedAt } : {}),
        completed_at: outDate || null,
        custom_data: { source: 'Combined Job Card + Tyre', ...rawObject(headerRow, r) },
        country,
      })
    }
    const serial = cellAt(r, c.srno)
    const isTyreLine = !ramcoJobLines || norm(cellAt(r, c.cat)) === 'tyres'
    if ((ramcoJobLines && isTyreLine) || (!ramcoJobLines && serial)) {
      const [issue, removal] = ramcoJobLines
        ? [pd(cellAt(r, c.fixd)), pd(cellAt(r, c.remd))]
        : orderFitRemove(pd(cellAt(r, c.fixd)), pd(cellAt(r, c.remd)), false)
      const [fkm, rkm] = ramcoJobLines
        ? [numStr(cellAt(r, c.fixkm)) || null, numStr(cellAt(r, c.remkm)) || null]
        : orderFitRemove(numStr(cellAt(r, c.fixkm)) || null, numStr(cellAt(r, c.remkm)) || null, true)
      const [fhr, rhr] = ramcoJobLines
        ? [numStr(cellAt(r, c.fixhm)) || null, numStr(cellAt(r, c.remhm)) || null]
        : orderFitRemove(numStr(cellAt(r, c.fixhm)) || null, numStr(cellAt(r, c.remhm)) || null, true)
      tyres.push({
        ...(ramcoJobLines ? { source_row: sourceRow, site: cellAt(r, c.loc) || null } : {}),
        serial_no: serial, asset_no: asset, job_card: cellAt(r, c.jc),
        size: cellAt(r, c.size), position: cellAt(r, c.pos), tyre_position: cellAt(r, c.pos),
        brand: cellAt(r, c.brand) || null,
        issue_date: issue,
        km_at_fitment: fkm, hrs_at_fitment: fhr,
        // In this Ramco layout, Remove Date/KM describe Old Serial No. Applying
        // them to the new serial would mark the replacement as already removed and
        // bypass the wheel replacement reconciliation. Keep them in extra_fields.
        removal_date: ramcoJobLines ? null : removal,
        km_at_removal: ramcoJobLines ? null : rkm, hrs_at_removal: ramcoJobLines ? null : rhr,
        total_km: numStr(cellAt(r, c.tkm)) || null,
        status: ramcoJobLines ? 'Active' : removal ? 'Removed' : 'Active',
        extra_fields: ramcoJobLines ? {
          ...rawObject(headerRow, r),
          _ramco_old_serial_no: cellAt(r, h.find('old serial no')),
          _ramco_old_removal_date: removal || '',
          _ramco_old_removal_km: rkm || '',
          _ramco_old_removal_hrs: rhr || '',
        } : rawObject(headerRow, r),
        country,
      })
    }
  }
  return { workOrders, tyres }
}

/** Map an open-job-card follow-up sheet to open_work_orders rows (a replaceable snapshot). */
function mapOpenWo(dataRows, headerRow, country, acc) {
  const pd = (raw) => dateCell(raw, acc)
  const h = indexByToken(headerRow)
  const c = {
    loc: h.find('location'), jtype: h.find('job card type'), jc: h.find('job card no'),
    status: h.find('j c status', 'jc status'), jdate: h.find('job card date'), jtime: h.find('jc open time'),
    atype: h.find('asset type'), asset: h.find('asset no'), days: h.find('no of days jc open'),
    comp: h.find('complaint'),
  }
  const out = []
  for (const r of dataRows) {
    const jc = cellAt(r, c.jc)
    if (!jc) continue
    out.push({
      job_card_no: jc, location: cellAt(r, c.loc) || null, job_card_type: cellAt(r, c.jtype) || null,
      jc_status: cellAt(r, c.status) || null, job_card_date: pd(cellAt(r, c.jdate)),
      open_time: cellAt(r, c.jtime) || null, asset_type: cellAt(r, c.atype) || null,
      asset_no: cellAt(r, c.asset) || null, days_open: numStr(cellAt(r, c.days)) || null,
      complaint: (cellAt(r, c.comp) || '').slice(0, 1000), country,
    })
  }
  return out
}

/** Map an asset master (equipment grid) to vehicle_fleet rows. Only the fleet fields
 * the app uses are taken; ERP finance/insurance/driver-licence extras are ignored. */
function mapAssets(dataRows, headerRow, country, acc) {
  const pd = (raw) => dateCell(raw, acc)
  const h = indexByToken(headerRow)
  const c = {
    asset: h.find('asset no.', 'asset no'), desc: h.find('asset desc.', 'asset desc'),
    plate: h.find('plate no.', 'plate no'), chassis: h.find('chassis no.', 'chassis no'),
    serial: h.find('serial no'), atype: h.find('asset type'), loc: h.find('asset location', 'location'),
    arloc: h.find('arabic location'), status: h.find('asset status', 'status'), shift: h.find('asset shift'),
    km: h.find('km'), brand: h.find('brand'), hour: h.find('hour'),
    dli: h.find('driver issue date'), dle: h.find('driver expiry date'),
    mvi: h.find('mvip issue date'), mve: h.find('mvip expiry date'),
    u1c: h.find('user 1 - code', 'user 1 code'), u1n: h.find('user 1 - name', 'user 1 name'),
    u2c: h.find('user 2 - code', 'user 2 code'), u2n: h.find('user 2 - name', 'user 2 name'),
    itype: h.find('insurance type 1', 'insurance type'), iname: h.find('insurance name'),
    istart: h.find('insurance start date'), iexp: h.find('insurance expire date', 'insurance expiry date'),
    ival: h.find('insurance value'), ocno: h.find('operating card no.', 'operating card no'),
    oci: h.find('operating card issue date'), oce: h.find('operating card expiry date'),
    myear: h.find('model year'), ulife: h.find('useful life'), ostart: h.find('operation start date'),
    pval: h.find('purchase value'), nbv: h.find('net book value'), dep: h.find('monthly depreciation value'),
    fano: h.find('fa asset number'), remarks: h.find('remarks'),
  }
  const out = []
  for (const r of dataRows) {
    const asset = cellAt(r, c.asset)
    if (!asset) continue
    out.push({
      asset_no: asset,
      model: cellAt(r, c.desc) || null, make: cellAt(r, c.brand) || null,
      registration_no: cellAt(r, c.plate) || null, chassis_no: cellAt(r, c.chassis) || null,
      serial_no: cellAt(r, c.serial) || null, vehicle_type: cellAt(r, c.atype) || null,
      site: cellAt(r, c.loc) || null, arabic_location: cellAt(r, c.arloc) || null,
      status: cellAt(r, c.status) || null, asset_shift: cellAt(r, c.shift) || null,
      current_km: numStr(cellAt(r, c.km)) || null, current_hours: numStr(cellAt(r, c.hour)) || null,
      driver_licence_issue: pd(cellAt(r, c.dli)), driver_licence_expiry: pd(cellAt(r, c.dle)),
      mvip_issue: pd(cellAt(r, c.mvi)), mvip_expiry: pd(cellAt(r, c.mve)),
      user1_code: cellAt(r, c.u1c) || null, user1_name: cellAt(r, c.u1n) || null,
      user2_code: cellAt(r, c.u2c) || null, user2_name: cellAt(r, c.u2n) || null,
      insurance_type: cellAt(r, c.itype) || null, insurance_name: cellAt(r, c.iname) || null,
      insurance_start: pd(cellAt(r, c.istart)), insurance_expiry: pd(cellAt(r, c.iexp)),
      insurance_value: numStr(cellAt(r, c.ival)) || null,
      operating_card_no: cellAt(r, c.ocno) || null, operating_card_issue: pd(cellAt(r, c.oci)),
      operating_card_expiry: pd(cellAt(r, c.oce)),
      model_year: intVal(cellAt(r, c.myear)) || null, useful_life: cellAt(r, c.ulife) || null,
      operation_start_date: pd(cellAt(r, c.ostart)),
      purchase_value: numStr(cellAt(r, c.pval)) || null, net_book_value: numStr(cellAt(r, c.nbv)) || null,
      monthly_depreciation: numStr(cellAt(r, c.dep)) || null, fa_asset_number: cellAt(r, c.fano) || null,
      asset_remarks: cellAt(r, c.remarks) || null,
      asset_extra: rawObject(headerRow, r),
      country,
    })
  }
  return out
}

/**
 * Full intake: detect the report, drop the pre-header band + footer noise, and map
 * every data row to its destination table. Returns null when no type is recognised.
 * @param {Array<Array<any>>} aoa
 * @param {{ country?:string }} [opts]
 * @returns {{ type:string, target:string, rows:Array<Object>, dropped:number }|null}
 */
export function intakeSheet(aoa = [], { country = 'KSA' } = {}) {
  const det = detectReport(aoa)
  if (!det) return null
  const body = aoa.slice(det.headerIndex + 1)
  const kept = []
  const keptSourceRows = []
  let blankRows = 0
  let footerRows = 0
  for (let bodyIndex = 0; bodyIndex < body.length; bodyIndex += 1) {
    const r = body[bodyIndex]
    const sourceRow = det.headerIndex + 2 + bodyIndex
    if (!r || r.every((c) => c == null || String(c).trim() === '')) { blankRows += 1; continue }
    if (isFooterRow(r)) { footerRows += 1; continue }
    kept.push(r)
    keptSourceRows.push(sourceRow)
  }
  let rows = []
  let tyreRows = [] // combined export: tyre_records rows carried alongside the work orders
  // Tally date cells that carried content but could not be read, so the result
  // screen can say "N dates could not be read" instead of silently dropping them.
  const dateStats = { unparsed: 0, rejected: [] }
  if (det.type === REPORT_TYPES.MONTHLY_TYRES) rows = mapMonthlyTyres(kept, det.headerRow, country, dateStats)
  else if (det.type === REPORT_TYPES.COMPLAINTS) rows = mapComplaints(kept, det.headerRow, country, dateStats)
  else if (det.type === REPORT_TYPES.COMBINED || det.type === REPORT_TYPES.RAMCO_JOB_LINES) {
    const combined = mapCombined(kept, det.headerRow, country, dateStats, { ramcoJobLines: det.type === REPORT_TYPES.RAMCO_JOB_LINES, sourceRows: keptSourceRows })
    rows = combined.workOrders
    tyreRows = combined.tyres
  } else if (det.type === REPORT_TYPES.OPEN_WO) rows = mapOpenWo(kept, det.headerRow, country, dateStats)
  else if (det.type === REPORT_TYPES.ASSETS) rows = mapAssets(kept, det.headerRow, country, dateStats)
  // GRID rows are handled by the parts-expense engine (cost source) - the importer
  // routes type === 'grid' there; intakeSheet returns the detection so the caller knows.
  // FULL ROW ACCOUNTING so nothing is ever silently lost:
  //   read (content rows) = mapped (rows.length) + noKey (had content but no identifier)
  //                         + rejectedRows (keyed, but skipped with a row-level reason)
  //   total file body     = read + footerRows + blankRows
  const read = kept.length
  const rejectedRows = dateStats.rejected
  const noKey = Math.max(0, read - rows.length - rejectedRows.length)
  const dropped = footerRows + blankRows // back-compat (footer/blank only)
  return {
    type: det.type, target: det.target, rows, tyreRows, dropped, read, footerRows, blankRows, noKey,
    unparsedDates: dateStats.unparsed, rejectedRows,
  }
}
