/**
 * handoverChecklist - the ONE shared vocabulary of a full vehicle handover.
 *
 * Pure (no Supabase, no React). The web wizard (src/pages/VehicleHandover.jsx),
 * the PDF (src/lib/vehicleHandoverPdf.js), the register analytics and the
 * service all read from here, and the Flutter app mirrors these KEYS exactly
 * (the keys are what is stored in handover_reports; the labels are English
 * fallbacks, the screens translate them through the `handover` namespace).
 *
 * Server contract: supabase/migrations/20261128150000_handover_full.sql
 *   handover_type  shift_change | reassignment | to_workshop | from_workshop |
 *                  site_transfer | yard_in | yard_out  (legacy checkout | checkin)
 *   shift          day | night
 *   checklist      [{ key, item, result: ok|defect|na, note, photo }]
 *   equipment      [{ key, item, present: true|false, count, expiry }]
 *   documents      [{ key, item, present: true|false }]
 *   defects        [{ key, item, note, photo, source }]   (from the checklist)
 *   fit_to_drive   true | false
 *   receiver_decision pending | accepted | accepted_with_notes | refused
 */

// ── Handover types ──────────────────────────────────────────────────────────
// driverParty: which signing party the driver picked in the wizard is.
//   'receiving' = the picked driver takes the vehicle (from_* is the other party)
//   'handing'   = the picked driver gives the vehicle back (to_* is the other party)
export const HANDOVER_TYPES = Object.freeze([
  { key: 'shift_change', label: 'Shift change', sub: 'Day and night driver on the same vehicle', driverParty: 'receiving', handing: 'Outgoing driver', receiving: 'Incoming driver', needsShift: true, acceptRequired: true },
  { key: 'reassignment', label: 'Reassignment', sub: 'The vehicle moves to a new driver for good', driverParty: 'receiving', handing: 'Previous driver', receiving: 'New driver', acceptRequired: true },
  { key: 'to_workshop', label: 'To workshop', sub: 'Driver leaves the vehicle at the workshop', driverParty: 'handing', handing: 'Driver', receiving: 'Workshop receiver', acceptRequired: false },
  { key: 'from_workshop', label: 'From workshop', sub: 'Vehicle returns to a driver after repair', driverParty: 'receiving', handing: 'Workshop', receiving: 'Driver', acceptRequired: true },
  { key: 'site_transfer', label: 'Site transfer', sub: 'Vehicle moves from one site to another', driverParty: 'receiving', handing: 'Sending site', receiving: 'Receiving driver', needsToSite: true, acceptRequired: false },
  { key: 'yard_in', label: 'Yard in', sub: 'Driver parks the vehicle in the yard or pool', driverParty: 'handing', handing: 'Driver', receiving: 'Yard keeper', acceptRequired: false },
  { key: 'yard_out', label: 'Yard out', sub: 'Vehicle leaves the yard to a driver', driverParty: 'receiving', handing: 'Yard keeper', receiving: 'Driver', acceptRequired: true },
  { key: 'checkout', label: 'Check-out', sub: 'Vehicle is handed to a driver', driverParty: 'receiving', handing: 'Handed over by', receiving: 'Driver', legacy: true, acceptRequired: false },
  { key: 'checkin', label: 'Check-in', sub: 'Vehicle is returned by a driver', driverParty: 'handing', handing: 'Driver', receiving: 'Received by', legacy: true, acceptRequired: false },
])
export const HANDOVER_TYPE_KEYS = Object.freeze(HANDOVER_TYPES.map((t) => t.key))
/** The types the wizard offers for a NEW handover (legacy ones are read only). */
export const NEW_HANDOVER_TYPES = Object.freeze(HANDOVER_TYPES.filter((t) => !t.legacy))
export const HANDOVER_TYPE_LABEL = Object.freeze(Object.fromEntries(HANDOVER_TYPES.map((t) => [t.key, t.label])))
export const DEFAULT_HANDOVER_TYPE = 'shift_change'

export function handoverTypeMeta(key) {
  return HANDOVER_TYPES.find((t) => t.key === key) || null
}

