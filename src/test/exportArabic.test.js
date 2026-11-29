// Downloaded files follow the app language: Arabic headers, Arabic report
// strings and the embedded Arabic font, with data values left as stored.
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import fs from 'node:fs'
import path from 'node:path'

const FONT = path.resolve(__dirname, '../../public/fonts/NotoNaskhArabic-Regular.ttf')
const OUT = process.env.ARABIC_PDF_OUT

const LOGO = path.resolve(__dirname, '../../public/apple-touch-icon.png')
function serveFont() {
  const bytes = fs.readFileSync(FONT)
  const logo = fs.readFileSync(LOGO)
  vi.stubGlobal('fetch', vi.fn(async (url) => (String(url).includes('fonts/')
    ? { ok: true, arrayBuffer: async () => bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength) }
    : { ok: true, blob: async () => new Blob([logo], { type: 'image/png' }) })))
}

function loadLang(lang) {
  return JSON.parse(fs.readFileSync(path.resolve(__dirname, `../locales/${lang}/reportExports.json`), 'utf8'))
}
function keys(obj, p = '') {
  return Object.entries(obj).flatMap(([k, v]) => (v && typeof v === 'object' ? keys(v, `${p}${k}.`) : [`${p}${k}`]))
}

describe('report export strings', () => {
  it('has the same keys in English, Arabic and Urdu', () => {
    const en = keys(loadLang('en')).sort()
    expect(keys(loadLang('ar')).sort()).toEqual(en)
    expect(keys(loadLang('ur')).sort()).toEqual(en)
  })

  it('every reportExports key used in the code exists in English', () => {
    const en = loadLang('en')
    const files = ['../lib/exportUtils.js', '../lib/washReportPdf.js'].map((f) => fs.readFileSync(path.resolve(__dirname, f), 'utf8'))
    const used = new Set()
    for (const m of files[1].matchAll(/\bW\('(\w+)'/g)) used.add(`wash.${m[1]}`)
    for (const src of files) {
      for (const m of src.matchAll(/\bxt\('(?:reportExports\.)?([\w.]+)'/g)) used.add(m[1])
    }
    const missing = [...used].filter((k) => typeof k.split('.').reduce((o, p) => o?.[p], en) !== 'string')
    expect(missing).toEqual([])
  })
})

describe('Arabic exports', () => {
  beforeEach(() => { localStorage.setItem('tp_language', 'ar') })
  afterEach(async () => {
    localStorage.removeItem('tp_language')
    vi.unstubAllGlobals()
    ;(await import('../lib/exportLocale.js')).resetExportLocale()
  })

  it('translates page labels and status cells but not codes', async () => {
    const { prepareExportLocale, xp, xc, xt } = await import('../lib/exportLocale.js')
    await prepareExportLocale()
    expect(xp('Amount')).toBe('المبلغ')
    expect(xp('Total km')).toBe('إجمالي الكيلومترات')
    expect(xc('TM514')).toBe('TM514')
    expect(xc('Open')).not.toBe('Open')
    expect(xt('reportExports.common.pageOf', { page: 1, total: 3 })).toBe('صفحة 1 من 3')
  })

  it('builds the generic table PDF with Arabic headers and the Arabic font', async () => {
    serveFont()
    const { exportToPdf } = await import('../lib/exportUtils.js')
    const rows = [
      { asset_no: 'TM514', site: 'NHC', status: 'Open', amount: 1250 },
      { asset_no: 'TM602', site: 'JEDDAH', status: 'Closed', amount: 480 },
    ]
    const cols = [{ key: 'asset_no', header: 'Asset' }, { key: 'site', header: 'Site' }, { key: 'status', header: 'Status' }, { key: 'amount', header: 'Amount' }]
    const b64 = await exportToPdf(rows, cols, 'Work Orders', 'wo', 'landscape', 'Green Concrete', { returnBase64: true })
    const pdf = Buffer.from(b64, 'base64')
    expect(pdf.toString('latin1')).toContain('NotoNaskhArabic')
    if (OUT) fs.writeFileSync(path.join(OUT, 'web-export-ar.pdf'), pdf)
  })

  it('builds the washing PDF in Arabic', async () => {
    serveFont()
    vi.doMock('../lib/api/brandLogo', () => ({ getCompanyLogo: async () => null }))
    const { exportVehicleWashPdf } = await import('../lib/washReportPdf.js')
    const logo = 'https://example.test/logo.png'
    const row = { id: 'r1', organisation_id: 'o', asset_no: 'TM514', country: 'KSA', site: 'NHC', vehicle_type: 'TR-MIXER', registration_no: '4217 HRA', wash_date: '2026-11-28', wash_time: '08:30', wash_type: 'Full', status: 'Completed', washed_by: 'Ahmed', odometer_km: 152340, photos: [] }
    const { doc } = await exportVehicleWashPdf([row], { save: false, branding: { logo_url: logo }, filters: { site: 'NHC' } })
    expect(doc.getFontList()).toHaveProperty('NotoNaskhArabic')
    if (OUT) fs.writeFileSync(path.join(OUT, 'wash-ar.pdf'), Buffer.from(doc.output('arraybuffer')))
  })
})
