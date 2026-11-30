import { describe, it, expect } from 'vitest'
import { hasArabic, enableArabic, arabicCellHook, ARABIC_FONT } from '../lib/pdfArabic'

describe('pdfArabic', () => {
  it('finds Arabic in strings, arrays and nested rows', () => {
    expect(hasArabic('TM-01')).toBe(false)
    expect(hasArabic('محمد')).toBe(true)
    expect(hasArabic({ notes: 'ok', defects: [{ note: 'مرآة مكسورة' }] })).toBe(true)
    expect(hasArabic(null)).toBe(false)
  })
  it('switches to the Arabic font only for Arabic strings and restores the font', async () => {
    const calls = []
    let font = { fontName: 'helvetica', fontStyle: 'bold' }
    const doc = {
      addFileToVFS: () => {}, addFont: () => {},
      getFont: () => font, setFont: (n, st) => { font = { fontName: n, fontStyle: st } },
      text(t) { calls.push([t, font.fontName]) }, splitTextToSize: (t) => [t], getTextWidth: () => 1,
    }
    expect(await enableArabic(doc, { loadFont: async () => 'AAAA' })).toBe(true)
    doc.text('Hello'); doc.text('سائق')
    expect(calls).toEqual([['Hello', 'helvetica'], ['سائق', ARABIC_FONT]])
    expect(font).toEqual({ fontName: 'helvetica', fontStyle: 'bold' })
  })
  it('reports false when the font cannot load, leaving the document untouched', async () => {
    const doc = { text: () => {} }
    const before = doc.text
    expect(await enableArabic(doc, { loadFont: async () => null })).toBe(false)
    expect(doc.text).toBe(before)
  })
  it('table cells with Arabic use the Arabic font, right aligned', () => {
    const cell = { raw: 'ملاحظة', styles: {} }
    arabicCellHook({ cell })
    expect(cell.styles).toMatchObject({ font: ARABIC_FONT, halign: 'right' })
    const latin = { raw: 'Note', styles: {} }
    arabicCellHook({ cell: latin })
    expect(latin.styles.font).toBeUndefined()
  })
})
