import { describe, it, expect, vi, afterEach, beforeEach } from 'vitest'
import { createElement as el } from 'react'
import { render, screen, cleanup, fireEvent, waitFor, act } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { JOB_CARD_PRIORITIES } from '../lib/jobCard'
import {
  RFR_STATUSES, RFR_PRIORITIES, RFR_FAULT_CATEGORIES, RFR_TARGET_HOURS,
  RFR_STATUS_META, EMPTY_RFR_FILTERS,
  normalizeRfrStatus, canonRfrPriority, rfrStatusLabel, rfrStatusMeta,
  isOpenRfr, isTerminalRfrStatus,
  nextRfrStatuses, canTransitionRfr,
  rfrAgeHours, rfrAgeDays, hoursToAcknowledge, hoursToConvert,
  targetHoursFor, isRfrOverdue,
  parseRfrNo, rfrPeriod, dayKey, monthKey,
  filterRfrs, filterJobCardRfrs,
  summarizeRfrs, rfrConversionFunnel, byRfrGroup, timeToConvertBands,
  rfrMonthlyTrend, jobCardRfrView, summarizeJobCardRfrs,
  rfrExportRows, jobCardRfrExportRows, rfrFindings,
} from '../lib/repairRequests'

// One fixed clock for every case. The engine takes `now` explicitly precisely
// so a test and a render read the same number.
const NOW = Date.parse('2026-08-24T12:00:00.000Z')

const req = (over = {}) => ({
  id: over.id || 'r1',
  rfr_no: 'GC/RFR/0948/1225',
  asset_no: 'TM514',
  site: 'NHC',
  country: 'KSA',
  status: 'submitted',
  priority: 'Medium',
  fault_category: 'Hydraulics',
  description: 'Drum will not turn',
  reported_by_name: 'A. Khan',
  reported_at: '2026-08-24T08:00:00.000Z',
  ...over,
})

describe('vocabulary', () => {
  it('keeps RFR priorities a SUBSET of the job-card priorities', () => {
    // The mirror rule. A converted request carries its priority onto the card,
    // so a priority the card cannot express would be lost at exactly the moment
    // it matters (or rejected by the work_orders CHECK).
    for (const p of RFR_PRIORITIES) {
      expect(JOB_CARD_PRIORITIES).toContain(p)
    }
    expect(RFR_PRIORITIES.length).toBeGreaterThan(0)
  })

  it('gives every status a label and presentation metadata', () => {
    for (const s of RFR_STATUSES) {
      expect(RFR_STATUS_META[s]).toBeTruthy()
      expect(typeof RFR_STATUS_META[s].label).toBe('string')
      expect(RFR_STATUS_META[s].label.length).toBeGreaterThan(0)
    }
  })

  it('offers a target for every priority', () => {
    for (const p of RFR_PRIORITIES) {
      expect(Number.isFinite(RFR_TARGET_HOURS[p])).toBe(true)
    }
  })

  it('carries fault categories a concrete fleet actually uses', () => {
    expect(RFR_FAULT_CATEGORIES).toContain('Hydraulics')
    expect(RFR_FAULT_CATEGORIES).toContain('Drum / Mixer')
    expect(RFR_FAULT_CATEGORIES).toContain('Pump')
  })
})

describe('normalisation', () => {
  it('folds legacy and synonym tokens onto the canonical five', () => {
    expect(normalizeRfrStatus('SUBMITTED')).toBe('submitted')
    expect(normalizeRfrStatus('Under Review')).toBe('acknowledged')
    expect(normalizeRfrStatus('job card created')).toBe('converted')
    expect(normalizeRfrStatus('Declined')).toBe('rejected')
    expect(normalizeRfrStatus('canceled')).toBe('cancelled')
  })

  it('returns empty rather than guessing at an unknown status', () => {
    expect(normalizeRfrStatus('banana')).toBe('')
    expect(normalizeRfrStatus(null)).toBe('')
    expect(rfrStatusLabel('banana')).toBe('Not recorded')
    expect(rfrStatusMeta('banana')).toBeNull()
  })

  it('treats an unrecognised status as OPEN, never as done', () => {
    // A request nobody can classify is still a request somebody made. Hiding it
    // from the open queue is how it stops being answered.
    expect(isOpenRfr('banana')).toBe(true)
    expect(isOpenRfr('')).toBe(true)
    expect(isOpenRfr('submitted')).toBe(true)
    expect(isOpenRfr('acknowledged')).toBe(true)
    expect(isOpenRfr('converted')).toBe(false)
    expect(isTerminalRfrStatus('rejected')).toBe(true)
  })

  it('returns null for an unset priority instead of defaulting to Medium', () => {
    // Defaulting an unset priority into the busiest bucket would flatter every
    // response figure that keys off the target hours.
    expect(canonRfrPriority('')).toBeNull()
    expect(canonRfrPriority(null)).toBeNull()
    expect(canonRfrPriority('nonsense')).toBeNull()
    expect(canonRfrPriority('critical')).toBe('Critical')
    expect(canonRfrPriority('URGENT')).toBe('Critical')
    expect(canonRfrPriority('routine')).toBe('Low')
  })
})

