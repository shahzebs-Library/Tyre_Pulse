import { describe, it, expect } from 'vitest'
import { rfrPeriodRange, RFR_DEFAULT_PERIOD, RFR_PAGE_SIZE } from '../lib/repairRequests'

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
