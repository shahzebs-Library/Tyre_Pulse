/**
 * One-handover PDF: the Vehicle Handover Authorization paper.
 *
 * RENDERED FROM ONE SPEC: docs/document-specs/handover-authorization.json holds
 * the title, the document number rule, the header lines, every section in
 * order, the fields of each section in order, the signature blocks (both
 * drivers, then the fleet supervisor and the fleet incharge) and the footer.
 * This file only knows how to DRAW each section type; what is on the paper and
 * in which order lives in the spec, so the Flutter app can build the same paper
 * from the same file (docs/document-specs/handover-contract.md).
 *
 * The drawing half needs a browser canvas; `pinGeometry`, `handoverPdfRows`,
 * `formatSpecValue` and `signatureBlocks` are pure so they can be tested.
 *
 * Shared look with the inspection report: the section bar, the status pill, the
 * date formatter and the brand palette come from exportUtils (pdfInspectionKit /
 * PDF_COLORS / resolvePdfBrand) so a handover reads as the same product.
 */
import SPEC from '../../docs/document-specs/handover-authorization.json'
import { loadPdf } from './pdfEngine'
import {
  marksFromDamages, numberMarks, viewImageUrl, viewName, damageTypeName, levelName,
  viewsWithPlacedMarks, levelTone, handoverViewsFor,
} from './vehicleHandoverMarks'
import {
  reportFileName, reportDateLabel, applyExportPolicy, resolvePdfBrand,
  PDF_COLORS as P, pdfInspectionKit,
} from './exportUtils'
import { resolveStorageUrlMap } from './storageRefs'
import { hasArabic, enableArabic, arabicCellHook } from './pdfArabic'
import { rowLocation, formatCoords, openStreetMapUrl } from './handoverAuthorization'
import { handoverTranslator } from './handoverPdfI18n'
import {
  HANDOVER_TYPE_LABEL, RECEIVER_DECISION_LABEL, hasFullHandoverColumns, checklistSummary,
  isExpired, CHECK_RESULTS,
} from './handoverChecklist'

export const HANDOVER_PDF_SPEC = SPEC

const _section = pdfInspectionKit.section
const _date = pdfInspectionKit.date
const _pill = pdfInspectionKit.pill

const STATUS_META = SPEC.status_words
// English: every label and value prints exactly as the spec writes it.
const EN = handoverTranslator(SPEC, 'en')
const DEFAULT_NOTES_SECTION = { key: 'notes', type: 'notes', title: 'Notes', column: 'notes', empty_text: 'No notes recorded.' }

/** Pixel circles for the markers of one view on a square image of `size`. */
export function pinGeometry(marks = [], view, size = 600) {
  const r = Math.max(9, Math.round(size * 0.028))
  return (Array.isArray(marks) ? marks : [])
    .filter((m) => m.view === view && m.x != null && m.y != null)
    .map((m) => ({ number: m.number, cx: (m.x / 100) * size, cy: (m.y / 100) * size, r, color: levelTone(m.level) }))
}

/**
 * Date and time as printed. A right-to-left paper uses numbers only
 * (`2026-11-29 12:30`) so the value stays one left-to-right run inside an
 * Arabic or Urdu line; a month name there is split apart by the bidi engine.
 */
