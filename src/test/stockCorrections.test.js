import { describe, it, expect } from 'vitest'
import {
  correctionDiff, diffTone, correctionPhotoRefs, locationChain, lastMovedAt,
  buildItemLocationRows, filterCorrections, canDecideCorrection, movementTypeLabel,
} from '../lib/inventory/stockCorrections'

describe('stockCorrections', () => {
  it('signed difference, null when a side is unknown', () => {
    expect(correctionDiff({ current_qty: 8, proposed_qty: 6 })).toBe(-2)
    expect(correctionDiff({ current_qty: '4', proposed_qty: '4.5' })).toBe(0.5)
    expect(correctionDiff({ current_qty: null, proposed_qty: 6 })).toBeNull()
    expect(diffTone(-2)).toBe('bad'); expect(diffTone(3)).toBe('good'); expect(diffTone(0)).toBe('muted'); expect(diffTone(null)).toBe('muted')
  })

  it('storage paths become tyre-photos refs; refs and junk handled', () => {
    expect(correctionPhotoRefs(['org/stock_corrections/u/1.jpg', 'tp-storage://x/y.jpg', '', null, { path: '/a.jpg' }]))
      .toEqual(['tp-storage://tyre-photos/org/stock_corrections/u/1.jpg', 'tp-storage://x/y.jpg', 'tp-storage://tyre-photos/a.jpg'])
    expect(correctionPhotoRefs(null)).toEqual([])
  })

  it('walks parents to the root and stops on a cycle or a missing parent', () => {
    const by = new Map([
      ['w', { id: 'w', code: 'NHC', parent_id: null }], ['r', { id: 'r', code: 'R1', parent_id: 'w' }],
      ['b', { id: 'b', code: 'B1', parent_id: 'r' }], ['x', { id: 'x', parent_id: 'y' }], ['y', { id: 'y', parent_id: 'x' }],
      ['o', { id: 'o', parent_id: 'gone' }],
    ])
    expect(locationChain('b', by).map((l) => l.id)).toEqual(['w', 'r', 'b'])
    expect(locationChain('x', by).length).toBe(2)
    expect(locationChain('o', by).map((l) => l.id)).toEqual(['o'])
    expect(locationChain(null, by)).toEqual([])
  })

  it('last moved is the newest of receipt, issue and update', () => {
    expect(lastMovedAt({ last_receipt_at: '2026-01-02T00:00:00Z', last_issue_at: '2026-03-01T00:00:00Z', updated_at: '2026-02-01T00:00:00Z' }))
      .toBe('2026-03-01T00:00:00.000Z')
    expect(lastMovedAt({})).toBeNull()
  })

  it('builds site / store / bin rows with a total', () => {
    const locs = [
      { id: 'w', code: 'NHC-WH', name: 'NHC store', parent_id: null, site: 'NHC', location_type: 'warehouse' },
      { id: 'b', code: 'A1', name: 'A1', parent_id: 'w', location_type: 'bin' },
    ]
    const { rows, total } = buildItemLocationRows([
      { id: '1', site: 'NHC', location_id: 'b', qty_on_hand: 6, condition: 'new' },
      { id: '2', site: 'NHC', location_id: 'w', qty_on_hand: 2.5 },
      { id: '3', site: 'AMAALA', location_id: null, qty_on_hand: 1 },
    ], locs)
    expect(total).toBe(9.5)
    expect(rows.map((r) => [r.site, r.store, r.bin])).toEqual([
      ['AMAALA', '', ''], ['NHC', 'NHC-WH NHC store', ''], ['NHC', 'NHC-WH NHC store', 'A1'],
    ])
  })

  it('scope filter and who may decide', () => {
    const rows = [{ country: 'KSA', site: 'NHC' }, { country: 'UAE', site: 'DXB' }, { country: null, site: 'NHC' }]
    expect(filterCorrections(rows, { country: 'KSA' }).length).toBe(2)
    expect(filterCorrections(rows, { country: 'All', site: 'NHC' }).length).toBe(2)
    const r = { status: 'submitted', requested_by: 'u1', mine: false }
    expect(canDecideCorrection(r, { canApprove: true, userId: 'u2' })).toBe(true)
    expect(canDecideCorrection(r, { canApprove: true, userId: 'u1' })).toBe(false)
    expect(canDecideCorrection({ ...r, mine: true }, { canApprove: true, userId: 'u2' })).toBe(false)
    expect(canDecideCorrection(r, { canApprove: false, userId: 'u2' })).toBe(false)
    expect(canDecideCorrection({ ...r, status: 'approved' }, { canApprove: true, userId: 'u2' })).toBe(false)
  })

  it('movement type label never shows a raw key', () => {
    const t = (k) => ({ 'stock.movementTypes.issue': 'Issue' }[k] || k)
    expect(movementTypeLabel(t, 'issue')).toBe('Issue')
    expect(movementTypeLabel(t, 'count_adjustment')).toBe('count adjustment')
    expect(movementTypeLabel(t, '')).toBe('')
  })
})
