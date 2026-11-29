import { describe, it, expect, vi } from 'vitest'

// The classifier under test is pure, but the module imports the shared client.
vi.mock('../lib/api/_client', () => ({
  supabase: {},
  applyCountry: (q) => q,
  fetchAllPages: async () => ({ data: [], error: null, truncated: false }),
  toServiceError: (e) => e,
}))

const { degradeRepairRequestError, isMissingRelationCode } = await import('../lib/api/repairRequests')

describe('repair requests: not provisioned is decided by code only', () => {
  it('a missing table (42P01) degrades to not_provisioned', () => {
    const d = degradeRepairRequestError({ code: '42P01', message: 'relation "repair_requests" does not exist' })
    expect(d?.reason).toBe('not_provisioned')
  })

  it('PGRST205 and a code carried on .cause also degrade', () => {
    expect(degradeRepairRequestError({ code: 'PGRST205' })?.reason).toBe('not_provisioned')
    expect(degradeRepairRequestError({ message: 'x', cause: { code: '42P01' } })?.reason).toBe('not_provisioned')
  })

  it('a 500 timeout whose text mentions a relation is an error, not not_provisioned', () => {
    const err = { status: 500, code: '57014', message: 'canceling statement due to statement timeout on relation "repair_requests"' }
    expect(degradeRepairRequestError(err)).toBeNull()
    expect(isMissingRelationCode(err)).toBe(false)
  })

  it('a permission denial naming a relation is an error, not not_provisioned', () => {
    const err = { code: '42501', message: 'permission denied for relation repair_requests' }
    expect(degradeRepairRequestError(err)).toBeNull()
  })

  it('an unknown column stays a schema mismatch', () => {
    expect(degradeRepairRequestError({ code: '42703', message: 'column x does not exist' })?.reason).toBe('schema_mismatch')
  })
})
