import { describe, it, expect, vi } from 'vitest'
import { parseWorkshopSheet } from '../lib/workshopStatus/excelParser.js'
import {
  compareWorkshopUpload, isManualAfterFile, localDay, countryTimeZone, releasableByUpload,
  RULE_KEPT, RULE_TAKE_FILE,
} from '../lib/workshopStatus/compareUpload.js'

vi.mock('../lib/supabase', () => ({ supabase: {} }))
const api = await import('../lib/api/workshopStatus.js')

// A stale daily Excel and a newer manual update. Mirror of the LIVE
// workshop_status_confirm_upload rule: a vehicle missing from the file is kept
// only when its manual update's local day is strictly after the file date and
// it is not listed as closed; a changed vehicle always takes the file.

const HEADER = ['SR.NO', 'ASSET NO.', 'REG. NO.', 'JOB CARD NO.', 'LOCATION', 'PRODUCTION / FLEET COMPLIANT',
  'DIAGNOSTICS', 'BREAKDOWN DATE', 'DOWN DAYS', 'REMARKS']
const sheet = (rows, reportDate = '07-10-2026') => parseWorkshopSheet(
  [['GREEN CONCRETE COMPANY CJSC'], ['JOB CARD ENTRY'], [reportDate], ['TRANSIT MIXER'], HEADER, ...rows],
  { sheetName: 'S' })
const line = (sr, asset, complaint) => [String(sr), asset, 'REG', `JC/${asset}`, 'NHC', complaint, '', '01-10-2026', '6', '']
const rec = (id, asset, complaint, manualAt) => ({
  id, asset_no: asset, country: 'KSA', current_active: true, vehicle_category: 'TRANSIT MIXER', reg_no: 'REG', job_card_ref: `JC/${asset}`, site: 'NHC',
  complaint, diagnostics: null, ooc_since: '2026-10-01', excel_down_days: 6, source_remarks: null,
  current_stage: 'Repair in Progress', remarks: 'Engine opened', last_manual_update_at: manualAt,
  last_updated_by_name: 'Super Visor',
})

describe('isManualAfterFile / localDay', () => {
  it('reads the local calendar day of the country', () => {
    expect(countryTimeZone('KSA')).toBe('Asia/Riyadh')
    expect(countryTimeZone('uae')).toBe('Asia/Dubai')
    expect(countryTimeZone('Egypt')).toBe('Africa/Cairo')
    expect(countryTimeZone('Mars')).toBe('UTC')
    // 22:30 UTC on the 7th is already the 8th in Riyadh.
    expect(localDay('2026-10-07T22:30:00Z', 'KSA')).toBe('2026-10-08')
    expect(localDay('2026-10-07T22:30:00Z', null)).toBe('2026-10-07')
    expect(localDay('nope', 'KSA')).toBe(null)
    expect(localDay(null, 'KSA')).toBe(null)
  })

  it('only a strictly later local day counts; no report date never counts', () => {
    expect(isManualAfterFile('2026-10-07T05:00:00Z', '2026-10-07', 'KSA')).toBe(false)
    expect(isManualAfterFile('2026-10-08T05:00:00Z', '2026-10-07', 'KSA')).toBe(true)
    expect(isManualAfterFile('2026-10-06T05:00:00Z', '2026-10-07', 'KSA')).toBe(false)
    // 22:30 UTC on the 7th is the 8th in Riyadh.
    expect(isManualAfterFile('2026-10-07T22:30:00Z', '2026-10-07', 'KSA')).toBe(true)
    expect(isManualAfterFile('2026-10-07T20:00:00Z', '2026-10-07', 'KSA')).toBe(false)
    expect(isManualAfterFile('2026-10-08T05:00:00Z', null, 'KSA')).toBe(false)
    expect(isManualAfterFile(null, '2026-10-07', 'KSA')).toBe(false)
  })

  it('only records from the daily Excel can be released by an upload', () => {
    expect(releasableByUpload({})).toBe(true)
    expect(releasableByUpload({ intake_source: 'excel_upload' })).toBe(true)
    expect(releasableByUpload({ intake_source: 'intake' })).toBe(false)
  })
})

