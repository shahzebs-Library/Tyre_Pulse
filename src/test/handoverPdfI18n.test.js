import { describe, it, expect, vi } from 'vitest'
import fs from 'node:fs'
import path from 'node:path'
import SPEC from '../../docs/document-specs/handover-authorization.json'
import { handoverTranslator, handoverPaperIsRtl } from '../lib/handoverPdfI18n'
import { signatureBlocks, handoverCheckSections, mirroredDoc, rtlTable, formatSpecValue } from '../lib/vehicleHandoverPdf'

const ARABIC = /[؀-ۿ]/

/** Every English label the paper prints from the spec itself. */
function specLabels() {
  const out = new Set([SPEC.title])
  for (const l of SPEC.header.right_lines) out.add(l.label)
  for (const w of Object.values(SPEC.status_words)) out.add(w.word)
  for (const s of SPEC.sections) {
    out.add(s.title)
    for (const f of s.fields || []) out.add(f.label)
    for (const t of s.tiles || []) out.add(t.label)
    if (s.empty_text) out.add(s.empty_text)
    if (s.missing_text) out.add(s.missing_text)
    for (const v of Object.values(s.status_text || {})) out.add(v)
    if (s.type === 'signatures') {
      if (s.note) out.add(s.note)
      for (const b of [...(s.blocks || []), ...(s.legacy_block ? [s.legacy_block] : [])]) {
        out.add(b.title)
        if (b.at_label) out.add(b.at_label)
        if (b.pending_text) out.add(b.pending_text)
        if (b.behalf_text) out.add(b.behalf_text)
      }
    }
  }
  for (const c of SPEC.footer.qr.caption) out.add(c)
  return [...out]
}

describe('handover paper in Arabic and Urdu', () => {
  it('the spec copy the Flutter app bundles is byte for byte the docs spec', () => {
    const root = path.join(__dirname, '../..')
    const a = fs.readFileSync(path.join(root, 'docs/document-specs/handover-authorization.json'))
    const b = fs.readFileSync(path.join(root, 'tyre_pulse_flutter/assets/document_specs/handover-authorization.json'))
    expect(a.equals(b)).toBe(true)
  })

  it('every spec label has an Arabic and an Urdu translation', () => {
    for (const lang of ['ar', 'ur']) {
      const missing = specLabels().filter((s) => !ARABIC.test(handoverTranslator(SPEC, lang).s(s)))
      expect([lang, missing]).toEqual([lang, []])
    }
  })

  it('English is unchanged', () => {
    const L = handoverTranslator(SPEC, 'en')
    expect(L.rtl).toBe(false)
    for (const s of specLabels()) expect(L.s(s)).toBe(s)
    expect(L.cell('12,500 km')).toBe('12,500 km')
    expect(L.t('page', { n: 1, total: 3 })).toBe('Page 1 of 3')
  })

  it('values, units and suffixes translate; codes and numbers stay as written', () => {
    const L = handoverTranslator(SPEC, 'ar')
    expect(handoverPaperIsRtl(SPEC, 'ar')).toBe(true)
    expect(handoverPaperIsRtl(SPEC, 'ur')).toBe(true)
    expect(L.cell('Good')).toBe('جيدة')
    expect(L.cell('12,500 km')).toBe('12,500 كم')
    expect(L.cell('Left (position not recorded)')).toBe('يسار، الموضع غير مسجل')
    expect(L.cell('2025-01-31 (expired)')).toBe('2025-01-31 منتهي')
    expect(L.cell('HO-TM514-2026-0042')).toBe('HO-TM514-2026-0042')
    expect(L.column('No')).toBe('رقم')
    expect(L.s('No')).toBe('لا')
  })

  it('right-to-left templates carry no parentheses (the bidi engine mirrors them)', () => {
    for (const lang of ['ar', 'ur']) {
      const bad = Object.entries(SPEC.i18n.templates[lang]).filter(([, v]) => /[()]/.test(v)).map(([k]) => k)
      expect([lang, bad]).toEqual([lang, []])
    }
  })

  it('right-to-left dates print as numbers only', () => {
    expect(formatSpecValue('datetime', '2026-11-29T09:30:00', true)).toBe('2026-11-29 09:30')
  })

  it('signature blocks and checks read in Arabic', () => {
    const L = handoverTranslator(SPEC, 'ar')
    const section = SPEC.sections.find((s) => s.key === 'approval')
    const blocks = signatureBlocks({}, section, L)
    expect(blocks[0].title).toBe('مشرف الأسطول')
    expect(blocks[0].sub).toBe('الفحص: قيد الانتظار')
    const { facts, tables } = handoverCheckSections({ receiver_decision: 'refused', fit_to_drive: false, checklist: [{ key: 'horn', item: 'Horn', result: 'ok' }] }, new Date(), L)
    expect(facts.find(([l]) => l === 'صالحة للقيادة')[1]).toBe('لا')
    expect(tables[0].title).toBe('قائمة الفحص الخارجي: 1 سليم، 0 عيب، 0 غير متاح')
    expect(tables[0].body[0]).toEqual(['البوق', 'سليم', ''])
  })

  it('the mirrored document flips positions and alignment, not measurements', () => {
    const raw = { text: vi.fn(), rect: vi.fn(), addImage: vi.fn(), getTextWidth: () => 5 }
    const doc = mirroredDoc(raw, 210)
    doc.text('x', 14, 10)
    doc.text('y', 196, 10, { align: 'right' })
    doc.rect(14, 0, 20, 5, 'F')
    doc.addImage('d', 'PNG', 14, 5, 15, 15)
    expect(raw.text.mock.calls[0]).toEqual(['x', 196, 10, { align: 'right' }])
    expect(raw.text.mock.calls[1]).toEqual(['y', 14, 10, { align: 'left' }])
    expect(raw.rect.mock.calls[0]).toEqual([176, 0, 20, 5, 'F'])
    expect(raw.addImage.mock.calls[0]).toEqual(['d', 'PNG', 181, 5, 15, 15])
    expect(doc.getTextWidth('z')).toBe(5)
    const opts = rtlTable(true, { head: [['a', 'b']], body: [['1', '2']], styles: {}, headStyles: {} })
    expect(opts.head).toEqual([['b', 'a']])
    expect(opts.body).toEqual([['2', '1']])
    expect(opts.styles.halign).toBe('right')
    expect(rtlTable(false, { head: [['a']] })).toEqual({ head: [['a']] })
  })
})