/** True when the driver picked in the wizard is the one RECEIVING the vehicle. */
export function driverReceives(type) {
  return (handoverTypeMeta(type)?.driverParty || 'receiving') === 'receiving'
}

/**
 * The type a database without the full-handover update accepts (its CHECK only
 * allows checkout / checkin): the driver taking the vehicle is a check-out.
 */
/**
 * Which way the vehicle moved for reporting: 'checkout' (a driver takes it),
 * 'checkin' (a driver leaves it), or null for an unknown or blank type, which
 * is counted in neither direction.
 */
export function handoverDirection(type) {
  if (!handoverTypeMeta(type)) return null
  return legacyTypeFor(type)
}

export function legacyTypeFor(type) {
  if (type === 'checkout' || type === 'checkin') return type
  return driverReceives(type) ? 'checkout' : 'checkin'
}

/**
 * Who signs a handover of this type, in order. Both parties sign on the
 * handover; the supervisor rung (decide_handover_approval) follows for every
 * type, and the receiver also accepts or refuses when acceptRequired.
 */
export function signersFor(type) {
  const m = handoverTypeMeta(type) || handoverTypeMeta(DEFAULT_HANDOVER_TYPE)
  return { handing: m.handing, receiving: m.receiving, supervisor: true, receiverAccepts: !!m.acceptRequired }
}

export const SHIFTS = Object.freeze([
  { key: 'day', label: 'Day shift' },
  { key: 'night', label: 'Night shift' },
])
const SHIFT_KEYS = new Set(SHIFTS.map((s) => s.key))

// ── Vehicle class ───────────────────────────────────────────────────────────
export const VEHICLE_CLASSES = Object.freeze(['general', 'mixer', 'pump'])

/** Class from the fleet register's vehicle type, then the asset number prefix. */
export function vehicleClassFor(vehicleType, assetNo = '') {
  const t = String(vehicleType || '').toUpperCase()
  if (/MIXER|TR-MIXER|TRANSIT\s*MIX/.test(t)) return 'mixer'
  if (/PUMP|SPIDER|BOOM|LINE\s*PUMP/.test(t)) return 'pump'
  const a = String(assetNo || '').trim().toUpperCase()
  if (/^TM\d/.test(a) || /^TM[-\s]/.test(a)) return 'mixer'
  if (/^MP\d/.test(a) || /^MP[-\s]/.test(a)) return 'pump'
  return 'general'
}

// ── Walk-around checklist ───────────────────────────────────────────────────
export const COMMON_CHECKS = Object.freeze([
  { key: 'tyres_wheel_nuts', label: 'Tyres and wheel nuts' },
  { key: 'lights_indicators', label: 'Lights and indicators' },
  { key: 'mirrors', label: 'Mirrors' },
  { key: 'glass_wipers', label: 'Glass and wipers' },
  { key: 'brakes_air', label: 'Brakes and air leaks' },
  { key: 'fluids_leaks', label: 'Fluids and leaks' },
  { key: 'horn', label: 'Horn' },
  { key: 'seat_belt', label: 'Seat belt' },
  { key: 'exhaust_smoke', label: 'Exhaust smoke' },
  { key: 'body_load', label: 'Body and load' },
])
export const MIXER_CHECKS = Object.freeze([
  { key: 'drum', label: 'Drum' },
  { key: 'chute_pins', label: 'Chute and pins' },
  { key: 'travel_latch', label: 'Travel latch' },
  { key: 'water_tank_pump', label: 'Water tank and pump' },
  { key: 'hydraulics_pto', label: 'Hydraulics and PTO' },
])
export const PUMP_CHECKS = Object.freeze([
  { key: 'boom', label: 'Boom' },
  { key: 'outriggers', label: 'Outriggers' },
  { key: 'hoses_clamps', label: 'Hoses and clamps' },
  { key: 'remote', label: 'Remote control' },
])
export const CHECK_RESULTS = Object.freeze([
  { key: 'ok', label: 'OK' },
  { key: 'defect', label: 'Defect' },
  { key: 'na', label: 'Not applicable' },
])
const RESULT_KEYS = new Set(CHECK_RESULTS.map((r) => r.key))