function fmtWhen(v, rtl = false) {
  if (!v) return 'N/A'
  const d = new Date(v)
  if (Number.isNaN(d.getTime())) return 'N/A'
  if (rtl) {
    const z = (n) => String(n).padStart(2, '0')
    return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())} ${z(d.getHours())}:${z(d.getMinutes())}`
  }
  return d.toLocaleString('en-GB', { dateStyle: 'medium', timeStyle: 'short' })
}

const blank = (v) => v == null || (typeof v === 'string' && v.trim() === '')

/** Format one spec value. Blank is N/A, never a fabricated 0. */
export function formatSpecValue(format, v, rtl = false) {
  if (blank(v)) return 'N/A'
  switch (format) {
    case 'date': return _date(v)
    case 'datetime': return fmtWhen(v, rtl)
    case 'km': { const n = Number(v); return Number.isFinite(n) ? `${n.toLocaleString('en-US')} km` : 'N/A' }
    case 'hours': { const n = Number(v); return Number.isFinite(n) ? `${n.toLocaleString('en-US')} h` : 'N/A' }
    case 'percent': { const n = Number(v); return Number.isFinite(n) ? `${n}%` : 'N/A' }
    case 'capitalize': return String(v).replace(/^./, (c) => c.toUpperCase())
    case 'handover_type': return SPEC.formats.handover_type[v] || HANDOVER_TYPE_LABEL[v] || 'N/A'
    case 'status_pill': return STATUS_META[String(v).toLowerCase()]?.word || 'No sign-off'
    default: return String(v)
  }
}

/** The document number as printed (server number, else the legacy fallback). */
export function documentNumber(row = {}) {
  return row.document_no
    || `HND-${String(row.id || '').replace(/-/g, '').slice(0, 8).toUpperCase() || 'DRAFT'}`
}

const RESULT_LABEL = Object.fromEntries(CHECK_RESULTS.map((r) => [r.key, r.label]))
const yesNo = (v) => (v === true ? 'Yes' : v === false ? 'No' : 'N/A')

/**
 * The full-handover sections (shift, AdBlue, fit to drive, receiver decision,
 * walk-around, equipment, documents, defects) as pure data, so the PDF and a
 * test agree. Empty for a row from before the full-handover update.
 */
export function handoverCheckSections(row = {}, now = new Date(), L = EN) {
  if (!hasFullHandoverColumns(row)) return { facts: [], tables: [] }
  const decision = row.receiver_decision || 'pending'
  const rawFacts = [
    ['Shift', row.shift ? (row.shift === 'night' ? 'Night' : 'Day') : 'N/A'],
    ['Moving to site', row.to_site || 'N/A'],
    ['AdBlue', formatSpecValue('percent', row.adblue_pct)],
    ['Fit to drive', yesNo(row.fit_to_drive)],
    ['Receiver decision', RECEIVER_DECISION_LABEL[decision] || 'N/A'],
    ['Receiver note', row.receiver_note || 'N/A'],
    ['Decided', row.receiver_decided_at ? fmtWhen(row.receiver_decided_at, L.rtl) : 'N/A'],
    ['Previous open issues', row.previous_handover_id ? (row.open_issues_reviewed ? 'Reviewed' : 'Not reviewed') : 'No previous handover'],
  ]
  const facts = rawFacts.map(([lbl, val]) => [L.s(lbl), L.cell(val)])
  const s = checklistSummary(row.checklist)
  const tables = [
    {
      title: L.t('walkaround', { ok: s.ok, defect: s.defect, na: s.na }),
      head: ['Item', 'Result', 'Note'],
      body: (row.checklist || []).map((c) => [c.item || c.key, RESULT_LABEL[c.result] || 'Not answered', c.note || '']),
    },
    {
      title: 'Equipment',
      head: ['Item', 'Present', 'Count', 'Expiry'],
      body: (row.equipment || []).map((e) => [
        e.item || e.key, yesNo(e.present), e.count != null ? String(e.count) : '',
        e.expiry ? `${e.expiry}${isExpired(e.expiry, now) ? ' (expired)' : ''}` : '',
      ]),
    },
    {
      title: 'Documents',
      head: ['Document', 'Carried'],
      body: (row.documents || []).map((d) => [d.item || d.key, yesNo(d.present)]),
    },
    {
      title: 'Defects',
      head: ['Item', 'Note', 'Photo'],
      body: (row.defects || []).map((d) => [d.item || d.key || '', d.note || '', d.photo ? 'Attached' : '']),
    },
  ].filter((tb) => tb.body.length)
    .map((tb) => ({ title: L.s(tb.title), head: tb.head.map(L.column), body: tb.body.map((r) => r.map(L.cell)) }))
  return { facts, tables }
}

/** Resolve a spec field against a row and the computed context. */
function fieldValue(row, field, ctx = {}) {
  if (field.source) return ctx[field.source]
  const v = row?.[field.column]
  if (blank(v) && field.fallback_column) return row?.[field.fallback_column]
  return v
}

/**
 * Label/value rows for the details block, in spec order. The status pill row is
 * drawn separately and therefore left out.
 */
export function handoverPdfRows(row = {}) {
  const details = SPEC.sections.find((s) => s.key === 'details')
  const ctx = { document_no: documentNumber(row) }
  return details.fields
    .filter((f) => f.format !== 'status_pill')
    .map((f) => [f.label, formatSpecValue(f.format, fieldValue(row, f, ctx))])
}

/**
 * The signature blocks of a signatures section for a row: title, signature
 * markup, name and the "Signed: <time>" line. A row from before the
 * authorization update falls back to its single legacy driver signature.
 */
export function signatureBlocks(row = {}, section, L = EN) {
  const legacy = section.legacy_block && !row.from_signature && !row.to_signature && row.signature_url
  const blocks = legacy ? [section.legacy_block] : section.blocks
  return blocks.map((b) => {
    const signature = row[b.signature] || null
    const at = b.at ? row[b.at] : null
    const name = (b.name && !blank(row[b.name]) ? row[b.name] : null) || (b.name_fallback ? row[b.name_fallback] : null) || null
    let sub = at
      ? L.t('label_value', { label: L.s(b.at_label || 'Signed'), value: fmtWhen(at, L.rtl) })
      : L.s(signature ? 'Signed' : (b.pending_text || 'Not signed'))
    // An on-behalf signature says so on the paper, not only in the database.
    if (signature && b.behalf && row[b.behalf] === true) sub = L.t('behalf', { sub, behalf: L.s(b.behalf_text || 'signed on behalf') })
    return { title: L.s(b.title), signature, name, sub }
  })
}

function loadImage(src) {
  return new Promise((resolve) => {
    if (!src) { resolve(null); return }
    const img = new Image()
    img.onload = () => resolve(img)
    img.onerror = () => resolve(null)
    img.src = src
  })
}

/**
 * Fetch a (possibly signed) remote image into a data URL. CORS, size-capped and
 * timed; any failure returns null so one unreachable photo never blanks the PDF.
 * A local copy rather than editing the un-exported helper in exportUtils.
 */
async function fetchImageDataUrl(url) {
  if (!url || typeof url !== 'string') return null
  if (typeof fetch !== 'function' || typeof FileReader === 'undefined') return null
  try {
    const ctrl = typeof AbortController === 'function' ? new AbortController() : null
    const timer = ctrl ? setTimeout(() => ctrl.abort(), 12000) : null
    let res
    try { res = await fetch(url, { mode: 'cors', signal: ctrl ? ctrl.signal : undefined }) }
    finally { if (timer) clearTimeout(timer) }
    if (!res || !res.ok) return null
    const blob = await res.blob()
    if (!blob.type || !blob.type.startsWith('image/') || blob.size > 8_000_000) return null
    const fmt = /png/i.test(blob.type) ? 'PNG' : /webp/i.test(blob.type) ? 'WEBP' : 'JPEG'
    const dataUrl = await new Promise((resolve) => {
      const fr = new FileReader()
      fr.onload = () => resolve(typeof fr.result === 'string' ? fr.result : null)
      fr.onerror = () => resolve(null)
      fr.readAsDataURL(blob)
    })
    return dataUrl ? { dataUrl, fmt } : null
  } catch { return null }
}

async function drawMarkedView(stem, view, marks, size = 600) {
  const canvas = document.createElement('canvas')
  canvas.width = size; canvas.height = size
  const ctx = canvas.getContext('2d')
  if (!ctx) return null
  ctx.fillStyle = '#ffffff'; ctx.fillRect(0, 0, size, size)
  const img = await loadImage(viewImageUrl(stem, view))
  if (img) ctx.drawImage(img, 0, 0, size, size)
  else {
    ctx.strokeStyle = '#9ca3af'; ctx.setLineDash([10, 8]); ctx.lineWidth = 3
    ctx.strokeRect(size * 0.12, size * 0.12, size * 0.76, size * 0.76); ctx.setLineDash([])
  }
  for (const p of pinGeometry(marks, view, size)) {
    ctx.beginPath(); ctx.arc(p.cx, p.cy, p.r, 0, Math.PI * 2)
    ctx.fillStyle = p.color; ctx.fill()
    ctx.lineWidth = 3; ctx.strokeStyle = '#ffffff'; ctx.stroke()
    ctx.fillStyle = '#111111'; ctx.font = `bold ${Math.round(p.r * 1.1)}px sans-serif`
    ctx.textAlign = 'center'; ctx.textBaseline = 'middle'
    ctx.fillText(String(p.number), p.cx, p.cy + 1)
  }
  return canvas.toDataURL('image/jpeg', 0.85)
}

async function signatureImage(svg, w = 600, h = 200) {
  if (typeof svg !== 'string' || !svg.trim()) return null
  const s = svg.trim()
  let src = null
  if (/^data:image\//i.test(s)) src = s
  else if (s.slice(0, 4).toLowerCase() === '<svg') src = `data:image/svg+xml;charset=utf-8,${encodeURIComponent(s)}`
  if (!src) return null
  const img = await loadImage(src)
  if (!img) return null
  const canvas = document.createElement('canvas')
  canvas.width = w; canvas.height = h
  const ctx = canvas.getContext('2d')
  if (!ctx) return null
  ctx.fillStyle = '#ffffff'; ctx.fillRect(0, 0, w, h)
  // Fit the mark inside the plate without distortion.
  const ar = img.width / img.height || w / h
  let dw = w, dh = w / ar
  if (dh > h) { dh = h; dw = h * ar }
  ctx.drawImage(img, (w - dw) / 2, (h - dh) / 2, dw, dh)
  return canvas.toDataURL('image/png')
}

/**
 * When a stored photo was taken, read from its storage file name: the phone
 * writes `<slot>_<epoch ms>.jpg`, the web `<epoch ms>_<i>_<rand>.jpg`. Null when
 * the name carries no plausible timestamp (a pasted link): never invented.
 */
export function photoTakenAt(ref) {
  const name = String(ref || '').split(/[/?#]/).filter(Boolean).pop() || ''
  const m = /(?:^|\D)(\d{13})(?:\D|$)/.exec(name)
  if (!m) return null
  const d = new Date(Number(m[1]))
  const year = d.getFullYear()
  return year >= 2020 && year <= 2100 ? d : null
}

/** Numeric date and time for a photo caption (one left-to-right run in any language). */
function fmtPhotoTime(d) {
  const z = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${z(d.getMonth() + 1)}-${z(d.getDate())} ${z(d.getHours())}:${z(d.getMinutes())}`
}

