import { beforeEach, describe, it, expect, vi } from 'vitest'
import { createFakeDb, line } from './materialIssueFakeDb'

const h = vi.hoisted(() => ({ db: null }))
vi.mock('../lib/supabase', () => ({ supabase: { from: (t) => h.db.from(t) } }))

import { listSlipsFromConsumption, TRIM_SPACE_CHARS, IN_LIST_MAX_ENCODED } from '../lib/api/materialIssue'
import { groupLinesIntoSlips, slipFilterOptions, slipKey } from '../lib/materialIssue'

const march = { country: 'All', from: '2026-03-01', to: '2026-03-31' }
const numbers = (r) => r.slips.map((s) => s.issueNumber)

beforeEach(() => { h.db = createFakeDb() })

describe('the register shows every visible line of each slip', () => {
  it('returns every line of a slip when a search matches only one of them', async () => {
    h.db.reset([
      line({ item_description: 'Oil filter', line_cost: 10 }),
      line({ item_description: 'Brake pad', line_cost: 90 }),
      line({ issue_number: 'GC/MIS/0002/0326', item_description: 'Hose' }),
    ])
    const r = await listSlipsFromConsumption({ ...march, search: 'brake' })
    expect(numbers(r)).toEqual(['GC/MIS/0001/0326'])
    expect(r.slips[0].lineCount).toBe(2)
    expect(r.slips[0].bookedValue).toBe(100)
    expect(r.lines).toHaveLength(2)
    expect(r.truncated).toBe(false)
  })

  it('returns lines outside the date window, site and store, and does not filter the line read', async () => {
    h.db.reset([
      line({ site: 'NHC', store_code: 'ST-1' }),
      line({ event_date: '2026-01-02', site: 'DIRIYAH', store_code: 'ST-2' }),
    ])
    const r = await listSlipsFromConsumption({ ...march, site: 'NHC', store: 'ST-1' })
    expect(r.slips).toHaveLength(1)
    expect(r.slips[0].lineCount).toBe(2)
    expect(r.slips[0].date).toBe('2026-01-02')
    const reads = h.db.lineReads()
    expect(reads).toHaveLength(1)
    expect(reads[0].steps.map((s) => s[0])).toEqual(['select', 'filter', 'order', 'order', 'range'])
    expect(reads[0].steps[1].slice(1)).toEqual(['issue_number', 'in', '("GC/MIS/0001/0326")'])
    expect(reads[0].steps.filter((s) => s[0] === 'order').map((s) => s[1])).toEqual(['event_date', 'id'])
  })

  it('keeps the same number in two countries as two slips', async () => {
    h.db.reset([line({ country: 'KSA' }), line({ country: 'UAE', currency: 'AED' }), line({ country: 'UAE', currency: 'AED' })])
    const r = await listSlipsFromConsumption(march)
    expect(r.slips.map((s) => [s.country, s.lineCount]).sort()).toEqual([['KSA', 1], ['UAE', 2]])
    expect(h.db.lineReads()).toHaveLength(1)
  })

  it('throws instead of returning a partial register when a line read fails', async () => {
    h.db.reset([line(), line({ country: 'UAE' })])
    h.db.failWhen = (q) => (q.steps.some((s) => s[0] === 'filter' && s[2] === 'in')
      ? { code: '57014', message: 'canceling statement due to statement timeout' } : null)
    await expect(listSlipsFromConsumption(march)).rejects.toMatchObject({ code: '57014' })
  })

  it('throws when the stored spellings cannot be read', async () => {
    h.db.reset([line()])
    h.db.failWhen = (q) => (q.steps.some((s) => s[0] === 'filter' && s[2] === 'match')
      ? { code: '57014', message: 'canceling statement due to statement timeout' } : null)
    await expect(listSlipsFromConsumption(march)).rejects.toMatchObject({ code: '57014' })
    expect(h.db.lineReads()).toHaveLength(0)
  })

  it('is not blocked by many padded or lower-case numbers on other slips', async () => {
    h.db.reset([line(), ...Array.from({ length: 60001 }, () => line({ issue_number: 'x ', event_date: '2026-01-01' }))])
    const r = await listSlipsFromConsumption(march)
    expect(numbers(r)).toEqual(['GC/MIS/0001/0326'])
    expect(h.db.lineReads()[0].steps[1][3]).toBe('("GC/MIS/0001/0326")')
  }, 30000)

  it('refuses the load when a line arrives in a new spelling while it is loading', async () => {
    h.db.reset([line({ issue_number: 'A' })])
    let added = false
    h.db.failWhen = (q) => {
      if (!added && q.steps.some((s) => s[0] === 'filter' && s[2] === 'in')) {
        added = true
        h.db.rows.push(line({ issue_number: ' a ' }))
      }
      return null
    }
    await expect(listSlipsFromConsumption(march)).rejects.toThrow('Try again')
    // The next load asks for both spellings and succeeds.
    const r = await listSlipsFromConsumption(march)
    expect(r.slips[0].lineCount).toBe(2)
  })

  it('stops before a slip with a spelling too long to ask for, so no older slip jumps ahead', async () => {
    h.db.reset([
      line({ issue_number: 'A', event_date: '2026-03-10' }),
      line({ issue_number: 'B', event_date: '2026-03-09' }),
      line({ issue_number: `b${'\t'.repeat(2100)}`, event_date: '2026-01-01' }),
      line({ issue_number: 'C', event_date: '2026-03-08' }),
    ])
    const r = await listSlipsFromConsumption(march)
    expect(numbers(r)).toEqual(['A'])
    expect(r.truncated).toBe(true)
    for (const q of h.db.lineReads()) expect(q.steps[1][3]).toBe('("A")')
  })

  it('fails plainly when the newest slip number is too long to ask for', async () => {
    h.db.reset([
      line({ issue_number: '/'.repeat(2100), event_date: '2026-03-10' }),
      line({ issue_number: 'C', event_date: '2026-03-08' }),
    ])
    await expect(listSlipsFromConsumption(march)).rejects.toThrow('too long to read')
    expect(h.db.lineReads()).toHaveLength(0)
  })

  it('does not let another country with the same number hide a readable slip', async () => {
    h.db.reset([
      line({ issue_number: 'A', country: 'KSA' }),
      line({ issue_number: ' a ', country: 'KSA', event_date: '2026-01-01' }),
      line({ issue_number: `a${'\t'.repeat(2100)}`, country: 'UAE', event_date: '2026-01-01' }),
    ])
    const r = await listSlipsFromConsumption(march)
    expect(r.slips.map((s) => [s.country, s.lineCount])).toEqual([['KSA', 2]])
    expect(r.truncated).toBe(false)
    expect(h.db.lineReads()[0].steps[1][3]).toBe('("A"," a ")')
  })

  it('keeps each list within the URL length limit and the header from the newest line', async () => {
    const long = Array.from({ length: 100 }, (_, i) => `${String(999 - i)}/${'/'.repeat(300)}`)
    h.db.reset([
      ...long.map((issue_number) => line({ issue_number, site: 'CANONICAL' })),
      // A lower-case spelling of the newest slip, newer than its other line and
      // sent in a later list.
      line({ issue_number: ` ${long[0]}`, site: 'NEWER', event_date: '2026-03-20' }),
    ])
    const r = await listSlipsFromConsumption(march)
    expect(r.slips).toHaveLength(100)
    expect(r.slips[0].lineCount).toBe(2)
    expect(r.slips[0].site).toBe('NEWER')
    const reads = h.db.lineReads()
    expect(reads.length).toBeGreaterThan(1)
    for (const q of reads) {
      const list = q.steps[1][3]
      expect(new URLSearchParams({ v: list }).toString().length).toBeLessThanOrEqual(IN_LIST_MAX_ENCODED + 10)
    }
  })

  it('asks for exact stored spellings, never a pattern per batch', async () => {
    h.db.reset([line({ issue_number: 'A' }), line({ issue_number: ' a\t', event_date: '2026-01-01' })])
    const r = await listSlipsFromConsumption(march)
    expect(r.slips[0].lineCount).toBe(2)
    // Once before the line reads and once to confirm nothing new arrived.
    expect(h.db.spellingReads()).toHaveLength(2)
    expect(h.db.lineReads()[0].steps[1].slice(1)).toEqual(['issue_number', 'in', '("A"," a\t")'])
  })

  it('returns a newest slip larger than max whole, marks truncated and stops', async () => {
    h.db.reset([
      line({ issue_number: 'A', event_date: '2026-03-10' }),
      line({ issue_number: 'A', event_date: '2026-01-01' }),
      line({ issue_number: 'A', event_date: '2026-01-01' }),
      line({ issue_number: 'B', event_date: '2026-03-09' }),
    ])
    const r = await listSlipsFromConsumption({ ...march, max: 2 })
    expect(numbers(r)).toEqual(['A'])
    expect(r.slips[0].lineCount).toBe(3)
    expect(r.lines).toHaveLength(3)
    expect(r.truncated).toBe(true)
  })

  it('never cuts a slip at the cap and keeps newest-first order across countries', async () => {
    h.db.reset([
      // Newest by its matched line, although its document date is the oldest.
      line({ issue_number: 'A', country: 'KSA', event_date: '2026-03-10' }),
      line({ issue_number: 'A', country: 'KSA', event_date: '2026-01-01' }),
      line({ issue_number: 'B', country: 'UAE', event_date: '2026-03-09' }),
      line({ issue_number: 'C', country: 'KSA', event_date: '2026-03-08' }),
      ...[1, 2, 3, 4].map(() => line({ issue_number: 'C', country: 'KSA', event_date: '2026-01-05' })),
      line({ issue_number: 'D', country: 'UAE', event_date: '2026-03-07' }),
    ])
    const r = await listSlipsFromConsumption({ ...march, max: 4 })
    // C would pass the cap; D is older and would fit, but must not jump ahead.
    expect(numbers(r)).toEqual(['A', 'B'])
    expect(r.slips.map((s) => s.lineCount)).toEqual([2, 1])
    expect(r.lines).toHaveLength(3)
    expect(r.truncated).toBe(true)
  })

  it('reads batches of 100 identities in order and fetches none after the cap', async () => {
    const rows = []
    for (let i = 0; i < 150; i += 1) {
      const n = String(999 - i)
      rows.push(line({ issue_number: n, event_date: '2026-03-10', id: `b${n}` }))
      rows.push(line({ issue_number: n, event_date: '2026-01-01' }))
    }
    h.db.reset(rows)
    const all = await listSlipsFromConsumption({ ...march, max: 1000 })
    expect(numbers(all)).toEqual(Array.from({ length: 150 }, (_, i) => String(999 - i)))
    expect(all.truncated).toBe(false)
    expect(h.db.lineReads()).toHaveLength(2)

    h.db.reset(rows)
    const capped = await listSlipsFromConsumption({ ...march, max: 150 })
    expect(capped.slips).toHaveLength(75)
    expect(capped.lines).toHaveLength(150)
    expect(capped.truncated).toBe(true)
    expect(h.db.lineReads()).toHaveLength(1)
  })

  it('joins lines whose number or country differ only in case or surrounding space', async () => {
    h.db.reset([
      line({ issue_number: 'GC/MIS/0007/0326' }),
      ...[' gc/mis/0007/0326 ', '\tGC/Mis/0007/0326', 'GC/MIS/0007/0326 ', '﻿GC/MIS/0007/0326　']
        .map((issue_number) => line({ issue_number, event_date: '2026-01-01' })),
      line({ issue_number: 'GC/MIS/0007/0326', country: ' ksa ', event_date: '2026-01-01' }),
      line({ issue_number: 'GC/MIS/0007/03260', event_date: '2026-01-01' }),
    ])
    const r = await listSlipsFromConsumption({ ...march, country: 'KSA' })
    expect(r.slips).toHaveLength(1)
    expect(r.slips[0].lineCount).toBe(6)
  })

  it('treats a missing and a blank country as one slip', async () => {
    h.db.reset([
      line({ country: null }),
      line({ country: '  ', event_date: '2026-01-01' }),
      line({ country: 'KSA', event_date: '2026-01-01' }),
    ])
    const r = await listSlipsFromConsumption(march)
    expect(r.slips).toHaveLength(1)
    expect(r.slips[0].lineCount).toBe(2)
  })

  it('sends a number holding quotes, commas, brackets and backslashes as data', async () => {
    const odd = 'A,1"(X)*?[2]{3}|^$\\-.'
    h.db.reset([
      line({ issue_number: odd }),
      line({ issue_number: odd, event_date: '2026-01-01' }),
      line({ issue_number: 'A', event_date: '2026-01-01' }),
    ])
    const r = await listSlipsFromConsumption(march)
    expect(numbers(r)).toEqual([odd])
    expect(r.slips[0].lineCount).toBe(2)
  })
})