/** Checklist definitions for a vehicle class, common items first. */
export function checklistFor(vehicleClass) {
  if (vehicleClass === 'mixer') return [...COMMON_CHECKS, ...MIXER_CHECKS]
  if (vehicleClass === 'pump') return [...COMMON_CHECKS, ...PUMP_CHECKS]
  return [...COMMON_CHECKS]
}

const ALL_CHECKS = [...COMMON_CHECKS, ...MIXER_CHECKS, ...PUMP_CHECKS]
const checkLabel = (key) => ALL_CHECKS.find((c) => c.key === key)?.label || String(key || '')

/** A blank checklist for a class (nothing answered yet). */
export function emptyChecklist(vehicleClass) {
  return checklistFor(vehicleClass).map((c) => ({ key: c.key, item: c.label, result: '', note: '', photo: '' }))
}

/**
 * Reconcile a checklist with a class: keeps answers for items that still apply,
 * adds the class's missing items blank, drops items the class does not have.
 */
export function syncChecklist(current = [], vehicleClass) {
  const byKey = new Map((Array.isArray(current) ? current : []).map((c) => [c?.key, c]))
  return checklistFor(vehicleClass).map((c) => {
    const had = byKey.get(c.key)
    return had ? { ...had, item: c.label } : { key: c.key, item: c.label, result: '', note: '', photo: '' }
  })
}

// ── Equipment and documents ─────────────────────────────────────────────────
export const EQUIPMENT = Object.freeze([
  { key: 'fire_extinguisher', label: 'Fire extinguisher', hasExpiry: true },
  { key: 'first_aid_kit', label: 'First aid kit' },
  { key: 'warning_triangle', label: 'Warning triangle' },
  { key: 'jack', label: 'Jack' },
  { key: 'spare_tyre', label: 'Spare tyre' },
  { key: 'wheel_spanner', label: 'Wheel spanner' },
  { key: 'keys', label: 'Keys', counted: true },
  { key: 'fuel_card', label: 'Fuel card' },
  { key: 'radio_tablet', label: 'Radio or tablet' },
])
export const DOCUMENTS = Object.freeze([
  { key: 'registration', label: 'Registration (Istimara)' },
  { key: 'insurance', label: 'Insurance' },
  { key: 'operating_card', label: 'Operating card' },
  { key: 'driver_card', label: 'Driver card' },
])

export function emptyEquipment() {
  return EQUIPMENT.map((e) => ({ key: e.key, item: e.label, present: null, count: e.counted ? '' : null, expiry: e.hasExpiry ? '' : null }))
}
export function emptyDocuments() {
  return DOCUMENTS.map((d) => ({ key: d.key, item: d.label, present: null }))
}
export const equipmentMeta = (key) => EQUIPMENT.find((e) => e.key === key) || null

// ── Receiver decision ───────────────────────────────────────────────────────
export const RECEIVER_DECISIONS = Object.freeze([
  { key: 'pending', label: 'Waiting for acceptance', tone: 'warn' },
  { key: 'accepted', label: 'Accepted', tone: 'good' },
  { key: 'accepted_with_notes', label: 'Accepted with notes', tone: 'warn' },
  { key: 'refused', label: 'Refused', tone: 'bad' },
])
export const RECEIVER_DECISION_LABEL = Object.freeze(Object.fromEntries(RECEIVER_DECISIONS.map((d) => [d.key, d.label])))
export const decisionMeta = (key) => RECEIVER_DECISIONS.find((d) => d.key === key) || null

/** True when the row carries the full-handover columns (migration applied). */
export function hasFullHandoverColumns(row) {
  return !!row && Object.prototype.hasOwnProperty.call(row, 'receiver_decision')
}

// ── Helpers ─────────────────────────────────────────────────────────────────
const blank = (v) => v == null || String(v).trim() === ''
const finite = (v) => {
  if (blank(v)) return null
  const n = Number(String(v).replace(/,/g, '').trim())
  return Number.isFinite(n) ? n : null
}

/** Defects raised on the checklist, in the shape the server alerts read. */
export function defectsFromChecklist(checklist = []) {
  return (Array.isArray(checklist) ? checklist : [])
    .filter((c) => c && c.result === 'defect')
    .map((c) => ({ key: c.key, item: c.item || checkLabel(c.key), note: String(c.note || '').trim() || null, photo: String(c.photo || '').trim() || null, source: 'checklist' }))
}

