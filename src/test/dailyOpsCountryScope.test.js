import { describe, it, expect, vi } from 'vitest'

// Daily Ops: inspections and the day's fitment count follow the country
// picker (server-side, null-safe applyCountry: own rows + NULL-country rows).

const calls = vi.hoisted(() => [])
vi.mock('../lib/api/_client', async (importOriginal) => {
  const actual = await importOriginal()
  const builder = (table) => {
    const rec = { table, ops: [] }
    calls.push(rec)
    const b = {}
    for (const op of ['select', 'gte', 'lte', 'order', 'range', 'or', 'eq']) {
      b[op] = (...args) => { rec.ops.push([op, ...args]); return b }
    }
    b.then = (res) => res({ data: [], error: null })
    return b
  }
  return {
    ...actual,
    supabase: { from: (t) => builder(t) },
    fetchAllPages: async (fn) => { await fn(0, 999); return { data: [], error: null, truncated: false } },
  }
})

const api = await import('../lib/api/dailyOps.js')

const opsFor = (table) => calls.filter((c) => c.table === table).at(-1).ops

describe('Daily Ops country scope', () => {
  it('inspections are filtered by the chosen country', async () => {
    await api.listDailyInspections({ thirtyDaysAgo: '2026-10-01', wEnd: '2026-10-31', country: 'UAE' })
    const ops = opsFor('inspections')
    expect(ops).toContainEqual(['or', 'country.eq.UAE,country.is.null'])
    expect(ops.find((o) => o[0] === 'select')[1]).toContain('country')
  })

  it('fitments select country and are filtered by it', async () => {
    await api.listDailyTyreFitments({ thirtyDaysAgo: '2026-10-01', date: '2026-10-31', country: 'Egypt' })
    const ops = opsFor('tyre_records')
    expect(ops).toContainEqual(['or', 'country.eq.Egypt,country.is.null'])
    expect(ops.find((o) => o[0] === 'select')[1]).toContain('country')
  })

  it('All applies no country predicate', async () => {
    await api.listDailyInspections({ thirtyDaysAgo: '2026-10-01', wEnd: '2026-10-31', country: 'All' })
    expect(opsFor('inspections').some((o) => o[0] === 'or')).toBe(false)
  })
})
