// The real claim form: an ordinary edit of a closed claim, and closing a
// rejected claim, both send the stored rejection reason back, so the decision
// record stays and the database approver rule is not tripped.
import { afterEach, describe, expect, it, vi } from 'vitest'
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'

const api = vi.hoisted(() => ({ updateWarrantyClaim: vi.fn(async () => ({})) }))
let claim = {
  id: 'c1', claim_no: 'WC-1', serial_number: 'SER-1', brand: 'Alpha', failure_type: 'Premature Wear',
  claim_status: 'Closed', rejection_reason: 'Kerb damage', country: 'KSA', expected_life_km: 100000,
}

vi.mock('react-chartjs-2', () => ({ Bar: () => null, Doughnut: () => null, Line: () => null }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCountry: 'KSA', activeCurrency: 'SAR', appSettings: {} }) }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1', country: 'KSA' } }) }))
vi.mock('../contexts/TenantContext', () => ({ useTenant: () => ({ branding: null, tenant: null }) }))
vi.mock('../components/workflow/EntityApprovalPanel', () => ({ default: () => null }))
vi.mock('../components/warranty/ClaimProcedure', () => ({ default: () => null }))
vi.mock('../components/ui/NotInUseNotice', () => ({ default: () => null }))
vi.mock('../lib/api/warranty', () => ({
  listWarrantyClaims: vi.fn(async () => [claim]),
  listRemovedTyresForWarranty: vi.fn(async () => ({ rows: [], truncated: false })),
  findTyreForClaim: vi.fn(async () => null),
  listClaimEvents: vi.fn(async () => []),
  createWarrantyClaim: vi.fn(),
  updateWarrantyClaim: api.updateWarrantyClaim,
  deleteWarrantyClaim: vi.fn(),
}))

import WarrantyTracker from '../pages/WarrantyTracker'

describe('saving a closed warranty claim', () => {
  afterEach(() => { cleanup(); api.updateWarrantyClaim.mockClear() })

  it('keeps the stored rejection reason when only the notes change', async () => {
    render(<MemoryRouter initialEntries={['/?tab=claims']}><WarrantyTracker /></MemoryRouter>)
    const edit = await screen.findByRole('button', { name: /Edit claim WC-1/ })
    fireEvent.click(edit)
    fireEvent.change(document.querySelector('textarea#wc-notes, #wc-notes') || screen.getByLabelText(/Notes/), { target: { value: 'Collected by supplier' } })
    fireEvent.click(screen.getByRole('button', { name: /Update Claim/ }))
    await waitFor(() => expect(api.updateWarrantyClaim).toHaveBeenCalledTimes(1))
    const [id, row] = api.updateWarrantyClaim.mock.calls[0]
    expect(id).toBe('c1')
    expect(row.notes).toBe('Collected by supplier')
    expect(row.claim_status).toBe('Closed')
    expect(row.rejection_reason).toBe('Kerb damage')
  })

  it('keeps the stored rejection reason when a rejected claim is closed', async () => {
    claim = { ...claim, claim_status: 'Rejected', rejection_reason: 'Cut by debris' }
    render(<MemoryRouter initialEntries={['/?tab=claims']}><WarrantyTracker /></MemoryRouter>)
    fireEvent.click(await screen.findByRole('button', { name: /Edit claim WC-1/ }))
    const status = document.getElementById('wc-status')
    expect(status.value).toBe('Rejected')
    fireEvent.change(status, { target: { value: 'Closed' } })
    fireEvent.click(screen.getByRole('button', { name: /Update Claim/ }))
    await waitFor(() => expect(api.updateWarrantyClaim).toHaveBeenCalledTimes(1))
    const row = api.updateWarrantyClaim.mock.calls[0][1]
    expect(row.claim_status).toBe('Closed')
    expect(row.rejection_reason).toBe('Cut by debris')
  })
})