/** True when an expiry date (YYYY-MM-DD) is before `now`. */
export function isExpired(expiry, now = new Date()) {
  if (blank(expiry)) return false
  const d = new Date(`${String(expiry).slice(0, 10)}T23:59:59`)
  if (Number.isNaN(d.getTime())) return false
  return d.getTime() < (now instanceof Date ? now.getTime() : new Date(now).getTime())
}

/** Checklist counts for the review and the register. */
export function checklistSummary(checklist = []) {
  const list = Array.isArray(checklist) ? checklist : []
  const out = { total: list.length, ok: 0, defect: 0, na: 0, unanswered: 0 }
  for (const c of list) {
    if (c?.result === 'ok') out.ok += 1
    else if (c?.result === 'defect') out.defect += 1
    else if (c?.result === 'na') out.na += 1
    else out.unanswered += 1
  }
  return out
}

/** Missing equipment items (present === false) and an expired extinguisher. */
export function equipmentIssues(equipment = [], now = new Date()) {
  const missing = []
  const expired = []
  for (const e of Array.isArray(equipment) ? equipment : []) {
    if (!e) continue
    if (e.present === false) missing.push(e.item || e.key)
    if (e.present !== false && e.expiry && isExpired(e.expiry, now)) expired.push(e.item || e.key)
  }
  return { missing, expired }
}

/**
 * Open issues from a previous handover (get_vehicle_open_handover_issues, or
 * the latest loaded row). Returns null when there is nothing to review.
 */
export function openIssuesFrom(prev) {
  if (!prev || typeof prev !== 'object' || (!prev.handover_id && !prev.id)) return null
  const defects = Array.isArray(prev.defects) ? prev.defects.filter(Boolean) : []
  const damages = Array.isArray(prev.damages) ? prev.damages.filter(Boolean) : []
  const missingEquipment = Array.isArray(prev.equipment) ? prev.equipment.filter((e) => e && e.present === false).map((e) => e.item || e.key) : []
  const unfit = prev.fit_to_drive === false
  const notes = blank(prev.notes) ? '' : String(prev.notes).trim()
  return {
    handoverId: prev.handover_id || prev.id,
    documentNo: prev.document_no || null,
    at: prev.handover_at || null,
    fromDriver: prev.from_driver || null,
    toDriver: prev.to_driver || null,
    shift: prev.shift || null,
    defects,
    damages,
    missingEquipment,
    unfit,
    notes,
    hasIssues: defects.length > 0 || damages.length > 0 || missingEquipment.length > 0 || unfit,
  }
}

// ── Validation (plain English, one list per wizard step) ────────────────────
export function validateHandoverDetails(form = {}) {
  const errs = []
  const meta = handoverTypeMeta(form.handover_type)
  if (!meta) errs.push('Choose a handover type.')
  if (meta?.needsShift && !SHIFT_KEYS.has(form.shift)) errs.push('Choose the shift for a shift change.')
  if (meta?.needsToSite && blank(form.to_site)) errs.push('Enter the site the vehicle is moving to.')
  if (meta?.needsToSite && !blank(form.to_site) && !blank(form.site) && String(form.to_site).trim().toUpperCase() === String(form.site).trim().toUpperCase()) {
    errs.push('The site the vehicle moves to must be different from its current site.')
  }
  return errs
}

export function validateMeters(form = {}, prev = {}) {
  const errs = []
  const check = (raw, label) => {
    if (blank(raw)) return null
    const n = finite(raw)
    if (n == null) { errs.push(`${label} must be a number.`); return null }
    if (n < 0) { errs.push(`${label} cannot be negative.`); return null }
    return n
  }
  const odo = check(form.odometer_km, 'Current odometer')
  if (odo != null && prev.prevOdometer != null && odo < prev.prevOdometer) {
    errs.push(`Current odometer cannot be lower than the previous reading (${prev.prevOdometer.toLocaleString('en-US')} km).`)
  }
  const fuel = check(form.fuel_level_pct, 'Fuel level')
  if (fuel != null && fuel > 100) errs.push('Fuel level must be between 0 and 100%.')
  const adblue = check(form.adblue_pct, 'AdBlue level')
  if (adblue != null && adblue > 100) errs.push('AdBlue level must be between 0 and 100%.')
  const hm = check(form.hour_meter, 'Hour meter')
  if (hm != null && prev.engineHours != null && hm < prev.engineHours) {
    errs.push(`Hour meter cannot be lower than the last reading (${prev.engineHours.toLocaleString('en-US')} h).`)
  }
  return errs
}

