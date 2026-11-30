/**
 * A search box inside a data form: Done on the pad, or Enter, ends the search
 * and never saves the form (it used to save a requisition line with no item).
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { useState } from 'react'
import { render, screen, fireEvent, cleanup, within, waitFor } from '@testing-library/react'
import { setSearchInputMode } from '../lib/numberInputMode'

const api = vi.hoisted(() => ({ getAssetMatches: vi.fn(), searchItems: vi.fn() }))
vi.mock('../lib/api/assets', () => ({ getAssetMatches: api.getAssetMatches }))
vi.mock('../lib/api/procurementChain', async (orig) => ({ ...(await orig()), searchItems: api.searchItems }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1' }, user: { id: 'u1' } }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCurrency: 'SAR', activeCountry: 'KSA', appSettings: {} }) }))

import PmVehicleLookup from '../components/PmVehicleLookup'
import { MaterialPicker } from '../components/procurement/ProcurementChainPanels'
import { LanguageProvider } from '../contexts/LanguageContext'

const touch = (coarse) => {
  window.matchMedia = vi.fn((q) => ({ matches: coarse && q === '(pointer: coarse)', addEventListener: () => {}, removeEventListener: () => {} }))
}
const pad = () => screen.queryByRole('dialog')
const key = (name) => fireEvent.click(within(pad()).getByRole('button', { name }))

function PlanForm({ submit, onSelect }) {
  const [value, setValue] = useState('TM-1')
  return (
    <form onSubmit={submit}>
      <PmVehicleLookup value={value} country="KSA" onChange={setValue} onSelect={onSelect} />
      <input aria-label="Plan name" defaultValue="Service" />
      <button type="submit">Save plan</button>
    </form>
  )
}

describe('search boxes inside data forms', () => {
  beforeEach(() => {
    touch(true)
    setSearchInputMode('pad')
    api.getAssetMatches.mockReset().mockResolvedValue({ rows: [{ asset_no: 'TM-1', country: 'KSA' }] })
    api.searchItems.mockReset().mockResolvedValue([])
  })
  afterEach(cleanup)

  it('Done on the vehicle box finds the vehicle and does not save the plan', async () => {
    const submit = vi.fn((e) => e.preventDefault())
    const onSelect = vi.fn()
    render(<PlanForm submit={submit} onSelect={onSelect} />)
    fireEvent.click(screen.getByRole('button', { name: /number pad/i }))
    key('Done')
    await waitFor(() => expect(onSelect).toHaveBeenCalledTimes(1))
    expect(api.getAssetMatches).toHaveBeenCalledWith('TM-1', 'KSA')
    expect(submit).not.toHaveBeenCalled()
  })

  it('Enter on the vehicle box with a mouse does not save the plan either', async () => {
    touch(false)
    const submit = vi.fn((e) => e.preventDefault())
    render(<PlanForm submit={submit} onSelect={vi.fn()} />)
    expect(fireEvent.keyDown(screen.getByPlaceholderText('Enter asset number'), { key: 'Enter' })).toBe(false)
    await waitFor(() => expect(api.getAssetMatches).toHaveBeenCalledTimes(1))
    expect(submit).not.toHaveBeenCalled()
  })

  it('Done on the material search does not save the form around it', () => {
    const submit = vi.fn((e) => e.preventDefault())
    render(
      <LanguageProvider>
        <form onSubmit={submit}>
          <MaterialPicker value={null} onPick={vi.fn()} country="KSA" />
          <button type="submit">Save</button>
        </form>
      </LanguageProvider>,
    )
    const box = screen.getByRole('textbox')
    fireEvent.click(box)
    key('3')
    key('1')
    key('Done')
    expect(box.value).toBe('31')
    expect(pad()).toBeNull()
    expect(submit).not.toHaveBeenCalled()
    expect(fireEvent.keyDown(box, { key: 'Enter' })).toBe(false)
  })
})