/**
 * The photos the paper embeds, in print order and without repeats, each with
 * its caption: handover photos ("Photo 1"), the pasted photo, each damage
 * mark's close-up ("Damage mark 2, Left") and each defect photo
 * ("Defect: Mirrors"), plus the time it was taken when the file name says so.
 */
export function handoverPhotoItems(row = {}, marks = [], L = EN) {
  const out = []
  const seen = new Set()
  const add = (v, label) => {
    const s = typeof v === 'string' ? v.trim() : ''
    if (!s || seen.has(s)) return
    seen.add(s)
    const at = photoTakenAt(s)
    out.push({ ref: s, label, time: at ? fmtPhotoTime(at) : L.s('Time not recorded') })
  }
  // Handover photos come first, so their number is their place on the paper.
  if (Array.isArray(row.photos)) for (const r of row.photos) add(r, L.t('photo_n', { n: out.length + 1 }))
  if (row.photo_url) add(row.photo_url, L.t('photo_n', { n: out.length + 1 }))
  for (const m of Array.isArray(marks) ? marks : []) {
    if (m.photo_url) add(m.photo_url, L.t('damage_photo', { n: m.number, side: L.s(viewName(m.view)) }))
  }
  const item = (e) => L.cell(String(e?.item || e?.key || 'Item'))
  for (const c of Array.isArray(row.checklist) ? row.checklist : []) {
    if (c && c.result === 'defect' && c.photo) add(c.photo, L.t('defect_photo', { item: item(c) }))
  }
  for (const d of Array.isArray(row.defects) ? row.defects : []) {
    if (d && d.photo) add(d.photo, L.t('defect_photo', { item: item(d) }))
  }
  return out
}