/**
 * Non-blocking warnings on the meters: a reading lower than the previous one
 * is refused above, a big jump only warns.
 */
export function meterWarnings(form = {}, prev = {}) {
  const out = []
  const odo = finite(form.odometer_km)
  if (odo != null && prev.prevOdometer != null && odo - prev.prevOdometer > 2000) {
    out.push(`The odometer is ${(odo - prev.prevOdometer).toLocaleString('en-US')} km above the previous reading. Check it before you continue.`)
  }
  return out
}

export function validateChecklist(checklist = []) {
  const errs = []
  const list = Array.isArray(checklist) ? checklist : []
  if (!list.length) errs.push('The walk-around checklist is empty.')
  const unanswered = list.filter((c) => !RESULT_KEYS.has(c?.result))
  if (unanswered.length) errs.push(`Answer every check (${unanswered.length} left).`)
  for (const c of list) {
    if (c?.result !== 'defect') continue
    if (blank(c.note)) errs.push(`Describe the defect on "${c.item || checkLabel(c.key)}".`)
    if (blank(c.photo)) errs.push(`Add a photo of the defect on "${c.item || checkLabel(c.key)}".`)
  }
  return errs
}

export function validateEquipment(equipment = []) {
  const errs = []
  const list = Array.isArray(equipment) ? equipment : []
  const unanswered = list.filter((e) => e?.present !== true && e?.present !== false)
  if (unanswered.length) errs.push(`Mark every equipment item as present or missing (${unanswered.length} left).`)
  for (const e of list) {
    const meta = equipmentMeta(e?.key)
    if (meta?.counted && e.present === true) {
      const n = finite(e.count)
      if (n == null || n < 1 || !Number.isInteger(n)) errs.push(`Enter how many ${String(e.item || meta.label).toLowerCase()} were handed over.`)
    }
  }
  return errs
}

export function validateDocuments(documents = []) {
  const list = Array.isArray(documents) ? documents : []
  const unanswered = list.filter((d) => d?.present !== true && d?.present !== false)
  return unanswered.length ? [`Mark every document as carried or missing (${unanswered.length} left).`] : []
}

export function validateOutcome(form = {}) {
  const errs = []
  if (form.fit_to_drive !== true && form.fit_to_drive !== false) errs.push('Say whether the vehicle is fit to drive.')
  if (form.fit_to_drive === false && blank(form.notes)) errs.push('Explain why the vehicle is not fit to drive.')
  return errs
}

/** Open issues must be ticked as reviewed when there are any. */
export function validateOpenIssues(form = {}, issues = null) {
  return issues?.hasIssues && !form.open_issues_reviewed
    ? ['Tick that you reviewed the open issues from the previous handover.']
    : []
}

/** Receiver decision: a refusal needs a reason. */
export function validateReceiverDecision(decision, note) {
  if (!['accepted', 'accepted_with_notes', 'refused'].includes(decision)) return ['Choose accept, accept with notes or refuse.']
  if (decision === 'refused' && blank(note)) return ['Give the reason for refusing the vehicle.']
  if (decision === 'accepted_with_notes' && blank(note)) return ['Write the notes you are accepting the vehicle with.']
  return []
}