describe('transitions', () => {
  it('allows only the legal next states', () => {
    expect(nextRfrStatuses('submitted')).toEqual(['acknowledged', 'rejected', 'cancelled'])
    expect(nextRfrStatuses('acknowledged')).toEqual(['converted', 'rejected', 'cancelled'])
  })

  it('makes converted, rejected and cancelled terminal', () => {
    expect(nextRfrStatuses('converted')).toEqual([])
    expect(nextRfrStatuses('rejected')).toEqual([])
    expect(nextRfrStatuses('cancelled')).toEqual([])
    expect(canTransitionRfr('converted', 'submitted')).toBe(false)
    expect(canTransitionRfr('rejected', 'acknowledged')).toBe(false)
  })

  it('refuses to skip acknowledgement on the way to a job card', () => {
    expect(canTransitionRfr('submitted', 'converted')).toBe(false)
    expect(canTransitionRfr('submitted', 'acknowledged')).toBe(true)
    expect(canTransitionRfr('acknowledged', 'converted')).toBe(true)
  })

  it('treats an unrecognised current status as submitted so a row is never stranded', () => {
    expect(nextRfrStatuses('banana')).toEqual(['acknowledged', 'rejected', 'cancelled'])
  })

  it('refuses an unrecognised target', () => {
    expect(canTransitionRfr('submitted', 'banana')).toBe(false)
  })
})

describe('time: null, never zero', () => {
  it('reports an unknown age as null rather than zero hours', () => {
    // A zero would sort the least documented request as the freshest one on the
    // queue, which is the exact opposite of the truth.
    expect(rfrAgeHours(req({ reported_at: null }), NOW)).toBeNull()
    expect(rfrAgeDays(req({ reported_at: '' }), NOW)).toBeNull()
  })

  it('measures an open request to now and a converted one to its conversion', () => {
    expect(rfrAgeHours(req(), NOW)).toBe(4)
    const converted = req({
      status: 'converted',
      converted_at: '2026-08-24T10:00:00.000Z',
    })
    // Measured to conversion (2h), not to now (4h) - the wait stopped there.
    expect(rfrAgeHours(converted, NOW)).toBe(2)
  })

  it('reports a reversed pair as unmeasurable, never as a negative wait', () => {
    const bad = req({ reported_at: '2026-08-25T00:00:00.000Z' })
    expect(rfrAgeHours(bad, NOW)).toBeNull()
    expect(hoursToConvert(req({
      reported_at: '2026-08-24T10:00:00.000Z',
      converted_at: '2026-08-24T08:00:00.000Z',
    }))).toBeNull()
  })

  it('cannot measure time to acknowledge without an acknowledged_at', () => {
    // The schema carries no acknowledged_at today. Substituting updated_at would
    // be a guess dressed as a measurement: any later edit moves it.
    expect(hoursToAcknowledge(req({ updated_at: '2026-08-24T09:00:00.000Z' }))).toBeNull()
    expect(hoursToAcknowledge(req({ acknowledged_at: '2026-08-24T09:30:00.000Z' }))).toBe(1.5)
    // ... and reads it out of custom_data when it has not been promoted yet.
    expect(hoursToAcknowledge(req({
      custom_data: { acknowledged_at: '2026-08-24T11:00:00.000Z' },
    }))).toBe(3)
  })

  it('measures hours to convert only when both ends exist', () => {
    expect(hoursToConvert(req())).toBeNull()
    expect(hoursToConvert(req({ converted_at: '2026-08-24T14:00:00.000Z' }))).toBe(6)
  })
})

describe('overdue', () => {
  it('uses the target for the row priority', () => {
    expect(targetHoursFor(req({ priority: 'Critical' }))).toBe(RFR_TARGET_HOURS.Critical)
    expect(targetHoursFor(req({ priority: 'Low' }))).toBe(RFR_TARGET_HOURS.Low)
    // An unset priority falls back to the documented default rather than to the
    // strictest or the loosest target.
    expect(targetHoursFor(req({ priority: null }))).toBe(24)
  })

  it('flags an open request past its target', () => {
    // 4h old, Critical target 4h -> not yet past it.
    expect(isRfrOverdue(req({ priority: 'Critical' }), NOW)).toBe(false)
    const older = req({ priority: 'Critical', reported_at: '2026-08-24T00:00:00.000Z' })
    expect(isRfrOverdue(older, NOW)).toBe(true)
  })

  it('never calls an unmeasurable request overdue', () => {
    const noDate = req({ priority: 'Critical', reported_at: null })
    expect(isRfrOverdue(noDate, NOW)).toBe(false)
  })

  it('never calls a resolved request overdue', () => {
    const done = req({
      status: 'converted',
      priority: 'Critical',
      reported_at: '2026-08-01T00:00:00.000Z',
      converted_at: '2026-08-20T00:00:00.000Z',
    })
    expect(isRfrOverdue(done, NOW)).toBe(false)
  })
})

describe('the RFR document number', () => {
  it('reads the live format', () => {
    expect(parseRfrNo('GC/RFR/0948/1225')).toEqual({
      entity: 'GC', seqText: '0948', seq: 948, month: 12, year: 2025, period: '2025-12',
    })
    expect(rfrPeriod('GC/RFR/0948/1225')).toBe('2025-12')
  })

  it('returns null on anything it cannot read, rather than bending it into a period', () => {
    expect(parseRfrNo('')).toBeNull()
    expect(parseRfrNo(null)).toBeNull()
    expect(parseRfrNo('RFR-948')).toBeNull()
    expect(parseRfrNo('GC/RFR/0948/1325')).toBeNull()   // month 13 does not exist
    expect(rfrPeriod('not a reference')).toBeNull()
  })

  it('formats day and month keys without shifting a date-only value', () => {
    expect(dayKey('2026-08-24')).toBe('2026-08-24')
    expect(dayKey('2026-08-24T23:30:00.000Z')).toBe('2026-08-24')
    expect(monthKey('2026-08-24')).toBe('2026-08')
    expect(dayKey(null)).toBeNull()
  })
})

