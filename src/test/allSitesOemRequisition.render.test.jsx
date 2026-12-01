// Draft requisitions raised from approved OEM parts: "All sites" is never saved
// as the requisition's site.
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { render, screen, fireEvent, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'

const writes = vi.hoisted(() => ({ createRequisition: vi.fn() }))
const parts = vi.hoisted(() => ({ listApprovedOemParts: vi.fn() }))
vi.mock('../lib/api/requisitions', async (orig) => ({ ...(await orig()), ...writes }))
// The real createRequisitionsForParts runs, so the saved rows are what is checked.
vi.mock('../lib/api/materialLinks', async (orig) => ({ ...(await orig()), ...parts }))

import OemApprovedPartsPanel from '../components/oem/OemApprovedPartsPanel'
import { LanguageProvider } from '../contexts/LanguageContext'

const part = {
  id: 'p1', oem_part_no: 'OEM-100', manufacturer: 'Sany', item_id: 'i1', item_code: '100-O', item_name: 'FILTER',
  country: 'KSA', item_country: 'KSA', approved_at: '2026-11-01',
}
const can = () => true

async function raise(scope, typed) {
  render(<MemoryRouter><LanguageProvider><OemApprovedPartsPanel scope={scope} can={can} /></LanguageProvider></MemoryRouter>)
  await screen.findByRole('checkbox', { name: /OEM-100/ })
  // The table can redraw between finding the box and clicking it (seen on a busy
  // CI runner), so click the box now on screen until the request form opens.
  const site = await waitFor(() => {
    if (!screen.queryByLabelText('Site')) fireEvent.click(screen.getByRole('checkbox', { name: /OEM-100/ }))
    return screen.getByLabelText('Site')
  })
  const initial = site.value
  if (typed !== undefined) fireEvent.change(site, { target: { value: typed } })
  fireEvent.click(screen.getByRole('button', { name: /Create/ }))
  await waitFor(() => expect(writes.createRequisition).toHaveBeenCalledTimes(1))
  return { initial, saved: writes.createRequisition.mock.calls[0][0] }
}

describe('OEM draft requisitions and "All sites"', () => {
  beforeEach(() => {
    writes.createRequisition.mockReset().mockResolvedValue({ id: 'r1' })
    parts.listApprovedOemParts.mockReset().mockResolvedValue({ status: 'ok', rows: [part], truncated: false })
  })

  it('starts with an empty site and saves none when the scope is "All sites"', async () => {
    const { initial, saved } = await raise({ country: 'KSA', site: 'all' })
    expect(initial).toBe('')
    expect(saved.site).toBeNull()
    expect(saved.status).toBe('draft')
  })

  it('saves none when "all" is typed into the site box', async () => {
    const { saved } = await raise({ country: 'KSA', site: 'all' }, ' All ')
    expect(saved.site).toBeNull()
  })

  it('keeps the chosen site', async () => {
    const { initial, saved } = await raise({ country: 'KSA', site: 'NHC' })
    expect(initial).toBe('NHC')
    expect(saved.site).toBe('NHC')
  })
})
