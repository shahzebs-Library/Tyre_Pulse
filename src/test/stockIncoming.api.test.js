import { describe, it, expect, vi, beforeEach } from 'vitest'

// A small stand-in for PostgREST: it applies the filters the query sends,
// including an inner embed's status filter, then the limit or range.
const db = vi.hoisted(() => ({ tables: {} }))
vi.mock('../lib/supabase', () => ({
  supabase: {
    from(table) {
      const q = { select: '', filters: [], from: 0, to: Infinity }
      const b = {
        select(s) { q.select = s; return b },
        eq(col, v) { q.filters.push((r) => r[col] === v); return b },
        not(col, op, v) { const list = v.slice(1, -1).split(','); q.filters.push((r) => !list.includes(r[col])); return b },
        in(col, list) {
          const [alias, field] = col.split('.')
          // Without !inner PostgREST keeps the line and only empties the embed.
          if (q.select.includes(`${alias}:`) && q.select.includes('!inner')) q.filters.push((r) => list.includes(r[alias]?.[field]))
          return b
        },
        order() { return b },
        limit(n) { q.to = n - 1; return b },
        range(from, to) { q.from = from; q.to = to; return b },
        then(ok, fail) {
          const rows = (db.tables[table] || []).filter((r) => q.filters.every((f) => f(r)))
          return Promise.resolve({ data: rows.slice(q.from, Math.min(q.to + 1, q.from + 1000)), error: null }).then(ok, fail)
        },
      }
      return b
    },
  },
}))

import { loadStockIncoming } from '../lib/api/stockIncoming'

const line = (n, status, qty = 10) => ({ id: `t${String(n).padStart(5, '0')}`, item_id: 'i1', qty_dispatched: qty, qty_received: 0, qty_returned: 0, transfer: { status } })
const order = (n, status) => ({ id: `p${String(n).padStart(5, '0')}`, item_id: 'i1', qty_ordered: 2, qty_accepted: 0, status: 'open', po: { status } })

describe('loadStockIncoming', () => {
  beforeEach(() => { db.tables = {} })

  it('counts an active transfer and order behind 50 finished ones', async () => {
    db.tables.stock_transfer_lines = [...Array.from({ length: 50 }, (_, i) => line(i, 'received')), line(50, 'in_transit')]
    db.tables.purchase_order_lines = [...Array.from({ length: 50 }, (_, i) => order(i, 'Completed')), order(50, 'Ordered')]
    const r = await loadStockIncoming('i1')
    expect(r.onTheWay).toBe(10)
    expect(r.onOrder).toBe(2)
  })

  it('adds up more open lines than one page', async () => {
    db.tables.stock_transfer_lines = Array.from({ length: 1200 }, (_, i) => line(i, 'dispatched', 1))
    const r = await loadStockIncoming('i1')
    expect(r.onTheWay).toBe(1200)
  })
})