describe('filtering', () => {
  const rows = [
    req({ id: 'a', site: 'NHC', priority: 'Critical', status: 'submitted' }),
    req({ id: 'b', site: 'DIRIYAH-G1', priority: 'Low', status: 'converted', asset_no: 'MP093' }),
    req({ id: 'c', site: 'NHC', priority: 'Medium', status: 'rejected', fault_category: 'Brakes' }),
  ]

  it('returns everything when no filter is set', () => {
    expect(filterRfrs(rows, EMPTY_RFR_FILTERS)).toHaveLength(3)
    expect(filterRfrs(rows)).toHaveLength(3)
  })

  it('filters by status, priority, site, asset and fault', () => {
    expect(filterRfrs(rows, { status: 'converted' }).map((r) => r.id)).toEqual(['b'])
    expect(filterRfrs(rows, { priority: 'Critical' }).map((r) => r.id)).toEqual(['a'])
    expect(filterRfrs(rows, { site: 'NHC' }).map((r) => r.id)).toEqual(['a', 'c'])
    expect(filterRfrs(rows, { assetNo: 'mp 093' }).map((r) => r.id)).toEqual(['b'])
    expect(filterRfrs(rows, { faultCategory: 'Brakes' }).map((r) => r.id)).toEqual(['c'])
  })

  it('sweeps identity and free text with search', () => {
    expect(filterRfrs(rows, { search: 'drum' })).toHaveLength(3)
    expect(filterRfrs(rows, { search: 'MP093' }).map((r) => r.id)).toEqual(['b'])
    expect(filterRfrs(rows, { search: 'nothing here' })).toHaveLength(0)
  })

  it('EXCLUDES a row that cannot be placed in the date window rather than sweeping it in', () => {
    const undated = [...rows, req({ id: 'd', reported_at: null })]
    const out = filterRfrs(undated, { from: '2026-08-01', to: '2026-08-31' })
    expect(out.map((r) => r.id)).not.toContain('d')
    expect(out).toHaveLength(3)
  })

  it('filters the historical job-card view on the shared keys', () => {
    const cards = [
      { id: 1, rfr_no: 'GC/RFR/0001/1225', site: 'NHC', opened_at: '2026-08-10T00:00:00Z', asset_no: 'TM514' },
      { id: 2, rfr_no: 'GC/RFR/0002/1225', site: 'JED', opened_at: '2026-07-01T00:00:00Z', asset_no: 'MP093' },
    ]
    expect(filterJobCardRfrs(cards, { site: 'NHC' })).toHaveLength(1)
    expect(filterJobCardRfrs(cards, { from: '2026-08-01' })).toHaveLength(1)
    expect(filterJobCardRfrs(cards, { search: 'mp093' })).toHaveLength(1)
  })
})

describe('summary: an unmeasurable figure is null', () => {
  it('returns nulls, not zeros, over an empty set', () => {
    const s = summarizeRfrs([], NOW)
    expect(s.total).toBe(0)
    // A rate over nothing is not 0 percent.
    expect(s.conversionRate).toBeNull()
    expect(s.medianHoursToConvert).toBeNull()
    expect(s.medianHoursToAcknowledge).toBeNull()
    expect(s.medianOpenAgeHours).toBeNull()
    expect(s.longestHoursToConvert).toBeNull()
  })

  it('returns a null median when nothing in a populated set converted', () => {
    const s = summarizeRfrs([req(), req({ id: 'b' })], NOW)
    expect(s.total).toBe(2)
    expect(s.medianHoursToConvert).toBeNull()
    expect(s.convertMeasured).toBe(0)
    // The rate IS measurable here - two requests, none converted - so 0 is the
    // honest answer rather than a null.
    expect(s.conversionRate).toBe(0)
  })

  it('reports acknowledgement as unmeasured when no row records it', () => {
    const s = summarizeRfrs([req(), req({ id: 'b', status: 'acknowledged' })], NOW)
    expect(s.acknowledgeMeasured).toBe(0)
    expect(s.medianHoursToAcknowledge).toBeNull()
  })

  it('counts open, overdue and awaiting acknowledgement over the same rows', () => {
    const rows = [
      req({ id: 'a', priority: 'Critical', reported_at: '2026-08-24T00:00:00.000Z' }),
      req({ id: 'b', status: 'acknowledged' }),
      req({ id: 'c', status: 'converted', converted_at: '2026-08-24T09:00:00.000Z' }),
      req({ id: 'd', status: 'rejected' }),
    ]
    const s = summarizeRfrs(rows, NOW)
    expect(s.total).toBe(4)
    expect(s.open).toBe(2)
    expect(s.awaitingAcknowledgement).toBe(1)
    expect(s.overdue).toBe(1)
    expect(s.converted).toBe(1)
    expect(s.rejected).toBe(1)
    expect(s.conversionRate).toBe(25)
    expect(s.medianHoursToConvert).toBe(1)
  })

  it('states how many requests carry no raised date at all', () => {
    const s = summarizeRfrs([req(), req({ id: 'b', reported_at: null })], NOW)
    expect(s.withoutReportedAt).toBe(1)
  })
})