/**
 * Build and save the PDF for one handover row, section by section in the order
 * the spec gives.
 * @param {object} row  handover_reports row
 * @param {{ company?:string, branding?:object, verifyUrl?:string, vehiclePhotoUrl?:string, save?:boolean }} [opts]
 */
export async function exportHandoverPdf(row = {}, opts = {}) {
  const fileBase = reportFileName(SPEC.file_name, row.asset_no || null, reportDateLabel())
  applyExportPolicy([], fileBase)
  const { jsPDF } = await loadPdf()
  // Arabic and Urdu papers use the spec's i18n words and a mirrored layout;
  // English is unchanged (the translator returns every string as given).
  const L = handoverTranslator(SPEC, opts.lang || 'en')
  const RTL = L.rtl
  const raw = new jsPDF({ orientation: SPEC.page.orientation, unit: SPEC.page.unit, format: SPEC.page.size.toLowerCase(), compress: true })
  const pw = raw.internal.pageSize.getWidth()
  const ph = raw.internal.pageSize.getHeight()
  const company = opts.company || ''
  const mx = SPEC.page.margin
  const W = pw - mx * 2
  const brand = await resolvePdfBrand(opts.branding)
  // Arabic names, notes, sites and defects need an embedded Arabic font; it is
  // only fetched when this handover (or the company name) carries Arabic.
  if (RTL || hasArabic(row) || hasArabic(company) || hasArabic(brand.footerText)) {
    await enableArabic(raw, opts.loadArabicFont ? { loadFont: opts.loadArabicFont } : undefined)
  }
  // Every drawing call goes through `doc`; right to left it mirrors x, so a
  // label drawn at the left edge lands at the right edge with right alignment.
  const doc = RTL ? mirroredDoc(raw, pw) : raw
  const accent = brand.logoData ? brand.accent : P.green
  const TITLE = L.s(SPEC.title)
  const BOTTOM = ph - 20
  const status = STATUS_META[String(row.approval_status || '').toLowerCase()] || null

  const { marks: rawMarks, stem } = marksFromDamages(row.damages)
  const marks = numberMarks(rawMarks)
  const photoItems = handoverPhotoItems(row, marks, L)
  const refs = photoItems.map((p) => p.ref)
  const ctx = {
    document_no: documentNumber(row),
    generated_at: new Date().toISOString(),
    damage_mark_count: String(marks.length),
    photo_count: String(refs.length),
  }

  // ── Header (every page) ────────────────────────────────────────────────────
  const header = () => {
    doc.setFillColor(...P.white); doc.rect(0, 0, pw, 26, 'F')
    let tx = mx
    if (brand.logoData) {
      const fmt = /image\/jpe?g/i.test(brand.logoData) ? 'JPEG' : 'PNG'
      try { doc.addImage(brand.logoData, fmt, mx, 5, 15, 15, undefined, 'FAST'); tx = mx + 19 } catch { /* text only */ }
    }
    doc.setFontSize(16); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
    doc.text(TITLE, tx, 13.5)
    if (company && !brand.logoData) {
      doc.setFontSize(7.5); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
      doc.text(company, tx, 18.5)
    }
    doc.setFontSize(7); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
    SPEC.header.right_lines.forEach((line, i) => {
      const v = L.cell(formatSpecValue(line.format, fieldValue(row, line, ctx), RTL))
      doc.text(L.t('label_value', { label: L.s(line.label), value: v }), pw - mx, 9 + i * 4.2, { align: 'right' })
    })
    doc.setDrawColor(...accent); doc.setLineWidth(0.8)
    doc.line(mx, 22.5, pw - mx, 22.5)
  }
  const newPage = () => { doc.addPage(); header(); return 31 }
  const ensure = (y, h) => (y + h > BOTTOM ? newPage() : y)

  header()
  let y = 32

  // ── Section drawers, keyed by spec type ────────────────────────────────────
  const drawFields = async (section) => {
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    const vPhoto = section.with_vehicle_photo && opts.vehiclePhotoUrl ? (await fetchImageDataUrl(opts.vehiclePhotoUrl))?.dataUrl : null
    const rows = section.fields.map((f) => [L.s(f.label), f.format === 'status_pill' ? null : L.cell(formatSpecValue(f.format, fieldValue(row, f, ctx), RTL))])
    const cardH = rows.length * 6.4 + 4
    y = ensure(y, cardH)
    const listW = vPhoto ? W * 0.64 : W
    doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.25)
    doc.roundedRect(mx, y, listW, cardH, 2, 2, 'FD')
    rows.forEach(([lbl, val], i) => {
      const ry = y + 2 + i * 6.4
      doc.setFillColor(...accent); doc.circle(mx + 4.5, ry + 3.3, 0.9, 'F')
      doc.setFontSize(7.2); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
      doc.text(lbl, mx + 8, ry + 4.3)
      const vx = mx + 38
      if (val === null) {
        const meta = status || { word: 'No sign-off', tone: 'none' }
        const word = L.s(meta.word)
        const pillW = Math.max(22, doc.getTextWidth(word) + 8)
        _pill(doc, vx, ry + 1.1, pillW, 4.6, word, meta.tone)
      } else {
        doc.setFontSize(8.2); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
        doc.text(doc.splitTextToSize(String(val), listW - 42)[0], vx, ry + 4.3)
      }
      if (i < rows.length - 1) {
        doc.setDrawColor(...P.silver); doc.setLineWidth(0.15)
        doc.line(mx + 3, ry + 6.4, mx + listW - 3, ry + 6.4)
      }
    })
    if (vPhoto) {
      const px = mx + listW + 4, pwid = W - listW - 4
      doc.setFillColor(...P.offWhite); doc.roundedRect(px, y, pwid, cardH, 2, 2, 'F')
      try {
        const props = doc.getImageProperties(vPhoto)
        const ar = props.width / props.height
        let dw = pwid - 4, dh = (pwid - 4) / ar
        if (dh > cardH - 4) { dh = cardH - 4; dw = (cardH - 4) * ar }
        const fmt = /image\/jpe?g/i.test(vPhoto) ? 'JPEG' : /image\/webp/i.test(vPhoto) ? 'WEBP' : 'PNG'
        doc.addImage(vPhoto, fmt, px + (pwid - dw) / 2, y + (cardH - dh) / 2, dw, dh, undefined, 'FAST')
      } catch { /* card stays blank */ }
    }
    y += cardH + 8
  }

  const drawTiles = (section) => {
    y = ensure(y, 24)
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    const n = section.tiles.length
    const tw = (W - 3 * (n - 1)) / n, th = 16
    section.tiles.forEach((t, i) => {
      const val = L.cell(formatSpecValue(t.format, fieldValue(row, t, ctx), RTL))
      const tx = mx + i * (tw + 3)
      doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.2)
      doc.roundedRect(tx, y, tw, th, 2, 2, 'FD')
      doc.setFontSize(12); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(String(val), tx + tw / 2, y + 7.6, { align: 'center' })
      doc.setFontSize(6.6); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.iron)
      doc.text(L.s(t.label), tx + tw / 2, y + 12.6, { align: 'center' })
    })
    y += th + 8
  }

  const drawDamage = async (section) => {
    const order = handoverViewsFor({ asset_no: row.asset_no, vehicle_type: row.vehicle_type })
    const placedViews = viewsWithPlacedMarks(marks, order)
    const boardViews = placedViews.length ? placedViews : marks.length ? order.slice(0, 2) : []
    y = ensure(y, 12)
    y = _section(doc, L.s(section.title), y, mx, accent)
    doc.setFontSize(7.5); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
    doc.text(L.t('marked', { n: marks.length }), mx + 3.4, y + 0.6)
    y += 4
    if (!marks.length) {
      doc.setFontSize(9); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.iron)
      doc.text(L.s(section.empty_text), mx + 3, y + 4); y += 10
      return
    }
    const cell = (W - 6) / 2
    for (let i = 0; i < boardViews.length; i++) {
      const col = i % 2
      if (col === 0) y = ensure(y, cell + 10)
      const img = await drawMarkedView(stem, boardViews[i], marks, 600)
      const x = mx + col * (cell + 6)
      doc.setFontSize(9); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(L.s(viewName(boardViews[i])), x, y + 3)
      if (img) { try { doc.addImage(img, 'JPEG', x, y + 5, cell, cell, undefined, 'FAST') } catch { /* skip */ } }
      doc.setDrawColor(...P.silver); doc.setLineWidth(0.25); doc.rect(x, y + 5, cell, cell)
      if (col === 1 || i === boardViews.length - 1) y += cell + 10
    }
    y = ensure(y, 8)
    const legend = [['minor', 'Minor'], ['moderate', 'Moderate'], ['severe', 'Major']]
    doc.setFontSize(7.2); doc.setFont('helvetica', 'normal')
    let lx = mx + 3
    legend.forEach(([lvl, label]) => {
      const c = _hexToRgb(levelTone(lvl))
      doc.setFillColor(...c); doc.circle(lx + 1.6, y - 1.1, 1.6, 'F')
      doc.setTextColor(...P.iron); doc.text(L.s(label), lx + 5, y)
      lx += 6 + doc.getTextWidth(L.s(label)) + 7
    })
    y += 6
    const { autoTable } = await loadPdf()
    y = ensure(y, 20)
    autoTable(raw, rtlTable(RTL, {
      startY: y,
      head: [section.table_columns.map(L.column)],
      body: marks.map((m) => [
        String(m.number),
        `${viewName(m.view)}${m.x == null ? ' (position not recorded)' : ''}`,
        damageTypeName(m.type),
        levelName(m.level),
        m.note || '',
        m.photo_url ? 'Attached' : '',
      ].map((c, i) => (i === 4 ? c : L.cell(c)))),
      theme: 'striped',
      styles: { fontSize: 8.5, cellPadding: 1.8, textColor: P.iron },
      headStyles: { fillColor: P.steel, textColor: P.white, fontStyle: 'bold' },
      margin: { left: mx, right: mx },
      didParseCell: arabicCellHook,
    }))
    y = raw.lastAutoTable.finalY + 8
  }

  const drawPhotos = async (section) => {
    if (!refs.length) return
    const urlMap = await resolveStorageUrlMap(refs)
    const toRender = photoItems.slice(0, section.max)
    const omitted = Math.max(0, refs.length - section.max)
    y = ensure(y, 50)
    const photoTitle = omitted
      ? L.t('photos_of', { title: L.s(section.title), shown: toRender.length, total: refs.length })
      : L.t('photos_count', { title: L.s(section.title), n: refs.length })
    y = _section(doc, photoTitle, y, mx, accent) + 1
    // One image per cell, its label and the time it was taken underneath.
    const cols = section.columns, gap = 3.5
    const boxW = (W - gap * (cols - 1)) / cols
    const imgH = boxW * 0.75
    const capH = 8.5
    let col = 0, rowTop = y
    for (let i = 0; i < toRender.length; i++) {
      const p = toRender[i]
      if (col === 0) { y = ensure(y, imgH + capH + 2); rowTop = y }
      const x = mx + col * (boxW + gap)
      doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.2)
      doc.roundedRect(x, rowTop, boxW, imgH, 1.6, 1.6, 'FD')
      const url = urlMap[p.ref] || null
      const got = url ? await fetchImageDataUrl(url) : null
      if (got) {
        try {
          const props = doc.getImageProperties(got.dataUrl)
          const ar = props.width / props.height
          let dW = boxW, dH = boxW / ar, ox = x, oy = rowTop
          if (ar > boxW / imgH) { dW = boxW; dH = boxW / ar; oy = rowTop + (imgH - dH) / 2 }
          else { dH = imgH; dW = imgH * ar; ox = x + (boxW - dW) / 2 }
          doc.addImage(got.dataUrl, got.fmt, ox, oy, dW, dH, undefined, 'FAST')
        } catch { /* box stays blank */ }
      } else {
        doc.setFontSize(6.8); doc.setFont('helvetica', 'italic'); doc.setTextColor(...P.mist)
        doc.text(L.s(section.missing_text), x + boxW / 2, rowTop + imgH / 2, { align: 'center' })
      }
      doc.setFontSize(7); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(doc.splitTextToSize(p.label, boxW - 1)[0], x + 0.5, rowTop + imgH + 3.6)
      doc.setFontSize(6.4); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
      doc.text(p.time, x + 0.5, rowTop + imgH + 7.2)
      col += 1
      if (col === cols) { col = 0; y = rowTop + imgH + capH + gap }
    }
    if (col !== 0) y = rowTop + imgH + capH + gap
    y += 4
  }

  // The receiving driver's consent: condition as recorded, and responsibility
  // for damage, fines and penalties until the vehicle is handed over again.
  // Signed with the receiving driver's own signature, name and date.
  const drawConsent = async (section) => {
    const [b] = signatureBlocks(row, { blocks: [section.block], legacy_block: section.legacy_block }, L)
    const at = section.block.at ? row[section.block.at] : null
    const date = at ? fmtWhen(at, RTL) : L.s(section.block.pending_text || 'Not signed')
    doc.setFontSize(8.2); doc.setFont('helvetica', 'normal')
    const lines = doc.splitTextToSize(L.s(section.text), W - 8)
    const lineH = 4.3
    const h = lines.length * lineH + 6 + 26
    y = ensure(y, h + 10)
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.25)
    doc.roundedRect(mx, y, W, h, 2, 2, 'FD')
    doc.setFontSize(8.2); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ink)
    lines.forEach((l, i) => doc.text(l, mx + 4, y + 5.5 + i * lineH))
    const top = y + 5.5 + lines.length * lineH
    const plateW = 70
    doc.setFontSize(6.6); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ghost)
    doc.text(L.s('Signature'), mx + 4, top + 2.5)
    doc.setFillColor(...P.white); doc.roundedRect(mx + 4, top + 4, plateW, 15, 1.2, 1.2, 'F')
    const png = await signatureImage(b.signature)
    if (png) {
      try {
        const props = doc.getImageProperties(png)
        const ar = props.width / props.height
        let dh = 13, dw = dh * ar
        if (dw > plateW - 2) { dw = plateW - 2; dh = dw / ar }
        doc.addImage(png, 'PNG', mx + 5, top + 5 + (13 - dh) / 2, dw, dh, undefined, 'FAST')
      } catch { /* plate stays blank */ }
    } else {
      doc.setFontSize(6.6); doc.setFont('helvetica', 'italic'); doc.setTextColor(...P.mist)
      doc.text(L.s(section.block.pending_text || 'Not signed'), mx + 7, top + 12.5)
    }
    const fx = mx + plateW + 12
    const field = (label, value, ry) => {
      doc.setFontSize(6.6); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ghost)
      doc.text(L.s(label), fx, ry)
      doc.setFontSize(8.2); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ink)
      doc.text(doc.splitTextToSize(String(value), W - plateW - 20)[0], fx, ry + 4.2)
    }
    field('Name', b.name || L.s('Not recorded'), top + 2.5)
    field('Date', date, top + 12)
    y += h + 8
  }

  const drawLocation = (section) => {
    y = ensure(y, 22)
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    const loc = rowLocation(row)
    const lines = []
    if (loc) {
      lines.push(loc.accuracy != null ? L.t('within', { coords: formatCoords(loc), m: Math.round(loc.accuracy) }) : formatCoords(loc))
      lines.push(row.location_captured_at
        ? L.t('captured_at', { status: L.s(section.status_text.captured), at: fmtWhen(row.location_captured_at, RTL) })
        : L.s(section.status_text.captured))
      lines.push(openStreetMapUrl(loc))
    } else {
      lines.push(L.s(section.status_text[row.location_status] || 'No location recorded'))
    }
    doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.2)
    const h = lines.length * 5 + 4
    doc.roundedRect(mx, y, W, h, 2, 2, 'FD')
    lines.forEach((l, i) => {
      doc.setFontSize(i === 0 ? 8.4 : 7.2); doc.setFont('helvetica', i === 0 ? 'bold' : 'normal')
      doc.setTextColor(...(i === 0 ? P.ink : P.ghost))
      doc.text(doc.splitTextToSize(l, W - 8)[0], mx + 4, y + 5.4 + i * 5)
    })
    if (loc) {
      try { doc.link(mx, y, W, h, { url: openStreetMapUrl(loc) }) } catch { /* plain text */ }
    }
    y += h + 8
  }

  const drawSignatures = async (section) => {
    const blocks = signatureBlocks(row, section, L)
    y = ensure(y, 48)
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    if (section.note) {
      doc.setFontSize(6.6); doc.setFont('helvetica', 'italic'); doc.setTextColor(...P.ghost)
      doc.text(doc.splitTextToSize(L.s(section.note), W - 2)[0], mx + 1, y + 2.5); y += 5
    }
    const n = Math.max(1, blocks.length)
    const sigW = (W - 5 * (n - 1)) / n, sigH = 36
    for (let i = 0; i < blocks.length; i++) {
      const b = blocks[i]
      const x = mx + i * (sigW + 5)
      const png = await signatureImage(b.signature)
      doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.2)
      doc.roundedRect(x, y, sigW, sigH, 2, 2, 'FD')
      doc.setFontSize(7.6); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(b.title, x + 4, y + 6)
      doc.setFillColor(...P.white); doc.roundedRect(x + 4, y + 8.5, sigW - 8, 13, 1.2, 1.2, 'F')
      if (png) {
        try {
          const props = doc.getImageProperties(png)
          const ar = props.width / props.height
          let dh = 11, dw = dh * ar
          if (dw > sigW - 10) { dw = sigW - 10; dh = dw / ar }
          doc.addImage(png, 'PNG', x + 5, y + 9 + (12 - dh) / 2, dw, dh, undefined, 'FAST')
        } catch { /* box stays blank */ }
      } else {
        doc.setFontSize(6.6); doc.setFont('helvetica', 'italic'); doc.setTextColor(...P.mist)
        doc.text(b.sub, x + 6, y + 15.5)
      }
      doc.setFontSize(7.6); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(doc.splitTextToSize(b.name || L.s('Not recorded'), sigW - 8)[0], x + 4, y + 27)
      doc.setFontSize(6.6); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
      doc.text(doc.splitTextToSize(b.sub, sigW - 8)[0], x + 4, y + 31.4)
    }
    y += sigH + 6
  }

  const drawChecks = async () => {
    const { facts, tables } = handoverCheckSections(row, new Date(), L)
    if (!facts.length) return
    y = ensure(y, 30)
    y = _section(doc, L.s('Handover checks'), y, mx, accent) + 1
    const half = Math.ceil(facts.length / 2)
    const colW = (W - 4) / 2
    const cardH = half * 6.2 + 4
    doc.setFillColor(...P.offWhite); doc.setDrawColor(...P.silver); doc.setLineWidth(0.25)
    doc.roundedRect(mx, y, W, cardH, 2, 2, 'FD')
    facts.forEach(([lbl, val], i) => {
      const col = i < half ? 0 : 1
      const ry = y + 2 + (i % half) * 6.2
      const x = mx + col * (colW + 4)
      doc.setFontSize(7.2); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
      doc.text(lbl, x + 4, ry + 4.2)
      doc.setFontSize(8.2); doc.setFont('helvetica', 'bold')
      doc.setTextColor(...(lbl === L.s('Fit to drive') && val === L.s('No') ? [220, 38, 38] : P.ink))
      doc.text(doc.splitTextToSize(String(val), colW - 40)[0], x + 36, ry + 4.2)
    })
    y += cardH + 6
    const { autoTable } = await loadPdf()
    for (const tb of tables) {
      y = ensure(y, 22)
      doc.setFontSize(8.6); doc.setFont('helvetica', 'bold'); doc.setTextColor(...P.ink)
      doc.text(tb.title, mx, y + 3)
      autoTable(raw, rtlTable(RTL, {
        startY: y + 5,
        head: [tb.head],
        body: tb.body,
        theme: 'striped',
        styles: { fontSize: 8, cellPadding: 1.6, textColor: P.iron },
        headStyles: { fillColor: P.steel, textColor: P.white, fontStyle: 'bold' },
        margin: { left: mx, right: mx },
        didParseCell: arabicCellHook,
      }))
      y = raw.lastAutoTable.finalY + 6
    }
  }

  // What the handing driver wrote, including the required reason when the
  // vehicle is marked unfit to drive.
  const drawNotes = (section) => {
    const text = blank(row[section.column]) ? '' : String(row[section.column]).trim()
    const unfit = row.fit_to_drive === false
    y = ensure(y, 22)
    y = _section(doc, L.s(section.title), y, mx, accent) + 1
    // On an English paper an Arabic note aligns right by itself; on a mirrored
    // paper every line already starts at the right edge.
    const rtl = !RTL && hasArabic(text)
    doc.setFontSize(8.4); doc.setFont('helvetica', text ? 'normal' : 'italic')
    const lines = text ? doc.splitTextToSize(text, W - 8) : [L.s(section.empty_text)]
    const lead = unfit ? L.s('Marked NOT fit to drive. Reason:') : ''
    const lineH = 4.4
    const h = (lines.length + (lead ? 1 : 0)) * lineH + 5
    let top = ensure(y, Math.min(h, BOTTOM - 40))
    doc.setFillColor(...P.offWhite); doc.setDrawColor(...(unfit ? [220, 38, 38] : P.silver)); doc.setLineWidth(unfit ? 0.4 : 0.2)
    doc.roundedRect(mx, top, W, Math.min(h, BOTTOM - top), 2, 2, 'FD')
    let ly = top + 5
    if (lead) {
      doc.setFont('helvetica', 'bold'); doc.setTextColor(220, 38, 38)
      doc.text(lead, mx + 4, ly); ly += lineH
    }
    doc.setFont('helvetica', text ? 'normal' : 'italic'); doc.setTextColor(...(text ? P.ink : P.mist))
    for (const line of lines) {
      if (ly > BOTTOM) { ly = newPage() + 4 }
      if (rtl) doc.text(line, pw - mx - 4, ly, { align: 'right' })
      else doc.text(line, mx + 4, ly)
      ly += lineH
    }
    y = Math.max(ly, top + h) + 8
  }

  const DRAW = {
    fields: drawFields, tiles: drawTiles, damage_views: drawDamage,
    photos: drawPhotos, location: drawLocation, notes: drawNotes, signatures: drawSignatures,
    consent: drawConsent,
  }
  for (const section of SPEC.sections) {
    const draw = DRAW[section.type]
    if (draw) await draw(section)
    // The full-handover checks follow the condition summary.
    if (section.key === 'condition') await drawChecks()
    // The notes (with the required unfit reason) follow the location even on a
    // spec without its own notes section.
    if (section.key === 'location' && !SPEC.sections.some((x) => x.type === 'notes')) drawNotes(DEFAULT_NOTES_SECTION)
  }

  // ── Footer every page + verification QR ────────────────────────────────────
  let qr = null
  const verifyText = opts.verifyUrl || (typeof window !== 'undefined' && window.location && row.id
    ? `${window.location.origin}/handovers?view=${encodeURIComponent(row.id)}` : null)
  if (verifyText) {
    try {
      const mod = await import('qrcode')
      const QR = mod.default || mod
      qr = await QR.toDataURL(verifyText, { margin: 0, width: 220, errorCorrectionLevel: 'M' })
    } catch { qr = null }
  }
  const lockedNote = row.frozen_at ? L.t('locked', { at: fmtWhen(row.frozen_at, RTL) }) : ''
  const totalPages = doc.internal.getNumberOfPages()
  for (let p = 1; p <= totalPages; p++) {
    doc.setPage(p)
    doc.setDrawColor(...P.silver); doc.setLineWidth(0.25)
    doc.line(mx, ph - 14, pw - mx - (qr ? 32 : 0), ph - 14)
    doc.setFontSize(6.8); doc.setFont('helvetica', 'normal'); doc.setTextColor(...P.ghost)
    doc.text(brand.footerText || (company ? L.t('footer', { title: TITLE, company }) : TITLE), mx, ph - 9.5)
    if (lockedNote) doc.text(lockedNote, mx, ph - 6)
    doc.text(L.t('page', { n: p, total: totalPages }), pw - mx - (qr ? 34 : 0), ph - 9.5, { align: 'right' })
    if (qr) {
      try { doc.addImage(qr, 'PNG', pw - mx - 30, ph - 17, 11, 11, undefined, 'FAST') } catch { /* text only */ }
      doc.setFontSize(5.8); doc.setTextColor(...P.ghost)
      doc.text(L.s(SPEC.footer.qr.caption[0]), pw - mx - 17.5, ph - 12.4)
      doc.text(L.s(SPEC.footer.qr.caption[1]), pw - mx - 17.5, ph - 9.6)
    }
  }

  if (opts.save !== false) raw.save(`${fileBase}.pdf`)
  return raw
}

