import { describe, expect, it } from 'vitest'
import { handoverKpis, filterHandovers, handoverExportRows } from '../lib/vehicleHandoverAnalytics'
import { handoverCheckSections, formatSpecValue } from '../lib/vehicleHandoverPdf'

const rows = [
  { id: 1, asset_no: 'TM1', handover_type: 'shift_change', receiver_decision: 'pending', fit_to_drive: true },
  { id: 2, asset_no: 'TM2', handover_type: 'to_workshop', receiver_decision: 'refused', receiver_note: 'Brakes', fit_to_drive: false, defects: [{ item: 'Brakes' }] },
  { id: 3, asset_no: 'TM3', handover_type: 'checkout' },
]

describe('register: acceptance and fitness', () => {
  it('counts pending, refused and unfit, and filters on them', () => {
    const k = handoverKpis(rows)
    expect(k).toMatchObject({ pendingAcceptance: 1, refused: 1, unfit: 1 })
    expect(filterHandovers(rows, { decision: 'refused' }).map((r) => r.id)).toEqual([2])
    expect(filterHandovers(rows, { unfitOnly: true }).map((r) => r.id)).toEqual([2])
  })

  it('reads N/A (null) when no row carries the new columns', () => {
    expect(handoverKpis([rows[2]])).toMatchObject({ pendingAcceptance: null, refused: null, unfit: null })
  })

  it('exports the new fields', () => {
    const out = handoverExportRows(rows)
    expect(out[1]).toMatchObject({ handover_type: 'To workshop', fit_to_drive: 'No', receiver_decision: 'Refused', defects: 'Brakes' })
    expect(out[2]).toMatchObject({ handover_type: 'Check-out', receiver_decision: '' })
  })
})

describe('PDF: handover checks section', () => {
  it('prints the facts and the tables for a full row', () => {
    const { facts, tables } = handoverCheckSections({
      receiver_decision: 'accepted_with_notes', shift: 'night', adblue_pct: 35, fit_to_drive: false,
      checklist: [{ key: 'horn', item: 'Horn', result: 'defect', note: 'Weak' }, { key: 'mirrors', item: 'Mirrors', result: 'ok' }],
      equipment: [{ key: 'fire_extinguisher', item: 'Fire extinguisher', present: true, expiry: '2020-01-01' }],
      documents: [{ key: 'insurance', item: 'Insurance', present: false }],
      defects: [{ item: 'Horn', note: 'Weak' }],
    }, new Date('2026-11-28'))
    expect(Object.fromEntries(facts)).toMatchObject({ Shift: 'Night', AdBlue: '35%', 'Fit to drive': 'No', 'Receiver decision': 'Accepted with notes' })
    expect(tables.map((t) => t.title)).toEqual(['Walk-around checklist (1 OK, 1 defect, 0 N/A)', 'Equipment', 'Documents', 'Defects'])
    expect(tables[1].body[0][3]).toMatch(/expired/)
  })

  it('prints nothing extra for an old row, and labels the new types', () => {
    expect(handoverCheckSections({ handover_type: 'checkout' })).toEqual({ facts: [], tables: [] })
    expect(formatSpecValue('handover_type', 'yard_out')).toBe('Yard out')
    expect(formatSpecValue('handover_type', 'checkout')).toBe('Check-out')
  })
})