describe('analytics shapes', () => {
  it('draws a funnel that cannot widen in the middle', () => {
    // A converted request was necessarily acknowledged, even when nobody
    // stamped it, so the acknowledged stage counts converted rows too.
    const rows = [
      req({ id: 'a', status: 'submitted' }),
      req({ id: 'b', status: 'converted' }),
      req({ id: 'c', status: 'converted' }),
    ]
    const f = rfrConversionFunnel(rows)
    const by = Object.fromEntries(f.map((s) => [s.key, s.count]))
    expect(by.submitted).toBe(3)
    expect(by.acknowledged).toBe(2)
    expect(by.converted).toBe(2)
    expect(by.acknowledged).toBeGreaterThanOrEqual(by.converted)
    expect(by.submitted).toBeGreaterThanOrEqual(by.acknowledged)
  })

  it('reports an empty funnel as null percentages rather than zero', () => {
    const f = rfrConversionFunnel([])
    for (const step of f) expect(step.pct).toBeNull()
  })

  it('groups a blank value under Not recorded instead of dropping the row', () => {
    const g = byRfrGroup([req({ site: 'NHC' }), req({ id: 'b', site: '' })], 'site')
    const total = g.reduce((n, x) => n + x.count, 0)
    expect(total).toBe(2)
    expect(g.map((x) => x.label)).toContain('Not recorded')
  })

  it('keeps unconverted requests out of the time-to-convert distribution', () => {
    const rows = [
      req({ id: 'a', converted_at: '2026-08-24T10:00:00.000Z' }),  // 2h
      req({ id: 'b' }),                                             // never converted
    ]
    const { bands, unconverted } = timeToConvertBands(rows)
    expect(unconverted).toBe(1)
    expect(bands.reduce((n, b) => n + b.count, 0)).toBe(1)
    expect(bands.find((b) => b.key === 'lt4').count).toBe(1)
  })

  it('anchors the monthly trend to the newest month in the data, not the clock', () => {
    // A historical feed anchored to the clock renders as a run of empty months,
    // which reads as "the fleet stopped raising requests".
    const rows = [
      req({ id: 'a', reported_at: '2025-03-10T00:00:00.000Z' }),
      req({ id: 'b', reported_at: '2025-04-10T00:00:00.000Z', status: 'converted' }),
    ]
    const t = rfrMonthlyTrend(rows, { months: 3, now: NOW })
    expect(t.anchor).toBe('2025-04')
    expect(t.anchoredToData).toBe(true)
    expect(t.points.map((p) => p.month)).toEqual(['2025-02', '2025-03', '2025-04'])
    expect(t.points.find((p) => p.month === '2025-04').converted).toBe(1)
  })

  it('falls back to the supplied clock only when nothing carries a date', () => {
    const t = rfrMonthlyTrend([req({ reported_at: null, rfr_no: 'x' })], { months: 2, now: NOW })
    expect(t.anchoredToData).toBe(false)
    expect(t.anchor).toBe('2026-08')
  })

  it('rolls a month underflow back across a year boundary', () => {
    const t = rfrMonthlyTrend([req({ reported_at: '2026-01-15T00:00:00.000Z' })], { months: 3, now: NOW })
    expect(t.points.map((p) => p.month)).toEqual(['2025-11', '2025-12', '2026-01'])
  })
})

describe('the historical job-card view', () => {
  const card = {
    id: 7,
    work_order_no: 'GCKR/JC/0948/0826',
    rfr_no: 'GC/RFR/0948/1225',
    asset_no: 'TM514',
    site: 'NHC',
    country: 'KSA',
    status: 'closed',
    priority: 'High',
    work_type: 'Repair',
    opened_at: '2026-08-10T06:00:00.000Z',
    custom_data: {
      raised_by: 'M.SALEH',
      raised_at: '06-01-2026 05:42',
      asset_description: 'TRANSIT MIXER',
    },
  }

  it('reads raised_by and raised_at out of custom_data through the job-card catalog', () => {
    const v = jobCardRfrView(card)
    expect(v.raised_by).toBe('M.SALEH')
    // Kept exactly as the ERP wrote it. NOT re-parsed into a date, so it can
    // never be silently mis-dated.
    expect(v.raised_at).toBe('06-01-2026 05:42')
    expect(v.asset_description).toBe('TRANSIT MIXER')
  })

  it('canonicalises the card status through the shared work-order vocabulary', () => {
    expect(jobCardRfrView(card).status).toBe('Completed')
  })

  it('derives the period from the reference itself', () => {
    const v = jobCardRfrView(card)
    expect(v.rfr_period).toBe('2025-12')
    expect(v.rfr_seq).toBe(948)
    expect(v.rfr_entity).toBe('GC')
  })

  it('reports distinct references beside the total so a double-carded request shows', () => {
    const rows = [jobCardRfrView(card), jobCardRfrView({ ...card, id: 8 })]
    const s = summarizeJobCardRfrs(rows)
    expect(s.total).toBe(2)
    expect(s.distinctRfrNumbers).toBe(1)
    expect(s.duplicateRfrNumbers).toBe(1)
    expect(s.raisedByCoveragePct).toBe(100)
  })

  it('reports coverage as null over an empty set, never as zero percent', () => {
    expect(summarizeJobCardRfrs([]).raisedByCoveragePct).toBeNull()
  })
})

describe('exports', () => {
  it('renders a blank as N/A and an unmeasurable duration as Not measurable', () => {
    const { columns, headers, rows } = rfrExportRows(
      [req({ reported_at: null, plate_no: '', priority: null })],
      NOW,
    )
    expect(columns).toHaveLength(headers.length)
    const r = rows[0]
    expect(r.plate_no).toBe('N/A')
    expect(r.priority).toBe('N/A')
    expect(r.age_hours).toBe('Not measurable')
    expect(r.hours_to_convert).toBe('Not measurable')
    // A zero here would read as an instant response.
    expect(r.age_hours).not.toBe(0)
  })

  it('carries no dash punctuation in any header', () => {
    for (const list of [rfrExportRows([], NOW).headers, jobCardRfrExportRows([]).headers]) {
      for (const h of list) expect(h).not.toMatch(/[‐-―]/)
    }
  })

  it('exports the historical view with its own columns', () => {
    const { columns, headers, rows } = jobCardRfrExportRows([
      jobCardRfrView({ id: 1, rfr_no: 'GC/RFR/0001/1225', work_order_no: 'JC1', custom_data: {} }),
    ])
    expect(columns).toHaveLength(headers.length)
    expect(rows[0].raised_by).toBe('N/A')
    expect(rows[0].rfr_period).toBe('2025-12')
  })
})