const FLIP_ALIGN = { left: 'right', right: 'left' }

/**
 * A view of a jsPDF document whose drawing calls mirror x around the page, so
 * the same left-to-right drawing code lays out a right-to-left paper. Text
 * keeps its own reading order (jsPDF shapes Arabic and keeps numbers and codes
 * left to right); only positions and alignment flip. Measuring calls pass
 * through unchanged.
 */
export function mirroredDoc(raw, pw) {
  const mirror = {
    text: (str, x, y, o = {}) => raw.text(str, pw - x, y, { ...o, align: FLIP_ALIGN[o.align || 'left'] || o.align }),
    rect: (x, y, w, h, ...rest) => raw.rect(pw - x - w, y, w, h, ...rest),
    roundedRect: (x, y, w, h, ...rest) => raw.roundedRect(pw - x - w, y, w, h, ...rest),
    circle: (x, y, ...rest) => raw.circle(pw - x, y, ...rest),
    line: (x1, y1, x2, y2, ...rest) => raw.line(pw - x1, y1, pw - x2, y2, ...rest),
    addImage: (img, fmt, x, y, w, h, ...rest) => raw.addImage(img, fmt, pw - x - w, y, w, h, ...rest),
    link: (x, y, w, h, ...rest) => raw.link(pw - x - w, y, w, h, ...rest),
  }
  return new Proxy(raw, {
    get(target, key) {
      if (Object.prototype.hasOwnProperty.call(mirror, key)) return mirror[key]
      const v = target[key]
      return typeof v === 'function' ? v.bind(target) : v
    },
  })
}

/** autoTable options for a right-to-left paper: columns reversed, cells right aligned. */
export function rtlTable(rtl, options) {
  if (!rtl) return options
  const rev = (rows) => (rows || []).map((r) => [...r].reverse())
  return {
    ...options,
    head: rev(options.head),
    body: rev(options.body),
    styles: { ...options.styles, halign: 'right' },
    headStyles: { ...options.headStyles, halign: 'right' },
  }
}

/** '#rrggbb' -> [r,g,b]; passes an existing rgb triple through. */
function _hexToRgb(v) {
  if (Array.isArray(v)) return v
  const s = String(v || '').trim()
  const m = /^#?([0-9a-f]{6})$/i.exec(s)
  if (!m) return [148, 163, 184]
  const n = parseInt(m[1], 16)
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
}
