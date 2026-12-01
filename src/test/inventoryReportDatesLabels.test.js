/**
 * Package 7.01: inventory report date bounds, translated headers and status
 * values, and evidence printed as readable text.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { readFileSync, readdirSync } from 'node:fs'
import { resolve, join } from 'node:path'

const state = { rows: [], filters: [] }

// Record what the real PDF table plugin is asked to print.
const printed = vi.hoisted(() => ({ tables: [] }))
vi.mock('../lib/pdfEngine', async (importOriginal) => {
  const real = await importOriginal()
  return {
    ...real,
    loadAutoTable: async () => {
      const autoTable = await real.loadAutoTable()
      return (doc, options) => { printed.tables.push(options); return autoTable(doc, options) }
    },
  }
})

// A builder that APPLIES the range filters, so a test sees which rows come back.
function builder() {
  const tests = []
  const note = (op, col, v) => {
    state.filters.push([op, col, v])
    const at = (x) => new Date(x).getTime()
    if (op === 'gte') tests.push((r) => at(r[col]) >= at(v))
    if (op === 'lt') tests.push((r) => at(r[col]) < at(v))
    if (op === 'lte') tests.push((r) => at(r[col]) <= at(v))
    return b
  }
  const result = () => ({ data: state.rows.filter((r) => tests.every((t) => t(r))), error: null })
  const b = {
    select: () => b, eq: () => b, or: () => b, order: () => b, range: () => b,
    gte: (c, v) => note('gte', c, v), lt: (c, v) => note('lt', c, v), lte: (c, v) => note('lte', c, v),
    then: (res, rej) => Promise.resolve(result()).then(res, rej),
  }
  return b
}
vi.mock('../lib/supabase', () => ({ supabase: { from: () => builder() } }))

// Keep the workbook the exporter builds instead of writing a file.
const books = vi.hoisted(() => [])
vi.mock('xlsx', async (importOriginal) => {
  const real = await importOriginal()
  const writeFile = (wb, name) => { books.push(Object.assign(wb, { downloadName: name })) }
  return { ...real, writeFile, default: { ...(real.default || real), writeFile } }
})

import { localDayBounds, loadReportRows } from '../lib/api/inventory'
import { exportToExcel, exportToPdf } from '../lib/exportUtils'
import {
  REPORTS, reportByKey, reportHeaders, describeFilters, exportRowsFor, evidenceText, valueLabel, pdfTable, reportDownloadName,
} from '../lib/inventory/reportCatalog'
import en from '../locales/en/inventory.json'
import ar from '../locales/ar/inventory.json'
import ur from '../locales/ur/inventory.json'

const translator = (dict) => (key, vars) => {
  const v = key.split('.').reduce((o, k) => (o == null ? undefined : o[k]), { inventory: dict })
  if (typeof v !== 'string') return key
  return v.replace(/\{(\w+)\}/g, (m, k) => (vars?.[k] != null ? String(vars[k]) : m))
}
const tEn = translator(en)
const tAr = translator(ar)
const get = (o, path) => path.split('.').reduce((x, k) => (x == null ? undefined : x[k]), o)

const ZONE = process.env.TZ
beforeEach(() => { state.rows = []; state.filters = [] })
afterEach(() => { if (ZONE === undefined) delete process.env.TZ; else process.env.TZ = ZONE })

describe('report day bounds', () => {
  const zones = [
    // [zone, gte for 2026-11-30, exclusive lt, last instant of the day, first instant of the next]
    ['America/New_York', '2026-11-30T05:00:00.000Z', '2026-12-01T05:00:00.000Z', '2026-12-01T04:59:59.999999+00:00', '2026-12-01T05:00:00+00:00'],
    ['Asia/Riyadh', '2026-11-29T21:00:00.000Z', '2026-11-30T21:00:00.000Z', '2026-11-30T20:59:59.999999+00:00', '2026-11-30T21:00:00+00:00'],
    ['Asia/Kolkata', '2026-11-29T18:30:00.000Z', '2026-11-30T18:30:00.000Z', '2026-11-30T18:29:59.5+00:00', '2026-11-30T18:30:00+00:00'],
  ]

  it.each(zones)('%s: local midnight to the next local midnight, exclusive', (zone, gte, lt) => {
    process.env.TZ = zone
    expect(localDayBounds('2026-11-30', '2026-11-30')).toEqual({ gte, lt })
  })

  it.each(zones)('%s: keeps a fractional last second and drops the neighbours', async (zone, gte, lt, last, next) => {
    process.env.TZ = zone
    const before = new Date(new Date(gte).getTime() - 1).toISOString()
    state.rows = [
      { id: 'before', posted_at: before }, { id: 'first', posted_at: gte },
      { id: 'last', posted_at: last }, { id: 'next', posted_at: next },
    ]
    const res = await loadReportRows('movements', { from: '2026-11-30', to: '2026-11-30' })
    expect(res.rows.map((r) => r.id)).toEqual(['first', 'last'])
    expect(state.filters).toEqual([['gte', 'posted_at', gte], ['lt', 'posted_at', lt]])
  })

  it('ends a 23 or 25 hour day at the next local midnight', () => {
    process.env.TZ = 'America/New_York'
    expect(localDayBounds('2026-03-08', '2026-03-08')).toEqual({ gte: '2026-03-08T05:00:00.000Z', lt: '2026-03-09T04:00:00.000Z' })
    expect(localDayBounds('2026-11-01', '2026-11-01')).toEqual({ gte: '2026-11-01T04:00:00.000Z', lt: '2026-11-02T05:00:00.000Z' })
  })

  it('rolls over month and year ends, and leaves a blank side open', () => {
    process.env.TZ = 'Asia/Riyadh'
    expect(localDayBounds('', '2026-12-31')).toEqual({ gte: null, lt: '2026-12-31T21:00:00.000Z' })
    expect(localDayBounds('2028-02-29', '')).toEqual({ gte: '2028-02-28T21:00:00.000Z', lt: null })
  })

  it('refuses a day that does not exist instead of widening the report', async () => {
    expect(() => localDayBounds('2026-02-30', '')).toThrow('Choose a valid date.')
    await expect(loadReportRows('movements', { to: 'yesterday' })).rejects.toThrow('Choose a valid date.')
    expect(state.filters).toEqual([])
  })

  it('filters each dated report on its own column and ignores dates on undated ones', async () => {
    for (const [source, col] of [['audits', 'created_at'], ['discrepancies', 'created_at'], ['conflicts', 'detected_at']]) {
      state.filters = []
      await loadReportRows(source, { from: '2026-11-01', to: '2026-11-02' })
      expect(state.filters.map(([op, c]) => [op, c]), source).toEqual([['gte', col], ['lt', col]])
    }
    state.filters = []
    await loadReportRows('balances', { from: '2026-11-01', to: '2026-11-02' })
    expect(state.filters).toEqual([])
  })
})

describe('report headers and values', () => {
  it('has a header in all three languages for every column, English unchanged', () => {
    for (const r of REPORTS) {
      expect(reportHeaders(r, tEn), r.key).toEqual(r.columns.map(([, h]) => h))
      for (const [key, , headerKey] of r.columns) {
        for (const dict of [en, ar, ur]) expect(typeof get(dict, `reports.col.${headerKey || key}`), `${r.key}.${key}`).toBe('string')
      }
      for (const h of reportHeaders(r, tAr)) expect(h, r.key).toMatch(/[؀-ۿ]/)
    }
    expect(reportHeaders(reportByKey('discrepancies'), tAr).at(-1)).toBe(ar.reports.col.raised_at)
  })

  /** The quoted tokens of the CHECK list that starts at `anchor` in a migration. */
  const checkValues = (migration, anchor) => {
    const dir = resolve('supabase/migrations')
    const sql = readFileSync(join(dir, readdirSync(dir).find((f) => f.startsWith(migration))), 'utf8')
    const at = sql.indexOf(anchor)
    expect(at, `${migration} ${anchor}`).toBeGreaterThan(-1)
    const body = sql.slice(at + anchor.length).split(/[)\]]/)[0]
    return [...body.matchAll(/'([A-Za-z_]+)'/g)].map((m) => m[1])
  }

  it('names every stored token the database allows', () => {
    const families = [
      ['reports.values.movementType', checkValues('20261120100000', 'check (movement_type = any (array[')],
      ['reports.values.condition', checkValues('20261120100000', 'check (condition in\n    (')],
      ['reports.values.ownership', checkValues('20261120100000', 'check (ownership in (')],
      ['reports.values.conflictType', checkValues('20261120105000', 'check (conflict_type in (')],
      ['auditTypes', checkValues('20261120102000', 'check (audit_type in (')],
      ['auditStatus', checkValues('20261120102000', "default 'draft' check (status in (")],
      ['discCategories', checkValues('20261120102000', 'root_cause_category in (')],
      ['custody', checkValues('20261120105000', 'check (custody_state in (')],
      ['discStatus', ['open', 'investigating', 'recount_requested', 'proposed', 'approved', 'rejected', 'posted', 'written_off', 'closed', 'superseded']],
      ['reports.values.conflictStatus', ['open', 'resolved', 'dismissed']],
    ]
    for (const [group, tokens] of families) {
      expect(tokens.length, group).toBeGreaterThan(1)
      for (const token of tokens) {
        for (const dict of [en, ar, ur]) expect(typeof get(dict, `${group}.${token}`), `${group}.${token}`).toBe('string')
      }
    }
  })

  it('keeps Urdu in step with the new English report keys', () => {
    const leaves = (o, p = '') => Object.entries(o).flatMap(([k, v]) => (v && typeof v === 'object' ? leaves(v, `${p}${k}.`) : [`${p}${k}`]))
    expect(leaves(ur.reports).sort()).toEqual(leaves(en.reports).sort())
    expect(Object.keys(ur.discStatus).sort()).toEqual(Object.keys(en.discStatus).sort())
  })

  it('translates status values and blanks in rows, leaving data as stored', () => {
    const [row] = exportRowsFor(reportByKey('movements'), [{
      movement_type: 'transfer_out', source_doc_type: 'work_order', item_code: 'issue', qty_change: 0, reason: 'open', site: null,
    }], tAr)
    expect(row.movement_type).toBe(ar.reports.values.movementType.transfer_out)
    expect(row.source_doc_type).toBe(ar.reports.values.sourceDoc.work_order)
    expect(row).toMatchObject({ item_code: 'issue', reason: 'open', qty_change: 0, site: ar.reports.na })
    const [disc] = exportRowsFor(reportByKey('discrepancies'), [{ status: 'written_off', category: 'uom_error' }], tEn)
    expect(disc).toMatchObject({ status: 'Written off', category: 'Unit of measure error', item_code: 'N/A' })
  })

  it('reads an unknown token as words and leaves free text alone', () => {
    expect(valueLabel(tAr, 'auditStatus', 'brand_new_state')).toBe('brand new state')
    expect(valueLabel(tAr, 'reports.values.sourceDoc', 'PO-12/4 manual')).toBe('PO-12/4 manual')
  })

  it('describes filters in the reader language with the status label', () => {
    const audits = reportByKey('audits')
    const f = { country: 'KSA', site: 'NHC', status: 'in_progress', from: '', to: '2026-11-19' }
    expect(describeFilters(f, tEn, audits)).toBe('Country: KSA | Site: NHC | Status: Counting | From start to 2026-11-19')
    expect(describeFilters(f, tAr, audits)).toContain(ar.auditStatus.in_progress)
    expect(describeFilters({}, tAr)).toBe(`الدولة: ${ar.reports.filters.allCountries}`)
    // Callers without a translator keep the English text.
    expect(describeFilters({ country: 'All' })).toBe('Country: All countries')
  })
})