describe('findings', () => {
  it('says nothing when there is nothing to say', () => {
    const rows = [req({ status: 'converted', converted_at: '2026-08-24T09:00:00.000Z' })]
    expect(rfrFindings(rows, undefined, NOW)).toEqual([])
  })

  it('names an overdue backlog and an unmeasurable one separately', () => {
    const rows = [
      req({ id: 'a', priority: 'Critical', reported_at: '2026-08-20T00:00:00.000Z' }),
      req({ id: 'b', reported_at: null }),
    ]
    const out = rfrFindings(rows, undefined, NOW)
    const text = out.map((f) => f.text).join(' | ')
    expect(text).toMatch(/past the response target/)
    expect(text).toMatch(/not measurable/)
  })

  it('carries no dash punctuation in user-facing text', () => {
    const rows = [req({ id: 'a', priority: 'Critical', reported_at: '2026-08-20T00:00:00.000Z' })]
    for (const f of rfrFindings(rows, undefined, NOW)) {
      expect(f.text).not.toMatch(/[‐-―]/)
    }
  })
})

// ---------------------------------------------------------------------------
// Render guard
// ---------------------------------------------------------------------------

/**
 * WHY THIS EXISTS. `npm run build` cannot see this page until it is wired into
 * App.jsx, and Vite performs no undefined-variable analysis anyway, so a
 * dangling reference (the classic being a renamed lucide icon) ships past a
 * clean build. That exact defect took a whole page down twice in this codebase.
 * Mounting the real page and clicking every tab is the only thing that proves
 * the module graph loads and each tab renders.
 *
 * The CONTEXTS and the SERVICE are mocked; the real page, the real engine and
 * the real presentation components render.
 */
const stub = {
  queue: { ok: true, reason: null, rows: [], truncated: false },
  cards: { ok: true, reason: null, rows: [], truncated: false },
  excel: [],
  pdf: [],
  coverageArgs: [],
  country: 'KSA',
}

vi.mock('react-chartjs-2', () => ({ Bar: () => null, Line: () => null, Doughnut: () => null }))
vi.mock('../contexts/SettingsContext', () => ({
  useSettings: () => ({ activeCountry: stub.country }),
}))
vi.mock('../contexts/AuthContext', () => ({
  useAuth: () => ({ profile: { role: 'Manager' }, isSuperAdmin: false }),
}))
// The page reads its strings from the repairrequests namespace, so the mock
// resolves keys against the real English dictionary (with {var} interpolation).
vi.mock('../contexts/LanguageContext', async () => {
  const en = (await import('../locales/en/repairrequests.json')).default
  const t = (key, vars) => {
    const [ns, ...path] = String(key).split('.')
    let cur = ns === 'repairrequests' ? en : undefined
    for (const p of path) cur = cur && typeof cur === 'object' ? cur[p] : undefined
    if (typeof cur !== 'string') return key
    return vars ? cur.replace(/\{(\w+)\}/g, (m, k) => (vars[k] != null ? String(vars[k]) : m)) : cur
  }
  return { useLanguage: () => ({ t, language: 'en', dir: 'ltr' }) }
})
vi.mock('../lib/exportUtils', () => ({
  exportToExcel: (...a) => { stub.excel.push(a) },
  exportToPdf: (...a) => { stub.pdf.push(a) },
  reportFileName: (...p) => p.join(' '),
}))
vi.mock('../lib/api/repairRequests', () => ({
  listRepairRequests: (args) => {
    if (stub.queueFn) return stub.queueFn(args)
    return stub.queueFails ? Promise.reject(new Error('boom')) : Promise.resolve(stub.queue)
  },
  listRfrJobCards: () => Promise.resolve(stub.cards),
  countRfrCoverage: (args) => {
    stub.coverageArgs.push(args)
    return Promise.resolve({ withRfr: 2, allCards: 4, pct: 50 })
  },
  createRepairRequest: (values) => (stub.createFn ? stub.createFn(values) : Promise.resolve({})),
  setRepairRequestStatus: () => (stub.statusFn ? stub.statusFn() : Promise.resolve({})),
  convertToJobCard: () => Promise.resolve({ ok: true, row: {} }),
}))

const { default: RepairRequests } = await import('../pages/RepairRequests')

const mount = () => render(el(MemoryRouter, null, el(RepairRequests)))

