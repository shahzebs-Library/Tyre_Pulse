// Arabic dates in the daily upload preview must not be hand-built "28 Nov
// 2026" strings: inside an Arabic line the browser reorders them into
// "Nov 2026 28". They go through Intl with Arabic month names instead.
import { describe, it, expect } from 'vitest'
import { fmtDay, fmtWhen } from '../components/workshopStatus/DailyUploadPanel'
import { changeValueText, describeChange } from '../lib/workshopStatus/compareUpload'

describe('daily upload date and change text', () => {
  it('keeps the English format unchanged', () => {
    expect(fmtDay('2026-11-28')).toBe('28 Nov 2026')
    expect(fmtDay('2026-11-28', 'en')).toBe('28 Nov 2026')
  })
  it('uses Arabic month names with Latin digits in Arabic', () => {
    const s = fmtDay('2026-11-28', 'ar')
    expect(s).toMatch(/نوفمبر/)
    expect(s).toMatch(/28/)
    expect(s).not.toMatch(/Nov/)
    expect(fmtWhen('2026-11-29T08:30:00', 'ar')).toMatch(/نوفمبر/)
  })
  it('reports a blank value as null so the screen can translate "(blank)"', () => {
    expect(changeValueText(null)).toBeNull()
    expect(changeValueText('  ')).toBeNull()
    expect(changeValueText(' JC/1001 ')).toBe('JC/1001')
    expect(describeChange('job_card_ref', null, 'JC/1')).toBe('Job card: (blank) -> JC/1')
  })
})