// ── Sanitising for storage ──────────────────────────────────────────────────
const cut = (v, n) => (blank(v) ? null : String(v).trim().slice(0, n))
const cleanRef = (v) => {
  const s = typeof v === 'string' ? v.trim() : ''
  if (!s) return null
  if (s.startsWith('tp-storage://') || /^https?:\/\//i.test(s)) return s.slice(0, 2000)
  return null
}

/** Checklist rows as stored: known results only, capped text. */
export function cleanChecklist(v) {
  return (Array.isArray(v) ? v : []).slice(0, 60).filter((c) => c && typeof c === 'object' && c.key).map((c) => ({
    key: String(c.key).slice(0, 60),
    item: cut(c.item, 120) || checkLabel(c.key),
    result: RESULT_KEYS.has(c.result) ? c.result : null,
    note: cut(c.note, 1000),
    photo: cleanRef(c.photo),
  }))
}

export function cleanEquipment(v) {
  return (Array.isArray(v) ? v : []).slice(0, 40).filter((e) => e && typeof e === 'object' && e.key).map((e) => {
    const count = finite(e.count)
    const expiry = !blank(e.expiry) && /^\d{4}-\d{2}-\d{2}/.test(String(e.expiry)) ? String(e.expiry).slice(0, 10) : null
    return {
      key: String(e.key).slice(0, 60),
      item: cut(e.item, 120) || equipmentMeta(e.key)?.label || String(e.key),
      present: e.present === true ? true : e.present === false ? false : null,
      count: count != null && count >= 0 ? Math.trunc(count) : null,
      expiry,
    }
  })
}

export function cleanDocuments(v) {
  return (Array.isArray(v) ? v : []).slice(0, 20).filter((d) => d && typeof d === 'object' && d.key).map((d) => ({
    key: String(d.key).slice(0, 60),
    item: cut(d.item, 120) || DOCUMENTS.find((x) => x.key === d.key)?.label || String(d.key),
    present: d.present === true ? true : d.present === false ? false : null,
  }))
}

export function cleanDefects(v) {
  return (Array.isArray(v) ? v : []).slice(0, 60).filter((d) => d && typeof d === 'object' && (d.item || d.key)).map((d) => ({
    key: cut(d.key, 60),
    item: cut(d.item, 120) || checkLabel(d.key),
    note: cut(d.note, 1000),
    photo: cleanRef(d.photo),
    source: cut(d.source, 40) || 'checklist',
  }))
}

export const asShift = (v) => (SHIFT_KEYS.has(String(v || '').toLowerCase()) ? String(v).toLowerCase() : null)

/**
 * A plain-text summary of the full-handover fields, appended to the notes when
 * the database cannot store them yet, so nothing the driver recorded is lost.
 */
export function legacyDetailsText(p = {}) {
  const lines = []
  const meta = handoverTypeMeta(p.handover_type)
  if (meta && !meta.legacy) lines.push(`Handover type: ${meta.label}`)
  if (p.shift) lines.push(`Shift: ${p.shift === 'night' ? 'Night' : 'Day'}`)
  if (p.to_site) lines.push(`Moving to site: ${p.to_site}`)
  if (p.adblue_pct != null) lines.push(`AdBlue: ${p.adblue_pct}%`)
  if (p.fit_to_drive === true) lines.push('Fit to drive: yes')
  if (p.fit_to_drive === false) lines.push('Fit to drive: NO')
  const s = checklistSummary(p.checklist)
  if (s.total) lines.push(`Checklist: ${s.ok} OK, ${s.defect} defect, ${s.na} not applicable`)
  for (const d of Array.isArray(p.defects) ? p.defects : []) lines.push(`Defect: ${d.item}${d.note ? ` (${d.note})` : ''}`)
  const eq = equipmentIssues(p.equipment)
  if (eq.missing.length) lines.push(`Missing equipment: ${eq.missing.join(', ')}`)
  if (eq.expired.length) lines.push(`Expired: ${eq.expired.join(', ')}`)
  const keys = (Array.isArray(p.equipment) ? p.equipment : []).find((e) => e?.key === 'keys')
  if (keys?.count != null) lines.push(`Keys handed over: ${keys.count}`)
  const docsMissing = (Array.isArray(p.documents) ? p.documents : []).filter((d) => d?.present === false).map((d) => d.item)
  if (docsMissing.length) lines.push(`Missing documents: ${docsMissing.join(', ')}`)
  if (p.open_issues_reviewed) lines.push('Previous handover issues reviewed')
  return lines.join('\n')
}