describe('page renders', () => {
  // The page reads the real clock. On the 1st of a month "This month" and
  // "Today" are the same dates, so the clock is held mid-month. Timers stay real.
  beforeEach(() => {
    vi.useFakeTimers({ toFake: ['Date'], now: new Date('2026-11-15T12:00:00Z') })
  })
  afterEach(() => {
    vi.useRealTimers()
    cleanup()
    stub.queue = { ok: true, reason: null, rows: [], truncated: false }
    stub.cards = { ok: true, reason: null, rows: [], truncated: false }
    stub.queueFails = false
    stub.queueFn = null
    stub.excel = []
    stub.pdf = []
    stub.coverageArgs = []
    stub.country = 'KSA'
    stub.statusFn = null
    stub.createFn = null
  })

  const ok = (rows, truncated = false) => ({ ok: true, reason: null, truncated, rows })

  it('a slower answer for an earlier period changes nothing', async () => {
    const waiting = []
    stub.queueFn = (args) => new Promise((resolve) => waiting.push({ args, resolve }))
    mount()
    await waitFor(() => expect(waiting.length).toBe(1))
    fireEvent.click(screen.getByRole('button', { name: 'Today' }))
    await waitFor(() => expect(waiting.length).toBe(2))
    await act(async () => { waiting[1].resolve(ok([req({ id: 'new', rfr_no: 'NEW-TODAY' })])) })
    expect(await screen.findByText('NEW-TODAY')).toBeTruthy()
    await act(async () => { waiting[0].resolve(ok([req({ id: 'old', rfr_no: 'OLD-MONTH' })])) })
    expect(screen.queryByText('OLD-MONTH')).toBeNull()
    expect(screen.getByText('NEW-TODAY')).toBeTruthy()
  })

  it('a slower answer for an earlier country changes nothing', async () => {
    const waiting = []
    stub.queueFn = (args) => new Promise((resolve) => waiting.push({ args, resolve }))
    const view = mount()
    await waitFor(() => expect(waiting.length).toBe(1))
    stub.country = 'UAE'
    view.rerender(el(MemoryRouter, null, el(RepairRequests)))
    await waitFor(() => expect(waiting.length).toBe(2))
    expect(waiting[1].args.country).toBe('UAE')
    await act(async () => { waiting[1].resolve(ok([req({ id: 'u', rfr_no: 'UAE-ROW' })])) })
    expect(await screen.findByText('UAE-ROW')).toBeTruthy()
    await act(async () => { waiting[0].resolve(ok([req({ id: 'k', rfr_no: 'KSA-ROW' })])) })
    expect(screen.queryByText('KSA-ROW')).toBeNull()
    expect(screen.getByText('UAE-ROW')).toBeTruthy()
  })

  const card = (over = {}) => ({
    id: 1, work_order_no: 'GCKR/JC/0948/0826', rfr_no: 'GC/RFR/0948/1225',
    asset_no: 'TM514', site: 'NHC', country: 'KSA', status: 'closed',
    priority: 'High', work_type: 'Repair', opened_at: '2026-08-10T06:00:00.000Z',
    custom_data: {}, ...over,
  })
  const openCardsTab = async () => {
    mount()
    await screen.findByText('Open requests')
    fireEvent.click(screen.getByText('RFR on job cards'))
    await screen.findByText('Job cards with an RFR')
  }

  it('shows the period coverage beside a complete, unfiltered count', async () => {
    stub.cards = ok([card()])
    await openCardsTab()
    expect(screen.getByText('50% of job cards in this period')).toBeTruthy()
  })

  it('hides coverage when the job-card read was capped', async () => {
    stub.cards = ok([card()], true)
    await openCardsTab()
    expect(screen.queryByText(/of job cards in this period/)).toBeNull()
  })

  it('hides coverage under a filter even when every loaded card still matches', async () => {
    stub.cards = ok([card()])
    await openCardsTab()
    fireEvent.click(screen.getByRole('button', { name: /^filters/i }))
    const site = screen.getAllByRole('combobox')
      .find((x) => [...x.options].some((o) => o.value === 'NHC'))
    fireEvent.change(site, { target: { value: 'NHC' } })
    expect(screen.getByText('GC/RFR/0948/1225')).toBeTruthy()
    expect(screen.queryByText(/of job cards in this period/)).toBeNull()
  })

  it('writes the partial scope into the Excel summary too', async () => {
    stub.queue = ok([req({ id: 'a' })], true)
    mount()
    await screen.findByText('Open requests')
    fireEvent.click(screen.getByRole('button', { name: /export/i }))
    fireEvent.click(await screen.findByText('Excel'))
    await waitFor(() => expect(stub.excel.length).toBe(1))
    const [, , , name, , opts] = stub.excel[0]
    expect(name).toBe('TyrePulse Repair Requests partial')
    expect(opts.meta.Country).toBe('KSA')
    expect(opts.meta.Filters).toBe('None')
    expect(opts.meta.Coverage).toMatch(/^Partial: first 3000 records/)
    expect(opts.meta.Period).toMatch(/\d{4}-\d{2}-01 to \d{4}-\d{2}-\d{2}/)
  })

  it('a late save leaves the same request alone when it was opened again', async () => {
    let finishSave
    stub.statusFn = () => new Promise((resolve) => { finishSave = resolve })
    stub.queueFn = () => Promise.resolve(ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })]))
    mount()
    fireEvent.click(await screen.findByText('GC/RFR/0001/1126'))
    fireEvent.click(await screen.findByRole('button', { name: 'Acknowledge' }))
    // The scope change closes the drawer; the same row is then opened again.
    fireEvent.click(screen.getByText('Today', { selector: 'button' }))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
    fireEvent.click(await screen.findByText('GC/RFR/0001/1126'))
    expect(await screen.findByRole('dialog')).toBeTruthy()
    await act(async () => { finishSave({}) })
    expect(screen.getByRole('dialog')).toBeTruthy()
  })

  it('a save closes the request it started from', async () => {
    stub.queue = ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })])
    mount()
    fireEvent.click(await screen.findByText('GC/RFR/0001/1126'))
    fireEvent.click(await screen.findByRole('button', { name: 'Acknowledge' }))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
  })

  it('offline keeps the loaded rows, says so, and Retry recovers', async () => {
    let online = true
    stub.queueFn = () => (online
      ? Promise.resolve(ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })]))
      : Promise.reject(new TypeError('Failed to fetch')))
    mount()
    await screen.findByText('GC/RFR/0001/1126')
    online = false
    fireEvent.click(screen.getByRole('button', { name: 'Refresh' }))
    const retry = await screen.findByRole('button', { name: 'Retry' })
    expect(screen.getByText('GC/RFR/0001/1126')).toBeTruthy()
    expect(screen.queryByText('Failed to fetch')).toBeNull()
    online = true
    fireEvent.click(retry)
    await waitFor(() => expect(screen.queryByRole('button', { name: 'Retry' })).toBeNull())
    expect(screen.getByText('GC/RFR/0001/1126')).toBeTruthy()
  })

  it('an old save failing late is reported inside a newer dialog', async () => {
    const save = await sendThenSwitchCountry()
    fireEvent.click(screen.getByRole('button', { name: 'Raise a request' }))
    const draft = await screen.findByRole('dialog')
    await act(async () => { save.reject(new Error('boom')) })
    const alerts = await screen.findAllByRole('alert')
    expect(alerts.length).toBe(1)
    expect(draft.contains(alerts[0])).toBe(true)
    expect(alerts[0].textContent).toContain('TM514: ')
    expect(draft.querySelector('input[placeholder="TM514"]')).toBeTruthy()
  })

  it('a failed save is reported inside the open request, once', async () => {
    stub.queue = ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })])
    stub.statusFn = () => Promise.reject(new Error('boom'))
    mount()
    fireEvent.click(await screen.findByText('GC/RFR/0001/1126'))
    const dialog = await screen.findByRole('dialog')
    fireEvent.click(screen.getByRole('button', { name: 'Acknowledge' }))
    const alert = await screen.findByRole('alert')
    expect(dialog.contains(alert)).toBe(true)
    expect(alert.textContent).toContain('GC/RFR/0001/1126: ')
    expect(screen.getAllByRole('alert').length).toBe(1)
  })

  it('an opened request closes when the period changes', async () => {
    stub.queue = ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })])
    mount()
    fireEvent.click(await screen.findByText('GC/RFR/0001/1126'))
    expect(await screen.findByRole('dialog')).toBeTruthy()
    fireEvent.click(screen.getByText('Today', { selector: 'button' }))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
  })

  it('a save that finishes after the period changed reloads the period on screen', async () => {
    let finishSave
    stub.statusFn = () => new Promise((resolve) => { finishSave = resolve })
    const asked = []
    stub.queueFn = (args) => {
      asked.push(args)
      const today = args.from === args.to
      return Promise.resolve(ok([req({ id: today ? 't' : 'm', rfr_no: today ? 'TODAY-ROW' : 'MONTH-ROW' })]))
    }
    mount()
    fireEvent.click(await screen.findByText('MONTH-ROW'))
    fireEvent.click(await screen.findByRole('button', { name: 'Acknowledge' }))
    fireEvent.click(screen.getByText('Today', { selector: 'button' }))
    expect(await screen.findByText('TODAY-ROW')).toBeTruthy()
    const before = asked.length
    await act(async () => { finishSave({}) })
    await waitFor(() => expect(asked.length).toBe(before + 1))
    expect(asked.at(-1).from).toBe(asked.at(-1).to)
    expect(await screen.findByText('TODAY-ROW')).toBeTruthy()
    expect(screen.queryByText('MONTH-ROW')).toBeNull()
    expect(screen.queryByText(/loading/i)).toBeNull()
  })

  it('a new request stays through a period change and closes on a country change', async () => {
    const view = mount()
    await screen.findByText('Open requests')
    fireEvent.click(screen.getByRole('button', { name: 'Raise a request' }))
    expect(await screen.findByRole('dialog')).toBeTruthy()
    fireEvent.click(screen.getByText('Today', { selector: 'button' }))
    await act(async () => {})
    expect(screen.getByRole('dialog')).toBeTruthy()
    stub.country = 'UAE'
    view.rerender(el(MemoryRouter, null, el(RepairRequests)))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
  })

  // Raise a request, send it, then switch country while the save is pending.
  const sendThenSwitchCountry = async () => {
    const sent = []
    stub.createFn = (values) => new Promise((resolve, reject) => sent.push({ values, resolve, reject }))
    const view = mount()
    await screen.findByText('Open requests')
    fireEvent.click(screen.getByRole('button', { name: 'Raise a request' }))
    const dialog = await screen.findByRole('dialog')
    fireEvent.change(dialog.querySelector('input[placeholder="TM514"]'), { target: { value: 'TM514' } })
    fireEvent.change(dialog.querySelector('textarea'), { target: { value: 'Flat tyre' } })
    fireEvent.submit(dialog.querySelector('form'))
    await waitFor(() => expect(sent.length).toBe(1))
    stub.country = 'UAE'
    view.rerender(el(MemoryRouter, null, el(RepairRequests)))
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
    return sent[0]
  }

  it('an old save finishing late leaves a newer draft open', async () => {
    const save = await sendThenSwitchCountry()
    expect(save.values.country).toBe('KSA')
    expect(save.values).not.toHaveProperty('session')
    fireEvent.click(screen.getByRole('button', { name: 'Raise a request' }))
    const draft = await screen.findByRole('dialog')
    fireEvent.change(draft.querySelector('input[placeholder="TM514"]'), { target: { value: 'UAE-DRAFT' } })
    await act(async () => { save.resolve({}) })
    expect(screen.getByRole('dialog').querySelector('input[placeholder="TM514"]').value)
      .toBe('UAE-DRAFT')
  })

  it('an old save failing after its form closed is reported on the page', async () => {
    const save = await sendThenSwitchCountry()
    await act(async () => { save.reject(new Error('boom')) })
    expect(await screen.findByRole('alert')).toBeTruthy()
    expect(screen.queryByRole('dialog')).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'Raise a request' }))
    // It stays visible, once, in the dialog now covering the page, and can be
    // dismissed without closing that dialog.
    const draft = await screen.findByRole('dialog')
    const alerts = screen.getAllByRole('alert')
    expect(alerts.length).toBe(1)
    expect(draft.contains(alerts[0])).toBe(true)
    fireEvent.click(screen.getByRole('button', { name: 'Dismiss' }))
    expect(screen.queryByRole('alert')).toBeNull()
    expect(screen.getByRole('dialog')).toBeTruthy()
  })

  it('rows read for one period are not shown or exported under the next', async () => {
    let calls = 0
    stub.queueFn = () => {
      calls += 1
      return calls === 1
        ? Promise.resolve(ok([req({ id: 'a', rfr_no: 'FIRST-PERIOD' })]))
        : Promise.reject(new Error('boom'))
    }
    mount()
    expect(await screen.findByText('FIRST-PERIOD')).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'Today' }))
    expect(await screen.findByRole('button', { name: 'Retry' })).toBeTruthy()
    expect(screen.queryByText('FIRST-PERIOD')).toBeNull()
    expect(screen.queryByText('Open requests')).toBeNull()
    expect(screen.getByRole('button', { name: /export/i }).disabled).toBe(true)
  })

  it('coverage is asked for the same period as the job cards', async () => {
    mount()
    await waitFor(() => expect(stub.coverageArgs.length).toBeGreaterThan(0))
    const args = stub.coverageArgs.at(-1)
    expect(args.country).toBe('KSA')
    expect(args.from).toMatch(/^\d{4}-\d{2}-01$/)
    expect(args.to).toMatch(/^\d{4}-\d{2}-\d{2}$/)
  })

  it('a capped read says so on screen and inside the downloaded file', async () => {
    stub.queue = ok([req({ id: 'a', rfr_no: 'GC/RFR/0001/1126' })], true)
    mount()
    expect(await screen.findByText(/^Partial: only the first 3000 records/)).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: /export/i }))
    fireEvent.click(await screen.findByText('PDF'))
    await waitFor(() => expect(stub.pdf.length).toBe(1))
    const [, , , name, , , opts] = stub.pdf[0]
    expect(name).toBe('TyrePulse Repair Requests partial')
    expect(opts.subtitleNote).toContain('Partial: first 3000 records')
    expect(opts.subtitleNote).toMatch(/\d{4}-\d{2}-01 to \d{4}-\d{2}-\d{2}/)
    expect(opts.subtitleNote.length).toBeLessThan(90)
    const scope = Object.fromEntries(opts.extraTable.rows.map((r) => [r.item, r.value]))
    expect(scope.Country).toBe('KSA')
    expect(scope.Filters).toBe('None')
    expect(scope.Coverage).toMatch(/^Partial: first 3000 records/)
  })

  it('a failed queue read shows the error and Retry instead of crashing on a null queue', async () => {
    stub.queueFails = true
    mount()
    expect(await screen.findByRole('button', { name: 'Retry' })).toBeTruthy()
    expect(screen.queryByText('Open requests')).toBeNull()
    stub.queueFails = false
    fireEvent.click(screen.getByRole('button', { name: 'Retry' }))
    expect(await screen.findByText('Open requests')).toBeTruthy()
  })

  it('mounts and renders every tab without crashing', async () => {
    stub.queue = {
      ok: true,
      reason: null,
      truncated: false,
      rows: [
        req({ id: 'a', rfr_no: 'GC/RFR/0948/1225', priority: 'Critical', reported_at: '2026-08-20T00:00:00.000Z' }),
        req({ id: 'b', rfr_no: 'GC/RFR/0949/1225', status: 'converted', converted_at: '2026-08-24T09:00:00.000Z', work_order_no: 'GCKR/JC/0948/0826' }),
      ],
    }
    stub.cards = {
      ok: true,
      reason: null,
      truncated: false,
      rows: [{
        id: 1, work_order_no: 'GCKR/JC/0948/0826', rfr_no: 'GC/RFR/0948/1225',
        asset_no: 'TM514', site: 'NHC', country: 'KSA', status: 'closed',
        priority: 'High', work_type: 'Repair', opened_at: '2026-08-10T06:00:00.000Z',
        custom_data: { raised_by: 'M.SALEH', raised_at: '06-01-2026 05:42' },
      }],
    }
    mount()

    // Tab 1
    expect(await screen.findByText('Open requests')).toBeTruthy()
    expect(screen.getByText('GC/RFR/0948/1225')).toBeTruthy()

    // Tab 2
    fireEvent.click(screen.getByText('RFR on job cards'))
    expect(await screen.findByText('Job cards with an RFR')).toBeTruthy()
    expect(screen.getByText('M.SALEH')).toBeTruthy()

    // Tab 3
    fireEvent.click(screen.getByText('Analytics'))
    expect(await screen.findByText('Conversion funnel')).toBeTruthy()
  })

  it('states that the register is not provisioned instead of showing an empty list', async () => {
    // An empty list reads as "no requests have been raised", which is a claim
    // about the fleet. "Not set up yet" is a claim about the workspace, and it
    // is the true one.
    stub.queue = { ok: false, reason: 'not_provisioned', rows: [], truncated: false }
    mount()
    expect(await screen.findByText(/not set up in this workspace yet/i)).toBeTruthy()
    expect(screen.queryByText('Open requests')).toBeNull()
  })

  it('reports time to acknowledge as Not recorded, never as zero', async () => {
    stub.queue = { ok: true, reason: null, truncated: false, rows: [req({ id: 'a' })] }
    mount()
    expect(await screen.findByText('Median time to acknowledge')).toBeTruthy()
    expect(screen.getByText('Not recorded')).toBeTruthy()
  })
})
