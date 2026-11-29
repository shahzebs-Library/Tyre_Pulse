import { describe, it, expect, vi, beforeEach } from 'vitest'
import { render, screen, waitFor, fireEvent } from '@testing-library/react'

const h = vi.hoisted(() => ({ auth: {}, linked: null, decide: vi.fn() }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => h.auth }))
vi.mock('../contexts/LanguageContext', () => ({ useLanguage: () => ({ t: (k) => k }) }))
vi.mock('../lib/api/handoverReports', () => ({
  decideHandoverReceipt: (...a) => h.decide(...a),
  getMyLinkedDriverId: () => Promise.resolve(h.linked),
  RECEIPT_REFUSAL_TEXT: {},
}))

import HandoverReceiptPanel from '../components/handover/HandoverReceiptPanel'

const base = {
  id: 'h1', receiver_decision: 'pending', receiver_note: null, previous_handover_id: null,
  client_uuid: 'c', to_driver_id: 'drv-9', to_signed_by: null, from_signed_at: '2026-11-29T08:00:00Z',
}

beforeEach(() => { h.auth = { user: { id: 'user-1' }, profile: { id: 'user-1', role: 'Driver' } }; h.linked = null; h.decide.mockReset() })

describe('HandoverReceiptPanel receiver rule (mirrors public.handover_is_receiver)', () => {
  it('does not treat to_driver_id (a drivers.id) as a user id', async () => {
    render(<HandoverReceiptPanel handover={{ ...base, to_driver_id: 'user-1' }} />)
    await waitFor(() => expect(screen.getByText('handover.receipt.cannotDecide')).toBeTruthy())
    expect(screen.queryByText('handover.receipt.accept')).toBeNull()
  })
  it('lets the account linked to the receiving driver decide', async () => {
    h.linked = 'drv-9'
    render(<HandoverReceiptPanel handover={base} />)
    await waitFor(() => expect(screen.getByText('handover.receipt.accept')).toBeTruthy())
  })
  it('lets the account that signed as receiver decide', async () => {
    render(<HandoverReceiptPanel handover={{ ...base, to_signed_by: 'user-1' }} />)
    await waitFor(() => expect(screen.getByText('handover.receipt.accept')).toBeTruthy())
  })
  it('waits for the handing signature before anyone can decide', async () => {
    h.linked = 'drv-9'
    render(<HandoverReceiptPanel handover={{ ...base, from_signed_at: null }} />)
    await waitFor(() => expect(screen.getByText('handover.receipt.reasons.not_signed_yet')).toBeTruthy())
    expect(screen.queryByText('handover.receipt.accept')).toBeNull()
  })
  it('shows a plain message for a server refusal reason', async () => {
    h.auth = { user: { id: 'sup' }, profile: { id: 'sup', role: 'Manager' } }
    h.decide.mockResolvedValue({ ok: false, reason: 'already_decided' })
    render(<HandoverReceiptPanel handover={base} />)
    fireEvent.click(await screen.findByText('handover.receipt.accept'))
    await waitFor(() => expect(screen.getByText('handover.receipt.reasons.already_decided')).toBeTruthy())
  })
})
