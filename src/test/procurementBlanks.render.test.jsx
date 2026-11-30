/**
 * A cleared tax % or received quantity is never written as 0.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { render, screen, fireEvent, cleanup, within, waitFor, act } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { setNumberInputMode } from '../lib/numberInputMode'

const h = vi.hoisted(() => ({ create: vi.fn(), update: vi.fn(), orders: [] }))
vi.mock('../lib/api/procurement', () => ({
  listPurchaseOrders: async () => ({ data: h.orders, error: null }),
  getSetting: async () => ({ data: null }),
  upsertSetting: async () => ({ error: null }),
  updatePurchaseOrder: h.update,
}))
vi.mock('../lib/api/procurementChain', () => ({
  createPurchaseOrderWithLines: h.create,
  addPurchaseOrderLines: async () => ({ failedLines: [] }),
  listPurchaseOrderLines: async () => [],
  newIdempotencyKey: () => 'k1',
}))
vi.mock('../components/procurement/ProcurementChainPanels', () => ({
  useProcurementCaps: () => ({ procure: true, receive: true, adminDelete: true, loading: false }),
  MaterialPicker: () => null,
  SupplierPicker: () => null,
}))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1', role: 'Admin' }, user: { id: 'u1' }, hasCapability: () => true }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCurrency: 'SAR', activeCountry: 'KSA', appSettings: {} }) }))
vi.mock('../contexts/TenantContext', () => ({ useTenant: () => ({ branding: {} }) }))
vi.mock('../components/workflow/EntityApprovalPanel', () => ({ default: () => null }))
vi.mock('../components/ui/PageHeader', () => ({ default: ({ title, actions }) => <div><h1>{title}</h1>{actions}</div> }))
vi.mock('../components/ui/TableNotInUse', () => ({ default: () => null }))
vi.mock('react-chartjs-2', () => ({ Bar: () => null, Doughnut: () => null, Line: () => null }))

import Procurement from '../pages/Procurement'
import { LanguageProvider } from '../contexts/LanguageContext'

const touch = (coarse) => { window.matchMedia = vi.fn((q) => ({ matches: coarse && q === '(pointer: coarse)', addEventListener: () => {}, removeEventListener: () => {} })) }
const mount = () => render(<LanguageProvider><MemoryRouter><Procurement /></MemoryRouter></LanguageProvider>)

beforeEach(() => {
  localStorage.clear(); setNumberInputMode('pad'); touch(false)
  h.orders = [{
    id: 'po1', po_number: 'PO-1', vendor_name: 'Acme', status: 'Ordered', priority: 'Normal', country: 'KSA', order_date: new Date().toISOString().slice(0, 10),
    items: [{ brand: 'B', size: 'S', quantity: 10, unit_price: 5, received_qty: 4 }], subtotal: 50, tax_amount: 0, total_amount: 50,
  }]
  h.create.mockReset().mockResolvedValue({ po: { id: 'po2', po_number: 'PO-2' }, failedLines: [] })
  h.update.mockReset().mockResolvedValue({ data: null, error: null })
  window.alert = vi.fn()
})
afterEach(() => { cleanup(); delete window.matchMedia })

async function newOrder() {
  mount()
  fireEvent.click(await screen.findByRole('button', { name: /New PO/ }))
  fireEvent.change(screen.getByPlaceholderText('e.g. Bridgestone SA'), { target: { value: 'Acme' } })
  fireEvent.change(screen.getByLabelText('Brand'), { target: { value: 'B' } })
  fireEvent.change(screen.getByLabelText('Size (e.g. 315/80R22.5)'), { target: { value: 'S' } })
  fireEvent.change(screen.getByLabelText('Qty'), { target: { value: '2' } })
  fireEvent.change(screen.getByLabelText('Unit Price (R)'), { target: { value: '100' } })
  fireEvent.click(screen.getByRole('button', { name: /^Add$/ }))
  return screen.getByLabelText(/tax/i, { selector: 'input' })
}
const save = () => fireEvent.click(screen.getByRole('button', { name: /^Create PO$|Create Purchase Order/ }))

describe('tax percent', () => {
  it('still defaults to 15 on a new order', async () => {
    expect((await newOrder()).value).toBe('15')
  })

  it('stays blank when cleared and refuses to save', async () => {
    const tax = await newOrder()
    fireEvent.change(tax, { target: { value: '' } })
    expect(tax.value).toBe('')
    save()
    expect(window.alert).toHaveBeenCalledWith('Enter the tax %. Enter 0 if there is no tax.')
    expect(h.create).not.toHaveBeenCalled()
  })

  it('takes a fractional rate typed on the number pad', async () => {
    touch(true)
    const tax = await newOrder()
    fireEvent.click(tax)
    const pad = () => screen.getAllByRole('dialog').at(-1)
    const press = (name) => fireEvent.click(within(pad()).getByRole('button', { name }))
    press(/^Delete last digit/)
    press(/^Delete last digit/)
    for (const key of ['7', 'Decimal point', '5']) press(key)
    press('Done')
    expect(tax.value).toBe('7.5')
    save()
    await waitFor(() => expect(h.create).toHaveBeenCalledTimes(1))
    expect(h.create.mock.calls[0][0]).toMatchObject({ tax_amount: 15, total_amount: 215 })
  })

  it('saves a 0 that was typed', async () => {
    const tax = await newOrder()
    fireEvent.change(tax, { target: { value: '0' } })
    save()
    await waitFor(() => expect(h.create).toHaveBeenCalledTimes(1))
    expect(h.create.mock.calls[0][0]).toMatchObject({ tax_amount: 0, total_amount: 200 })
  })
})

describe('received quantity', () => {
  const open = async () => {
    mount()
    const view = { name: /^View PO-1/ }
    await screen.findAllByRole('button', view)
    // The table cells are rebuilt while the page settles, so look again before clicking.
    await act(() => new Promise((resolve) => setTimeout(resolve, 20)))
    fireEvent.click(screen.getAllByRole('button', view)[0])
    return screen.findByDisplayValue('4')
  }

  it('writes nothing when the box is left blank, and shows the stored number again', async () => {
    const box = await open()
    fireEvent.change(box, { target: { value: '' } })
    fireEvent.blur(box)
    expect(h.update).not.toHaveBeenCalled()
    expect(box.value).toBe('4')
  })

  it('does the same after clearing it on the number pad', async () => {
    touch(true)
    const box = await open()
    box.focus()
    fireEvent.click(box)
    const pad = screen.getAllByRole('dialog').at(-1)
    fireEvent.click(within(pad).getByRole('button', { name: /Delete last digit/ }))
    fireEvent.click(within(pad).getByRole('button', { name: 'Done' }))
    await waitFor(() => expect(box.value).toBe('4'))
    expect(h.update).not.toHaveBeenCalled()
  })

  it('still writes a typed number, including 0', async () => {
    const box = await open()
    fireEvent.change(box, { target: { value: '0' } })
    fireEvent.blur(box)
    await waitFor(() => expect(h.update).toHaveBeenCalledTimes(1))
    expect(h.update.mock.calls[0][1].items[0].received_qty).toBe(0)
  })
})