describe('report evidence', () => {
  const id = '0b8f5c1e-2d5a-4f6e-9a3b-1c2d3e4f5a6b'
  const evidence = {
    activeRows: [
      { id, asset_no: 'TM-1', position: 'LHF1', issue_date: '2026-05-01', created_at: '2026-05-01T09:30:00.123456+00:00', createdAfterScrapMark: false },
      { id, asset_no: 'TM-2', position: null },
    ],
    scrapMarks: [{ created_at: '2026-04-01T22:15:00+00:00', reason: 'Worn_out {side}' }],
  }

  it('prints labelled fields without JSON or empty fields, record references last', () => {
    process.env.TZ = 'Asia/Riyadh'
    expect(evidenceText(evidence, tEn)).toBe(
      `Active fitments: (1) Asset: TM-1, Position: LHF1, Issue date: 2026-05-01, Recorded: 2026-05-01 12:30:00.123456 +03:00, Added after the scrap mark: No, Record reference: ${id}; (2) Asset: TM-2, Record reference: ${id}`
      + ' | Scrap marks: Recorded: 2026-04-02 01:15:00 +03:00, Reason: Worn_out {side}',
    )
  })

  it('keeps the references of the stored shapes, so a holding or record can still be found', () => {
    expect(evidenceText({ holdings: [{ location_id: id, custody_state: 'reusable' }] }, tEn))
      .toBe(`Store holdings: Custody state: Reusable, Location reference: ${id}`)
    expect(evidenceText({ tyre_record_id: id, asset_no: 'TM-1', operation: 'insert' }, tEn))
      .toBe(`Asset: TM-1, Change: New record, Tyre record reference: ${id}`)
  })

  it('keeps two events in the same minute apart, with the offset', () => {
    process.env.TZ = 'America/New_York'
    const out = evidenceText({ scrapMarks: [{ created_at: '2026-04-01T10:00:05.000001+00:00' }, { created_at: '2026-04-01T10:00:05.000002+00:00' }] }, tEn)
    expect(out).toBe('Scrap marks: (1) Recorded: 2026-04-01 06:00:05.000001 -04:00; (2) Recorded: 2026-04-01 06:00:05.000002 -04:00')
    // No zone stored: printed as stored, never guessed.
    expect(evidenceText({ created_at: '2026-04-01T10:00:05' }, tEn)).toBe('Recorded: 2026-04-01T10:00:05')
  })

  it('translates the labels and stored states in Arabic', () => {
    const out = evidenceText({ holdings: [{ location_id: id, custody_state: 'new_stock' }], operation: 'update' }, tAr)
    expect(out).toBe(`${ar.reports.evidence.holdings}: ${ar.reports.evidence.custody_state}: ${ar.custody.new_stock}, ${ar.reports.evidence.location_id}: ${id} | ${ar.reports.evidence.operation}: ${ar.reports.values.operation.update}`)
  })

  it('handles notes, lists, unknown keys and empty evidence', () => {
    expect(evidenceText('seen in store', tEn)).toBe('seen in store')
    expect(evidenceText([{ type: 'note', text: 'checked' }], tEn)).toBe('Type: note, Text: checked')
    expect(evidenceText({ newField_name: 'x', ref_id: 'PO-7' }, tEn)).toBe('New field name: x, Ref id: PO-7')
    const rows = exportRowsFor(reportByKey('conflicts'), [{ evidence: {} }, { evidence: null }, { evidence }], tEn)
    expect(rows.map((r) => r.evidence_text).slice(0, 2)).toEqual(['N/A', 'N/A'])
    expect(rows[2].evidence_text).not.toMatch(/\{"|":|\[\{/)
  })
})

describe('report PDF table', () => {
  it('prints dates, codes and evidence as written and still formats quantities', async () => {
    const samples = {
      movements: { posted_at: '2026-11-30T20:59:59.5+00:00', item_code: '310673-O', qty_change: 12500, source_doc_id: 'GRN 77', reason: 'Count of 12 units' },
      conflicts: { serial_no: 'S-001', detected_at: '2026-11-30T20:59:59+00:00', evidence: { activeRows: [{ asset_no: 'TM-1', issue_date: '2026-05-01' }] } },
    }
    for (const [key, sample] of Object.entries(samples)) {
      printed.tables = []
      const report = reportByKey(key)
      const rows = exportRowsFor(report, [sample], tEn)
      const pdf = pdfTable(report, rows, reportHeaders(report, tEn))
      await exportToPdf(pdf.rows, pdf.columns, 'Report', 'report', 'landscape', '', { returnBase64: true })
      const table = printed.tables.at(-1)
      expect(table.head[0]).toEqual(reportHeaders(report, tEn))
      const cell = (column) => table.body[0][report.columns.findIndex(([k]) => k === column)]
      if (key === 'movements') {
        expect(cell('posted_at')).toBe(sample.posted_at)
        expect(cell('item_code')).toBe('310673-O')
        expect(cell('source_doc_id')).toBe('GRN 77')
        expect(cell('reason')).toBe('Count of 12 units')
        expect(cell('qty_change')).toBe('12,500')
      } else {
        expect(cell('serial_no')).toBe('S-001')
        expect(cell('detected_at')).toBe(sample.detected_at)
        expect(cell('evidence_text')).toBe('Active fitments: Asset: TM-1, Issue date: 2026-05-01')
      }
    }
  }, 60000)
})

describe('report summaries', () => {
  const report = reportByKey('movements')
  const sample = [
    { posted_at: '2026-11-30T09:00:00+00:00', item_code: '310673-O', qty_change: 5, unit_cost: 100, value_change: 500, currency: 'SAR' },
    { posted_at: '2026-11-29T09:00:00+00:00', item_code: '450115-O', qty_change: 2, unit_cost: 80, value_change: 160, currency: 'AED' },
  ]
  const rows = () => exportRowsFor(report, sample, tEn)
  const keys = report.columns.map(([k]) => k)
  const pdfText = async (opts) => {
    const pdf = pdfTable(report, rows(), reportHeaders(report, tEn))
    return atob(await exportToPdf(pdf.rows, pdf.columns, 'Report', 'report', 'landscape', '', { returnBase64: true, ...opts }))
  }
  const sheetText = async (opts) => {
    books.length = 0
    await exportToExcel(rows(), keys, reportHeaders(report, tEn), 'report', 'Data', { title: 'Report', ...opts })
    const wb = books.at(-1)
    return JSON.stringify(Object.values(wb.Sheets[wb.SheetNames[0]]).map((c) => c?.v))
  }

  it('prints no totals or averages in the PDF, so currencies and codes are never added', async () => {
    expect(await pdfText({})).toMatch(/Total of|SAR [0-9]/)
    const out = await pdfText({ numericSummary: false })
    expect(out).not.toMatch(/Total of|Average|Avg|SAR [0-9]/)
    expect(out).toContain('310673-O')
  })

  it('has no numeric summary in the Excel summary sheet', async () => {
    expect(await sheetText({})).toContain('Numeric')
    const out = await sheetText({ numericSummary: false })
    expect(out).not.toMatch(/Numeric|Average|SAR [0-9]/)
    expect(out).toContain('Report')
  })
})

describe('report download name', () => {
  const ref = 'INV-MOVEMENTS-202611301200'

  it('keeps the translated report name in the downloaded file, in every language', async () => {
    const report = reportByKey('movements')
    for (const [dict, tx] of [[en, tEn], [ar, tAr], [ur, translator(ur)]]) {
      const title = report.titleKey.split('.').slice(1).reduce((o, k) => o[k], dict)
      const name = reportDownloadName('Inventory', tx(report.titleKey), ref)
      expect(name).toContain(title.replace(/[^\p{L}\p{M}\p{N} ()]+/gu, ' ').replace(/\s+/g, ' ').trim())
      expect(name).toContain('INV MOVEMENTS 202611301200')
      expect(name).not.toMatch(/[\\/:*?"<>|_-]/)
      books.length = 0
      await exportToExcel(exportRowsFor(report, [{ item_code: 'A-1' }], tx), report.columns.map(([k]) => k), reportHeaders(report, tx), name, 'Data', { numericSummary: false })
      expect(books.at(-1).downloadName).toBe(`${name}.xlsx`)
    }
  })

  it('reads the same as before in English', () => {
    expect(reportDownloadName('Inventory', 'Stock movements', ref)).toBe('Inventory Stock movements INV MOVEMENTS 202611301200')
  })
})
