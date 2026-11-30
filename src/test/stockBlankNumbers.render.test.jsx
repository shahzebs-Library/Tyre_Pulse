/**
 * A cleared stock number field stays blank and is never saved as 0.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { render, screen, fireEvent, cleanup, within, act } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { setNumberInputMode } from '../lib/numberInputMode'

const h = vi.hoisted(() => ({ update: vi.fn(), post: vi.fn(), records: [] }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1', role: 'Admin' }, isSuperAdmin: true, hasCapability: () => true }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCountry: 'KSA', appSettings: {}, workingContext: {} }) }))
vi.mock('../contexts/TenantContext', () => ({ useTenant: () => ({ branding: {} }) }))
vi.mock('../contexts/LanguageContext', () => { const t = (key) => key; return { useLanguage: () => ({ t, language: 'en', isRTL: false }) } })
vi.mock('../lib/api', () => ({
  stock: {
    listStockRecords: async () => h.records,
    listTyreIssuesInRange: async () => [],
    listTyreIssuesSince: async () => [],
    listRegisterCatalog: async () => ({ canonical: [], variants: [], aliases: [] }),
    listConsumptionSince: async () => [],
    listStockMovements: async () => [],
    updateStockRecord: h.update,
    postStockMovement: h.post,
  },
}))
vi.mock('../lib/api/sites', () => ({ listSites: async () => [] }))
vi.mock('../lib/api/stockQuickEntry', () => ({ transferStockEntry: vi.fn(), searchStockItems: async () => [], saveStockEntry: vi.fn() }))
// The register is the page's own view; the hub around it is not under test.
vi.mock('../components/inventory/InventoryHub', () => ({ default: ({ renderRegister }) => renderRegister() }))
vi.mock('../components/stock/ReorderLevelsPanel', () => ({ default: () => null }))
vi.mock('../components/stock/StockMovementsPanel', () => ({ default: () => null }))
vi.mock('../components/stock/StockIncomingPanel', () => ({ default: () => null }))
vi.mock('../components/stock/StockItemLocations', () => ({ default: () => null }))
vi.mock('../components/workflow/EntityApprovalPanel', () => ({ default: () => null }))
vi.mock('../components/ui/PageHeader', () => ({ default: ({ title }) => <h1>{title}</h1> }))
vi.mock('react-chartjs-2', () => ({ Bar: () => null }))
import StockManagement from '../pages/StockManagement'

const row = (id, site) => ({ id, site, country: 'KSA', description: `Tyre ${id}`, stock_qty: 24, min_level: 5, critical_level: 3 })
const touch = (coarse) => { window.matchMedia = vi.fn((q) => ({ matches: coarse && q === '(pointer: coarse)', addEventListener: () => {}, removeEventListener: () => {} })) }
const mount = () => render(<MemoryRouter><StockManagement /></MemoryRouter>)
const levelInputs = () => [...document.querySelectorAll('[role="dialog"] input[type="number"]')]
/** The register's cells are rebuilt when the item detail arrives, so wait for it. */
const rowButton = async (name) => {
  await screen.findAllByRole('button', { name })
  await act(() => new Promise((resolve) => setTimeout(resolve, 20)))
  return screen.getAllByRole('button', { name })[0]
}
const openEdit = async () => {
  mount()
  fireEvent.click(await rowButton('stock.table.edit'))
  return levelInputs()
}
const save = () => fireEvent.click(screen.getByRole('button', { name: 'stock.form.save' }))

beforeEach(() => { localStorage.clear(); setNumberInputMode('pad'); touch(false); h.records = [row('a', 'SITE-A'), row('b', 'SITE-B')]; h.update.mockReset().mockResolvedValue(null); h.post.mockReset() })
afterEach(() => { cleanup(); delete window.matchMedia })

describe('stock levels', () => {
  it.each([[1, 'minimum'], [2, 'critical']])('keeps a cleared level blank and refuses to save it (%s: %s)', async (index) => {
    const input = (await openEdit())[index]
    fireEvent.change(input, { target: { value: '' } })
    expect(input.value).toBe('')
    save()
    expect(await screen.findByText('wmsissue.stockreg.levelsRequired')).toBeTruthy()
    expect(h.update).not.toHaveBeenCalled()
  })

  it('still saves a level of 0 that was typed on purpose', async () => {
    const [, min] = await openEdit()
    fireEvent.change(min, { target: { value: '0' } })
    save()
    await vi.waitFor(() => expect(h.update).toHaveBeenCalledWith('a', expect.objectContaining({ min_level: 0, critical_level: 3 })))
  })

  it('shows the same blank on the number pad and in the form', async () => {
    touch(true)
    const [, min] = await openEdit()
    fireEvent.click(min)
    const pad = screen.getByRole('dialog', { name: 'stock.form.minLevel' })
    fireEvent.click(within(pad).getByRole('button', { name: 'common.numberPad.delete' }))
    expect(within(pad).getByText('common.numberPad.empty')).toBeTruthy()
    expect(min.value).toBe('')
    fireEvent.click(within(pad).getByRole('button', { name: 'common.numberPad.done' }))
    save()
    expect(await screen.findByText('wmsissue.stockreg.levelsRequired')).toBeTruthy()
    expect(h.update).not.toHaveBeenCalled()
  })
})

describe('stock quantities', () => {
  it('keeps a cleared transfer quantity blank and cannot post it', async () => {
    mount()
    fireEvent.click(await screen.findByText('stock.tabs.transfer'))
    const input = document.querySelector('form input[type="number"]')
    expect(input.value).toBe('1')
    fireEvent.change(input, { target: { value: '' } })
    expect(input.value).toBe('')
    expect(screen.getByRole('button', { name: 'stock.transfer.transferStock' }).disabled).toBe(true)
  })

  it('keeps a cleared adjustment blank and cannot post it', async () => {
    mount()
    fireEvent.click(await rowButton(/stock\.table\.movementHistoryTooltip/))
    const input = await screen.findByPlaceholderText('stock.historyModal.qtyChangePlaceholder')
    const post = screen.getByRole('button', { name: 'stock.historyModal.logMovementBtn' })
    fireEvent.change(input, { target: { value: '-4' } })
    expect(post.disabled).toBe(false)
    fireEvent.change(input, { target: { value: '' } })
    expect(input.value).toBe('')
    expect(post.disabled).toBe(true)
    expect(h.post).not.toHaveBeenCalled()
  })
})