describe('slip identity', () => {
  const expected = [
    0x9, 0xa, 0xb, 0xc, 0xd, 0x20, 0xa0, 0x1680,
    0x2000, 0x2001, 0x2002, 0x2003, 0x2004, 0x2005, 0x2006, 0x2007, 0x2008, 0x2009, 0x200a,
    0x2028, 0x2029, 0x202f, 0x205f, 0x3000, 0xfeff,
  ]

  it('looks for padding with exactly what String.trim() removes', () => {
    expect([...TRIM_SPACE_CHARS].map((c) => c.codePointAt(0))).toEqual(expected)
    for (const c of TRIM_SPACE_CHARS) expect(c.trim()).toBe('')
    const trimmed = []
    for (let code = 0; code <= 0xffff; code += 1) {
      if (String.fromCharCode(code).trim() === '') trimmed.push(code)
    }
    expect(trimmed).toEqual(expected)
  })

  it('folds ASCII letters only, so sharp s and SS stay different', async () => {
    expect(slipKey('ksa', ' gc/mis/1 ')).toBe(slipKey('KSA', 'GC/MIS/1'))
    expect(slipKey('KSA', 'GC/ß')).not.toBe(slipKey('KSA', 'GC/SS'))
    expect(slipKey('ß', 'GC/1')).not.toBe(slipKey('SS', 'GC/1'))
    const rows = [
      line({ issue_number: 'GC/ß' }), line({ issue_number: 'GC/SS' }),
      line({ issue_number: 'N', country: 'ß' }), line({ issue_number: 'N', country: 'SS' }),
    ]
    expect(groupLinesIntoSlips(rows)).toHaveLength(4)
    h.db.reset(rows)
    const r = await listSlipsFromConsumption(march)
    expect(r.slips.map((s) => s.lineCount)).toEqual([1, 1, 1, 1])
  })

  it('offers the sites and stores of every line, falling back to the slip fields', () => {
    const [slip] = groupLinesIntoSlips([
      line({ site: 'NHC', store_code: 'ST-1' }),
      line({ site: ' DIRIYAH ', store_code: 'ST-9' }),
    ])
    const options = slipFilterOptions([slip, { site: 'JED', storeCode: 'ST-J', lines: [] }])
    expect(options.sites).toEqual([' DIRIYAH ', 'JED', 'NHC'])
    expect(options.stores).toEqual(['ST-1', 'ST-9', 'ST-J'])
  })

  it('finds the slip again for every site and store it offers, padded ones included', async () => {
    h.db.reset([
      line({ site: 'NHC', store_code: 'ST-1' }),
      line({ site: ' DIRIYAH ', store_code: 'ST-2\t' }),
    ])
    const first = await listSlipsFromConsumption(march)
    const options = slipFilterOptions(first.slips)
    expect(options.stores).toHaveLength(2)
    for (const site of options.sites) {
      expect((await listSlipsFromConsumption({ ...march, site })).slips[0]?.lineCount).toBe(2)
    }
    for (const store of options.stores) {
      expect((await listSlipsFromConsumption({ ...march, store })).slips[0]?.lineCount).toBe(2)
    }
  })
})
