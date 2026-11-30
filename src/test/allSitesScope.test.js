// "All sites" is the value 'all' on screen. It must never reach the database as
// a site name: no site filter on reads, no site on writes.
import { describe, it, expect, vi, beforeEach } from 'vitest'

const filters = []
const rpcCalls = []
function builder(table) {
  const b = {}
  for (const m of ['select', 'order', 'limit', 'in', 'not', 'gt', 'gte', 'is', 'ilike', 'maybeSingle', 'range']) b[m] = () => b
  b.eq = (col, value) => { filters.push({ table, col, value }); return b }
  b.then = (res, rej) => Promise.resolve({ data: [], error: null }).then(res, rej)
  return b
}
vi.mock('../lib/api/_client', async () => {
  const actual = await vi.importActual('../lib/api/_client')
  return {
    ...actual,
    supabase: {
      from: (table) => builder(table),
      rpc: (fn, args) => { rpcCalls.push({ fn, args }); return Promise.resolve({ data: { rfq_no: 'RFQ-1' }, error: null }) },
    },
    applyCountry: (q) => q,
  }
})

const { namedSite } = await import('../lib/inventory/stockReconcile')
const { loadStockReconcile, loadUnmatchedReview } = await import('../lib/api/stockReconcile')
const {
  listRfqs, listBackorders, listEmergencyPurchases, listReturnableReceipts, listSupplierReturns, createRfq,
} = await import('../lib/api/procurementDepth')

const siteFilters = () => filters.filter((f) => f.col === 'site')

beforeEach(() => { filters.length = 0; rpcCalls.length = 0 })

describe('namedSite', () => {
  it('answers null for "All sites" and for an empty value', () => {
    for (const v of ['all', 'ALL', ' All ', '', '   ', null, undefined]) expect(namedSite(v)).toBeNull()
  })

  it('keeps a real site, including one whose name only contains "all"', () => {
    expect(namedSite('NHC')).toBe('NHC')
    expect(namedSite('  Dhahban ')).toBe('Dhahban')
    expect(namedSite('ALLIANCE YARD')).toBe('ALLIANCE YARD')
  })
})

const reads = [
  ['loadStockReconcile', (site) => loadStockReconcile({ country: 'KSA', site }), 'NHC'],
  ['loadUnmatchedReview', (site) => loadUnmatchedReview({ country: 'KSA', site }), 'NHC'],
  ['listRfqs', (site) => listRfqs({ country: 'KSA', site }), 'NHC'],
  ['listBackorders', (site) => listBackorders({ country: 'KSA', site }), 'NHC'],
  ['listEmergencyPurchases', (site) => listEmergencyPurchases({ country: 'KSA', site }), 'NHC'],
  ['listReturnableReceipts', (site) => listReturnableReceipts({ country: 'KSA', site }), 'NHC'],
  ['listSupplierReturns', (site) => listSupplierReturns({ country: 'KSA', site }), 'NHC'],
]

describe.each(reads)('%s', (_name, call, expected) => {
  it('adds no site filter for "All sites"', async () => {
    await call('all')
    expect(siteFilters()).toEqual([])
  })

  it('still filters on a chosen site', async () => {
    await call('NHC')
    expect(siteFilters().map((f) => f.value)).toEqual([expected])
  })
})

describe('createRfq', () => {
  const base = { country: 'KSA', lines: [{ description: 'Filter', qty: 2 }], supplierIds: ['s1'] }

  it('saves no site for "All sites"', async () => {
    await createRfq({ ...base, site: 'all' }, 'k1')
    expect(rpcCalls).toHaveLength(1)
    expect(rpcCalls[0].fn).toBe('inv_rfq_create')
    expect(rpcCalls[0].args.p_payload.site).toBeNull()
  })

  it('saves a chosen site', async () => {
    await createRfq({ ...base, site: 'NHC' }, 'k2')
    expect(rpcCalls[0].args.p_payload.site).toBe('NHC')
  })
})
