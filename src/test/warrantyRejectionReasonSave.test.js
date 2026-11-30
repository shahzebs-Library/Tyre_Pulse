import { describe, expect, it } from 'vitest'
import { rejectionReasonToSave } from '../lib/warrantyTrackerAnalytics'

// The database lets only a warranty approver change a rejection reason, so an
// ordinary edit must send the stored one back untouched.
describe('rejectionReasonToSave', () => {
  const closed = { claim_status: 'Closed', rejection_reason: 'Kerb damage ' }

  it('keeps the stored reason when a closed claim is saved without a status change', () => {
    expect(rejectionReasonToSave({ claim_status: 'Closed', rejection_reason: 'Kerb damage ' }, closed)).toBe('Kerb damage ')
  })

  it('keeps the stored reason when a rejected claim is closed', () => {
    expect(rejectionReasonToSave({ claim_status: 'Closed', rejection_reason: '' }, { claim_status: 'Rejected', rejection_reason: 'Cut by debris' })).toBe('Cut by debris')
  })

  it('sends an untouched rejected reason back exactly as stored, spaces included', () => {
    const rejected = { claim_status: 'Rejected', rejection_reason: '  Cut by debris \n' }
    expect(rejectionReasonToSave({ claim_status: 'Rejected', rejection_reason: '  Cut by debris \n' }, rejected)).toBe('  Cut by debris \n')
    expect(rejectionReasonToSave({ claim_status: 'Closed', rejection_reason: '' }, rejected)).toBe('  Cut by debris \n')
  })

  it('saves an edited reason on a rejected claim trimmed', () => {
    expect(rejectionReasonToSave({ claim_status: 'Rejected', rejection_reason: ' Impact damage ' }, { claim_status: 'Rejected', rejection_reason: 'Cut' })).toBe('Impact damage')
  })

  it('keeps an empty stored reason empty', () => {
    expect(rejectionReasonToSave({ claim_status: 'Under Review', rejection_reason: '' }, { claim_status: 'Under Review', rejection_reason: null })).toBeNull()
  })

  it('saves the typed reason for a rejected claim', () => {
    expect(rejectionReasonToSave({ claim_status: 'Rejected', rejection_reason: '  Cut by debris  ' }, { claim_status: 'Submitted' })).toBe('Cut by debris')
  })

  it('clears the reason when the status moves away from Rejected', () => {
    expect(rejectionReasonToSave({ claim_status: 'Under Review', rejection_reason: 'Cut' }, { claim_status: 'Rejected', rejection_reason: 'Cut' })).toBeNull()
  })

  it('sends no reason for a new claim that is not rejected', () => {
    expect(rejectionReasonToSave({ claim_status: 'Submitted', rejection_reason: 'left over' }, null)).toBeNull()
  })
})
