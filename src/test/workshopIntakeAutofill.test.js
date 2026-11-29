import { describe, it, expect } from 'vitest'
import {
  openItemsByAsset, applyAutoFill, lockedByItem, toPayload, fleetGaps, profileSites, personMatches, rosterProblem,
  validateRow, blankRow, SHEET_COLUMNS, PAYLOAD_KEYS,
} from '../lib/workshopStatus/intake'

const now = new Date('2026-11-29T08:00:00Z')

describe('open items', () => {
  it('orders newest first and drops closed items and converted repair requests', () => {
    const m = openItemsByAsset({
      repairs: [
        { id: 1, asset_no: 'tm410', rfr_no: 'RFR-1', fault_category: 'Brakes', description: 'noise', priority: 'high', status: 'submitted', reported_at: '2026-11-20T00:00:00Z' },
        { id: 2, asset_no: 'TM410', rfr_no: 'RFR-2', status: 'rejected', reported_at: '2026-11-28T00:00:00Z' },
        { id: 3, asset_no: 'TM410', rfr_no: 'RFR-3', status: 'acknowledged', work_order_no: 'JC-9', reported_at: '2026-11-27T00:00:00Z' },
      ],
      actions: [{ id: 'a', asset_no: 'TM410', title: 'Tyre flat', priority: 'High', status: 'Open', created_at: '2026-11-25T00:00:00Z' },
        { id: 'b', asset_no: 'TM410', title: 'old', status: 'Closed', created_at: '2026-11-26T00:00:00Z' }],
      workOrders: [{ id: 'w', asset_no: 'TM410', work_order_no: 'JC-9', work_type: 'Repair', priority: 'Medium', status: 'In Progress', description: 'Cable', opened_at: '2026-11-16T00:00:00Z' },
        { id: 'x', asset_no: 'TM410', work_order_no: 'JC-1', status: 'Closed', opened_at: '2026-11-28T00:00:00Z' }],
    })
    const list = m.get('TM410')
    expect(list.map((i) => i.id)).toEqual(['ca:a', 'rr:1', 'wo:w'])
    expect(list[1]).toMatchObject({ source: 'repair_request', ref: 'RFR-1', complaint: 'Brakes: noise', priority: 'High', work_type: 'Repair' })
    expect(list[2]).toMatchObject({ job_card_ref: 'JC-9', work_type: 'Repair' })
    expect(list[0].work_type).toBe('') // a defect does not invent a work type
  })
  it('ignores an unknown work type or priority instead of sending it', () => {
    const m = openItemsByAsset({ workOrders: [{ id: 'w', asset_no: 'A1', work_order_no: 'J', work_type: 'Weird', priority: 'urgent', status: 'Open' }] })
    expect(m.get('A1')[0]).toMatchObject({ work_type: '', priority: '' })
  })
})

