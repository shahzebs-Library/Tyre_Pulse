import { describe, it, expect } from 'vitest'
import {
  rfrPeriodRange, RFR_DEFAULT_PERIOD, RFR_PAGE_SIZE,
  rfrExportScope, rfrScopeKey, RFR_QUEUE_FILTER_KEYS, RFR_CARD_FILTER_KEYS,
} from '../lib/repairRequests'

// Local noon, so the day never shifts with the test machine's zone.
const NOW = new Date(2026, 10, 29, 12, 0, 0) // 29 Nov 2026

describe('rfrPeriodRange', () => {
  it('defaults to this month and pages at 50', () => {
    expect(RFR_DEFAULT_PERIOD).toBe('month')
    expect(RFR_PAGE_SIZE).toBe(50)
    expect(rfrPeriodRange('month', NOW)).toEqual({ from: '2026-11-01', to: '2026-11-29' })
  })
  it('today, this week and last 3 months end today', () => {
    expect(rfrPeriodRange('today', NOW)).toEqual({ from: '2026-11-29', to: '2026-11-29' })
    expect(rfrPeriodRange('week', NOW)).toEqual({ from: '2026-11-23', to: '2026-11-29' })
    expect(rfrPeriodRange('quarter', NOW)).toEqual({ from: '2026-08-29', to: '2026-11-29' })
  })
  it('a custom range is never unbounded and never reversed', () => {
    expect(rfrPeriodRange('custom', NOW, {})).toEqual({ from: '2026-11-01', to: '2026-11-29' })
    expect(rfrPeriodRange('custom', NOW, { from: '2026-10-05', to: '2026-10-01' }))
      .toEqual({ from: '2026-10-01', to: '2026-10-05' })
    expect(rfrPeriodRange('custom', NOW, { from: 'bad', to: '2026-11-10' }))
      .toEqual({ from: '2026-11-01', to: '2026-11-10' })
  })
  it('an unknown period falls back to this month', () => {
    expect(rfrPeriodRange('whatever', NOW)).toEqual({ from: '2026-11-01', to: '2026-11-29' })
  })
})

describe('rfrExportScope', () => {
  const filters = { status: 'submitted', site: ' NHC ', search: '', priority: '' }
  it('carries the window, country, applied filters and the cap', () => {
    expect(rfrExportScope({
      from: '2026-11-01', to: '2026-11-29', country: 'KSA',
      filters, keys: RFR_QUEUE_FILTER_KEYS, truncated: true,
    })).toEqual({
      from: '2026-11-01', to: '2026-11-29', country: 'KSA',
      filters: [['status', 'submitted'], ['site', 'NHC']], partial: true,
    })
  })
  it('lists only the filters a tab applies, and All is no country', () => {
    const s = rfrExportScope({ country: 'All', filters, keys: RFR_CARD_FILTER_KEYS })
    expect(s.country).toBeNull()
    expect(s.filters).toEqual([['site', 'NHC']])
    expect(s.partial).toBe(false)
  })
  it('a different country or window is a different scope', () => {
    const range = { from: '2026-11-01', to: '2026-11-29' }
    expect(rfrScopeKey('KSA', range)).not.toBe(rfrScopeKey('UAE', range))
    expect(rfrScopeKey('KSA', range)).not.toBe(rfrScopeKey('KSA', { ...range, from: '2026-11-23' }))
  })
})