describe('compareWorkshopUpload follows the server rule', () => {
  const preview = sheet([
    line(1, 'TM1', 'Stale complaint'), line(2, 'TM3', 'Complaint TM3'), line(3, 'TM4', 'Changed'),
  ].concat([['JOB CARD CLOSED DETAILS'], HEADER, line(1, 'TM6', 'Done')]))
  const current = [
    rec('r1', 'TM1', 'Engine', '2026-10-08T08:00:00Z'), // changed, manual after file -> takes file (flagged)
    rec('r2', 'TM2', 'Gearbox', '2026-10-08T09:00:00Z'), // missing, manual after file -> KEPT
    rec('r3', 'TM3', 'Complaint TM3', '2026-10-09T09:00:00Z'), // unchanged -> nothing to say
    rec('r4', 'TM4', 'Old', '2026-10-05T09:00:00Z'), // older manual -> overwritten normally
    rec('r5', 'TM5', 'Gone', null), // never updated by hand -> released
    rec('r6', 'TM6', 'Closed', '2026-10-08T09:00:00Z'), // listed as closed -> released even if newer
    rec('r7', 'TM7', 'Same day', '2026-10-07T09:00:00Z'), // same day as file -> released
    { ...rec('r8', 'TM8', 'Intake', null), intake_source: 'intake' }, // not from the Excel -> untouched
  ]
  const cmp = compareWorkshopUpload(preview, current, { country: 'KSA' })

  it('keeps only missing vehicles updated after the file and not listed closed', () => {
    expect(preview.reportDate).toBe('2026-10-07')
    expect(cmp.keptRecords.map((r) => [r.asset_no, r.rule])).toEqual([['TM2', RULE_KEPT]])
    expect(cmp.removedRecords.map((r) => [r.asset_no, r.reason])).toEqual([
      ['TM5', 'missing_from_upload'], ['TM6', 'listed_as_closed'], ['TM7', 'missing_from_upload'],
    ])
    expect(cmp.summary.kept).toBe(1)
    expect(cmp.summary.removed).toBe(3)
  })

  it('a changed vehicle always takes the file; a newer update is only flagged', () => {
    const tm1 = cmp.changedRecords.find((c) => c.asset_no === 'TM1')
    expect(tm1.rule).toBe(RULE_TAKE_FILE)
    expect(tm1.record.last_updated_by_name).toBe('Super Visor')
    expect(tm1.changes.complaint).toEqual({ from: 'Engine', to: 'Stale complaint' })
    expect(cmp.changedRecords.find((c) => c.asset_no === 'TM4').rule).toBeUndefined()
    expect(cmp.conflictRecords.map((c) => [c.asset_no, c.kind])).toEqual([['TM1', 'changed'], ['TM2', 'kept']])
    expect(cmp.summary.conflict).toBe(2)
  })

  it('a later report date makes nothing kept', () => {
    const later = compareWorkshopUpload(preview, current, { country: 'KSA', reportDate: '2026-10-09' })
    expect(later.summary.kept).toBe(0)
    expect(later.removedRecords.map((r) => r.asset_no)).toContain('TM2')
  })

  it('buildStagedRows sends no resolution and does not stage the kept vehicle as removed', () => {
    const rows = api.buildStagedRows(cmp, preview)
    expect(rows.some((r) => 'resolution' in r)).toBe(false)
    expect(rows.find((r) => r.asset_no === 'TM2' && r.outcome === 'removed')).toBeUndefined()
    expect(rows.find((r) => r.asset_no === 'TM5').outcome).toBe('removed')
    expect(rows.find((r) => r.asset_no === 'TM1').outcome).toBe('changed')
  })
})