describe('auto-fill', () => {
  const fleetRow = { site: 'Diriyah-G2', registration_no: '7647 HRA', vehicle_type: 'TR-MIXER' }
  const item = { id: 'wo:w', source: 'work_order', ref: 'JC-9', complaint: 'Cable', job_card_ref: 'JC-9', work_type: 'Repair', priority: 'Medium' }
  it('fills site, time and the open item; the item fields lock', () => {
    const r = applyAutoFill({ ...blankRow(() => 'k'), asset_no: 'TM410' }, { fleetRow, item, now })
    expect(r).toMatchObject({ site: 'DIRIYAH-G2', complaint: 'Cable', job_card_ref: 'JC-9', work_type: 'Repair', priority: 'Medium', item: { source: 'work_order', ref: 'JC-9' } })
    expect(r.production_out_at).toMatch(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/)
    expect(lockedByItem(r, 'complaint')).toBe(true)
    expect(lockedByItem(r, 'remarks')).toBe(false)
  })
  it('choosing "none" clears the item fields for typing', () => {
    const r = applyAutoFill(applyAutoFill({ ...blankRow(() => 'k'), asset_no: 'TM410' }, { fleetRow, item, now }), { item: null })
    expect(r).toMatchObject({ item: null, complaint: '', job_card_ref: '' })
    expect(lockedByItem(r, 'complaint')).toBe(false)
  })
  it('sends the site only when it was moved away from the register site', () => {
    const reg = new Map([['TM410', 'DIRIYAH-G2']])
    const same = toPayload([{ source_key: 'a', asset_no: 'TM410', site: 'diriyah-g2', complaint: 'x' }], { now, registerSites: reg })[0]
    expect(same).not.toHaveProperty('site')
    const moved = toPayload([{ source_key: 'a', asset_no: 'TM410', site: 'nhc', complaint: 'x', item: { id: 1 }, siteChanged: true, filledFor: 'TM410' }], { now, registerSites: reg })[0]
    expect(moved.site).toBe('NHC')
    expect(Object.keys(moved).filter((k) => !['source_key', 'client_entered_at'].includes(k)).every((k) => PAYLOAD_KEYS.includes(k))).toBe(true)
  })
  it('refuses a site outside the site register', () => {
    expect(validateRow({ asset_no: 'TM1', site: 'MOON' }, { sites: new Set(['NHC']) }).site).toBe('siteUnknown')
    expect(validateRow({ asset_no: 'TM1', site: 'nhc' }, { sites: new Set(['NHC']) }).site).toBeUndefined()
  })
  it('only the asset code is a required typed column', () => {
    expect(SHEET_COLUMNS.filter((c) => c.required).map((c) => c.key)).toEqual(['asset_no'])
    expect(SHEET_COLUMNS.find((c) => c.key === 'make').auto).toBe(true)
  })
})

describe('fleet gaps', () => {
  it('lists active vehicles with no plate or no type', () => {
    const g = fleetGaps([{ asset_no: 'B', registration_no: '', vehicle_type: 'X' }, { asset_no: 'A', registration_no: 'P', vehicle_type: null }, { asset_no: 'C', registration_no: 'P', vehicle_type: 'T' }])
    expect(g.map((r) => [r.asset_no, r.missing])).toEqual([['A', 'type'], ['B', 'plate']])
  })
})

describe('roster', () => {
  const reg = ['NHC', 'DHAHBAN', 'RED SEA']
  it('takes the sites from the profile, kept to the site register', () => {
    expect(profileSites({ site: 'dhahban', sites: ['NHC', 'MOON'] }, reg)).toEqual({ all: false, sites: ['NHC', 'DHAHBAN'], unknown: ['MOON'] })
    expect(profileSites({ site: '', sites: ['ALL'] }, reg)).toMatchObject({ all: true, sites: [] })
  })
  it('finds a person by name, username or employee code', () => {
    const p = { name: 'Ali Khan', username: 'akhan', employee_id: '10012595' }
    expect(personMatches(p, '1001259')).toBe(true)
    expect(personMatches(p, 'AKH')).toBe(true)
    expect(personMatches(p, 'zzz')).toBe(false)
  })
  it('validates the person and every site before saving', () => {
    const people = [{ id: 'u1' }]
    expect(rosterProblem({ userId: '', sites: ['NHC'] }, { people, registerNames: reg })).toBe('pickPerson')
    expect(rosterProblem({ userId: 'u9', sites: ['NHC'] }, { people, registerNames: reg })).toBe('personUnknown')
    expect(rosterProblem({ userId: 'u1', sites: [] }, { people, registerNames: reg })).toBe('pickSites')
    expect(rosterProblem({ userId: 'u1', sites: ['MOON'] }, { people, registerNames: reg })).toBe('siteUnknown')
    expect(rosterProblem({ userId: 'u1', sites: ['NHC', 'RED SEA'] }, { people, registerNames: reg })).toBeNull()
  })
})
