import { describe, it, expect } from 'vitest'
import { buildIncoming, isOverdue } from '../lib/stockIncoming'
import { photoRefsOf, buildReconciliationRows } from '../lib/inventory/auditView'

const po = (status, expected) => ({ po_number: 'PO-1', status, order_date: '2026-11-01', expected_delivery: expected })

describe('buildIncoming', () => {
  it('counts what is still to arrive on open orders, soonest expected first', () => {
    const r = buildIncoming([
      { id: 'a', qty_ordered: 10, qty_accepted: 4, status: 'partial', po: po('Ordered', '2026-12-10') },
      { id: 'b', qty_ordered: 5, qty_accepted: 0, status: 'open', po: po('Approved', '2026-12-02') },
      { id: 'c', qty_ordered: 3, qty_accepted: 0, status: 'open', po: po('Approved', null) },
      { id: 'd', qty_ordered: 9, qty_accepted: 0, status: 'open', po: po('Draft', '2026-12-01') },
      { id: 'e', qty_ordered: 9, qty_accepted: 0, status: 'open', po: null },
      { id: 'f', qty_ordered: 9, qty_accepted: 9, status: 'open', po: po('Ordered', '2026-12-01') },
    ], [])
    expect(r.orders.map((o) => o.id)).toEqual(['b', 'a', 'c'])
    expect(r.onOrder).toBe(14)
    expect(r.nextExpected).toBe('2026-12-02')
    expect(r.orders[2].expectedDate).toBeNull()
  })

  it('counts units on the way and ignores finished transfers', () => {
    const r = buildIncoming([], [
      { id: 't1', qty_dispatched: 8, qty_received: 3, qty_returned: 1, transfer: { status: 'partially_received', dispatched_at: '2026-11-20T08:00:00Z' } },
      { id: 't2', qty_dispatched: 2, qty_received: 2, transfer: { status: 'completed' } },
    ])
    expect(r.transfers).toHaveLength(1)
    expect(r.onTheWay).toBe(4)
    expect(r.empty).toBe(false)
  })

  it('is empty when nothing is coming', () => {
    expect(buildIncoming([], []).empty).toBe(true)
  })

  it('flags a late expected date by day', () => {
    expect(isOverdue('2026-12-01', new Date('2026-12-02T10:00:00Z'))).toBe(true)
    expect(isOverdue('2026-12-02', new Date('2026-12-02T10:00:00Z'))).toBe(false)
    expect(isOverdue(null)).toBe(false)
  })
})

describe('count line photos', () => {
  it('reads string and object refs and drops junk', () => {
    expect(photoRefsOf(['tp-storage://tyre-photos/a.jpg', { ref: 'tp-storage://tyre-photos/b.jpg' }, '', null, 3]))
      .toEqual(['tp-storage://tyre-photos/a.jpg', 'tp-storage://tyre-photos/b.jpg'])
    expect(photoRefsOf(null)).toEqual([])
  })

  it('keeps every photo of every summed line on the reconciliation row', () => {
    const rows = buildReconciliationRows(
      [{ location_id: 'L', item_id: 'I', expected_qty: 5 }],
      [
        { location_id: 'L', item_id: 'I', counted_qty: 2, round: 1, counted_at: '2026-11-01', photos: ['p1'] },
        { location_id: 'L', item_id: 'I', counted_qty: 3, round: 1, counted_at: '2026-11-02', photos: ['p2', 'p1'] },
      ],
    )
    expect(rows[0].counted_qty).toBe(5)
    expect(rows[0].photos).toEqual(['p1', 'p2'])
  })
})
