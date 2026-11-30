/**
 * The requisition screen with a requisition open, on a touch device: finishing
 * the material search with the pad's Done leaves the dialog open and writes
 * nothing; picking a result and pressing Save keeps the material link.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { render, screen, fireEvent, cleanup, within, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { setSearchInputMode } from '../lib/numberInputMode'

const api = vi.hoisted(() => ({
  listRequisitions: vi.fn(), createRequisition: vi.fn(), updateRequisition: vi.fn(), deleteRequisition: vi.fn(),
  searchItems: vi.fn(), getProcurementCaps: vi.fn(),
}))
vi.mock('../lib/api/requisitions', async (orig) => ({
  ...(await orig()),
  listRequisitions: api.listRequisitions, createRequisition: api.createRequisition,
  updateRequisition: api.updateRequisition, deleteRequisition: api.deleteRequisition,
}))
vi.mock('../lib/api/procurementChain', async (orig) => ({
  ...(await orig()), searchItems: api.searchItems, getProcurementCaps: api.getProcurementCaps,
}))
vi.mock('../lib/api/_client', async (orig) => ({ ...(await orig()), probeRelation: async () => true }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1', role: 'Admin' }, user: { id: 'u1' } }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCurrency: 'SAR', activeCountry: 'KSA', appSettings: {} }) }))
vi.mock('../components/ui/PageHeader', () => ({ default: ({ title, actions }) => <div><h1>{title}</h1>{actions}</div> }))

import Requisitions from '../pages/Requisitions'
import { LanguageProvider } from '../contexts/LanguageContext'

const ROW = {
  id: 'r1', requisition_no: 'REQ-1', requester: 'Store', item: 'OLD-1 Old filter', item_id: 'm-old',
  category: 'parts', quantity: 2, est_cost: 5, needed_by: null, site: 'NHC', status: 'draft',
  notes: '', country: 'KSA', created_by: 'u1', created_at: '2026-11-01T00:00:00Z',
}
const pad = () => screen.queryAllByRole('dialog').find((d) => d.classList.contains('tp-numpad'))
const key = (name) => fireEvent.click(within(pad()).getByRole('button', { name }))

// The page and its table load slowly when many test files run at once.
const SLOW = { timeout: 8000 }

describe('requisition material search on touch', () => {
  beforeEach(() => {
    window.matchMedia = vi.fn((q) => ({ matches: q === '(pointer: coarse)', addEventListener: () => {}, removeEventListener: () => {} }))
    setSearchInputMode('pad')
    api.listRequisitions.mockReset().mockResolvedValue([ROW])
    api.updateRequisition.mockReset().mockResolvedValue({})
    api.createRequisition.mockReset().mockResolvedValue({})
    api.searchItems.mockReset().mockResolvedValue([{ id: 'm-new', item_code: '31', item_name: 'New filter', country: 'KSA' }])
    api.getProcurementCaps.mockReset().mockResolvedValue({ procure: true, receive: true, adminDelete: false })
  })
  afterEach(cleanup)

  it('Done writes nothing and keeps the dialog; picking and saving keeps the link', async () => {
    render(<MemoryRouter><LanguageProvider><Requisitions /></LanguageProvider></MemoryRouter>)
    // The row can re-render once more while permissions load, so open it again if the click was lost.
    await screen.findAllByRole('button', { name: /edit.*OLD-1/i }, SLOW)
    const box = await waitFor(() => {
      if (!document.getElementById('req-material')) fireEvent.click(screen.getAllByRole('button', { name: /edit.*OLD-1/i })[0])
      const el = document.getElementById('req-material')
      expect(el).toBeTruthy()
      return el
    }, SLOW)

    fireEvent.click(box)
    key('3')
    key('1')
    key('Done')
    expect(pad()).toBeUndefined()
    expect(box.value).toBe('31')
    expect(document.getElementById('req-material')).toBeTruthy()
    expect(api.updateRequisition).not.toHaveBeenCalled()
    expect(api.createRequisition).not.toHaveBeenCalled()

    fireEvent.click(await screen.findByRole('button', { name: /New filter/ }, SLOW))
    expect(api.updateRequisition).not.toHaveBeenCalled()
    fireEvent.submit(document.getElementById('req-material').closest('form'))
    await waitFor(() => expect(api.updateRequisition).toHaveBeenCalledTimes(1), SLOW)
    expect(api.updateRequisition.mock.calls[0][0]).toBe('r1')
    expect(api.updateRequisition.mock.calls[0][1]).toMatchObject({ item_id: 'm-new' })
  }, 30000)
})
