/**
 * The real PDF libraries, no mocks of them: a long filter must stay readable
 * and inside the page in the file a Repair Requests export produces.
 */
import { describe, it, expect } from 'vitest'
import { exportToPdf } from '../lib/exportUtils'

const SEARCH = Array.from({ length: 60 }, (_, i) => `term${i}`).join(' ')

async function readPdf(base64) {
  const pdfjs = await import('pdfjs-dist/legacy/build/pdf.mjs')
  const data = Uint8Array.from(Buffer.from(base64, 'base64'))
  const doc = await pdfjs.getDocument({ data }).promise
  const pages = []
  for (let n = 1; n <= doc.numPages; n += 1) {
    const page = await doc.getPage(n)
    const width = page.getViewport({ scale: 1 }).width
    const { items } = await page.getTextContent()
    pages.push({ width, items: items.filter((i) => i.str.trim()) })
  }
  return pages
}

describe('repair requests PDF scope', () => {
  it('wraps a long filter inside the page and warns on every page', async () => {
    const base64 = await exportToPdf(
      [{ rfr: 'GC/RFR/0001/1126', site: 'NHC' }],
      [{ key: 'rfr', header: 'RFR' }, { key: 'site', header: 'Site' }],
      'Repair Requests (RFR)', 'x', 'landscape', '',
      {
        returnBase64: true,
        subtitleNote: '2026-11-01 to 2026-11-29 | Partial: first 3000 records only',
        extraTable: {
          title: 'Report scope',
          columns: [{ key: 'item', header: 'Item' }, { key: 'value', header: 'Value' }],
          rows: [{ item: 'Country', value: 'KSA' }, { item: 'Filters', value: `Search: ${SEARCH}` }],
        },
      },
    )
    const pages = await readPdf(base64)
    for (const p of pages) {
      for (const i of p.items) {
        expect(i.transform[4]).toBeGreaterThanOrEqual(0)
        expect(i.transform[4] + i.width).toBeLessThanOrEqual(p.width + 0.5)
      }
      expect(p.items.map((i) => i.str).join(' ')).toContain('Partial: first 3000 records only')
    }
    const text = pages.flatMap((p) => p.items.map((i) => i.str)).join(' ').replace(/\s+/g, ' ')
    expect(text).toContain('KSA')
    for (const word of SEARCH.split(' ')) expect(text).toContain(word)
  }, 30000)
})
