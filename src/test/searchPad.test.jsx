/**
 * The number pad on search boxes: the value stays text, the choice is kept apart
 * from the quantity fields, and a mouse desktop is untouched. Also the cases the
 * wider number-field rollout depends on.
 */
import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { useState } from 'react'
import { render, screen, fireEvent, cleanup, within, waitFor } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import {
  NUMBER_MODE_KEY, SEARCH_MODE_KEY, setNumberInputMode, setSearchInputMode,
} from '../lib/numberInputMode'
import { pressText } from '../lib/numberPad'

const api = vi.hoisted(() => ({ loadPickList: vi.fn(), confirmPick: vi.fn(), createPO: vi.fn() }))
vi.mock('../lib/api/floorWorkflow', () => api)
vi.mock('../lib/exportUtils', () => ({
  exportToExcel: vi.fn(), exportToPdf: vi.fn(), reportFileName: (...p) => p.join(' '),
  resolvePdfBrand: () => ({}), pdfHeader: vi.fn(), pdfFooter: vi.fn(), pdfEmptyState: vi.fn(), pdfTableTheme: () => ({}),
}))
vi.mock('../lib/api/purchaseOrders', () => ({
  listReplenishmentStock: async () => [],
  listReplenishmentTyreRecords: async () => [],
  generatePoNumber: async () => 'PO-1',
  createPurchaseOrder: api.createPO,
}))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1' }, user: { id: 'u1' } }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCurrency: 'SAR', activeCountry: 'KSA', appSettings: {} }) }))
vi.mock('../contexts/TenantContext', () => ({ useTenant: () => ({ branding: {} }) }))
vi.mock('../components/ui/PageHeader', () => ({ default: ({ title, actions }) => <div><h1>{title}</h1>{actions}</div> }))
vi.mock('react-chartjs-2', () => ({ Bar: () => null, Line: () => null }))

import CodeSearchInput from '../components/ui/CodeSearchInput'
import NumberInput from '../components/ui/NumberInput'
import { KitTable } from '../components/commandCenter/kit'
import { SearchBox } from '../components/inventory/InvUi'
import PickingPanel from '../components/inventory/PickingPanel'
import ReferencePicker from '../components/checklist/ReferencePicker'
import StockReplenishment from '../pages/StockReplenishment'
import { LanguageProvider } from '../contexts/LanguageContext'

const touch = (coarse) => {
  window.matchMedia = vi.fn((q) => ({ matches: coarse && q === '(pointer: coarse)', addEventListener: () => {}, removeEventListener: () => {} }))
}
const pad = () => screen.queryByRole('dialog')
const key = (name) => fireEvent.click(within(pad()).getByRole('button', { name }))
const type = (keys) => keys.forEach((k) => key(k === '-' ? 'Hyphen' : k))
const done = () => key('Done')

function Search({ mode = 'code', initial = '', onSearch = () => {}, onEnter = () => {}, ...rest }) {
  const [value, setValue] = useState(initial)
  return (
    <>
      <CodeSearchInput pad={mode} type="search" aria-label="Item search" value={value}
        onChange={(e) => { setValue(e.target.value); onSearch(e.target.value) }}
        onKeyDown={(e) => { if (e.key === 'Enter') onEnter(value) }} {...rest} />
      <output data-testid="value">{JSON.stringify(value)}</output>
    </>
  )
}
const field = () => screen.getByLabelText('Item search', { selector: 'input' })
const stored = () => screen.getByTestId('value').textContent

beforeEach(() => {
  localStorage.clear()
  setNumberInputMode('pad')
  setSearchInputMode('pad')
  localStorage.clear()
  touch(true)
  api.loadPickList.mockReset(); api.confirmPick.mockReset(); api.createPO.mockReset().mockResolvedValue({})
})
afterEach(() => { cleanup(); delete window.matchMedia })

describe('search text rules', () => {
  it('only adds to and trims the text', () => {
    expect(pressText('0', '0')).toBe('00')
    expect(pressText('00310504', '-')).toBe('00310504-')
    expect(pressText('31-O', 'back')).toBe('31-')
    expect(pressText('1234', '5', { maxLength: 4 })).toBe('1234')
    expect(pressText('1234', 'clear')).toBe('')
  })
})

describe('code search box', () => {
  it('is the plain input with a mouse', () => {
    touch(false)
    const { container } = render(<Search />)
    expect(container.firstChild.tagName).toBe('INPUT')
    expect(field().hasAttribute('inputmode')).toBe(false)
    fireEvent.click(field())
    expect(pad()).toBeNull()
    expect(screen.queryByRole('button')).toBeNull()
  })

  it('opens the pad first, keeps leading zeros and a hyphen, and updates as typed', () => {
    const onSearch = vi.fn()
    render(<Search onSearch={onSearch} />)
    expect(field().getAttribute('inputmode')).toBe('none')
    fireEvent.click(field())
    type(['0', '0', '3', '-'])
    expect(onSearch.mock.calls.map((c) => c[0])).toEqual(['0', '00', '003', '003-'])
    expect(stored()).toBe('"003-"')
  })

  it('runs what Enter does on Done, but not on Escape', () => {
    const onEnter = vi.fn()
    render(<Search onEnter={onEnter} />)
    fireEvent.click(field())
    type(['7'])
    fireEvent.keyDown(pad(), { key: 'Escape' })
    expect(pad()).toBeNull()
    expect(onEnter).not.toHaveBeenCalled()
    fireEvent.click(field())
    type(['5'])
    done()
    expect(onEnter).toHaveBeenCalledTimes(1)
    expect(onEnter).toHaveBeenCalledWith('75')
  })

  it('extends an existing code and respects maxLength', () => {
    render(<Search initial="0007" maxLength={5} />)
    fireEvent.click(field())
    expect(within(pad()).getByTestId('number-pad-value').textContent).toBe('0007')
    type(['1', '2'])
    expect(stored()).toBe('"00071"')
  })

  it('takes letters from a hardware keyboard while the pad is up', () => {
    render(<Search />)
    fireEvent.click(field())
    type(['3'])
    fireEvent.keyDown(pad(), { key: '-' })
    fireEvent.keyDown(pad(), { key: 'O' })
    expect(stored()).toBe('"3-O"')
  })

  it('switches to the keyboard for letters and remembers it, apart from quantities', () => {
    render(<><Search /><NumberInput type="number" aria-label="Quantity" defaultValue="" /></>)
    fireEvent.click(field())
    key('Keyboard')
    expect(pad()).toBeNull()
    expect(field().getAttribute('inputmode')).toBeNull()
    fireEvent.change(field(), { target: { value: '0310504-O' } })
    expect(stored()).toBe('"0310504-O"')
    expect(localStorage.getItem(SEARCH_MODE_KEY)).toBe('keyboard')
    expect(localStorage.getItem(NUMBER_MODE_KEY)).toBeNull()
    expect(screen.getByLabelText('Quantity', { selector: 'input' }).getAttribute('inputmode')).toBe('none')
  })

  it('keeps the pad when quantity fields were switched to the keyboard', () => {
    setNumberInputMode('keyboard')
    render(<Search />)
    expect(field().getAttribute('inputmode')).toBe('none')
    fireEvent.click(field())
    expect(pad()).toBeTruthy()
  })

  it('clicks the form’s own button on Done, unless the box handles Enter', () => {
    const submit = vi.fn((e) => e.preventDefault())
    const handled = vi.fn((e) => { if (e.key === 'Enter') e.preventDefault() })
    render(
      <>
        <form onSubmit={submit}><CodeSearchInput aria-label="Plain" defaultValue="" /><button>Go</button></form>
        <form onSubmit={submit}><CodeSearchInput aria-label="Scanner" defaultValue="" onKeyDown={handled} /><button>Add</button></form>
      </>,
    )
    fireEvent.click(screen.getByLabelText('Plain', { selector: 'input' }))
    done()
    expect(submit).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByLabelText('Scanner', { selector: 'input' }))
    done()
    expect(handled).toHaveBeenCalledTimes(1)
    expect(submit).toHaveBeenCalledTimes(1)
  })
})

describe('Space while the search pad is up', () => {
  const openPad = () => { render(<Search />); fireEvent.click(field()) }
  const button = (name) => within(pad()).getByRole('button', { name })

  it.each(['Done', 'Keyboard', '2'])('is left to a focused %s button', (name) => {
    openPad()
    type(['1', '2'])
    button(name).focus()
    // Not prevented: the browser then presses the button itself.
    expect(fireEvent.keyDown(button(name), { key: ' ' })).toBe(true)
    expect(stored()).toBe('"12"')
  })

  it('still types a space when no button is focused', () => {
    openPad()
    type(['1'])
    expect(fireEvent.keyDown(pad(), { key: ' ' })).toBe(false)
    expect(stored()).toBe('"1 "')
  })
})

describe('keys on a search box', () => {
  it('leaves Space and Enter to the box', () => {
    const onEnter = vi.fn()
    render(<Search initial="31" onEnter={onEnter} />)
    expect(fireEvent.keyDown(field(), { key: ' ' })).toBe(true)
    expect(fireEvent.keyDown(field(), { key: 'Enter' })).toBe(true)
    expect(pad()).toBeNull()
    expect(onEnter).toHaveBeenCalledTimes(1)
  })

  it('shows a value that starts with a digit left to right, and leaves words alone', () => {
    for (const coarse of [true, false]) {
      touch(coarse)
      const view = render(<Search initial="" />)
      expect(field().hasAttribute('dir')).toBe(false)
      fireEvent.change(field(), { target: { value: '310504-' } })
      expect(field().getAttribute('dir')).toBe('ltr')
      fireEvent.change(field(), { target: { value: '\u0632\u064a\u062a' } })
      expect(field().hasAttribute('dir')).toBe(false)
      view.unmount()
    }
    render(<CodeSearchInput aria-label="Free" defaultValue="" />)
    fireEvent.input(screen.getByLabelText('Free'), { target: { value: '15' } })
    expect(screen.getByLabelText('Free').getAttribute('dir')).toBe('ltr')
  })
})

describe('mixed search box', () => {
  it('starts on the keyboard, offers the pad and remembers nothing', () => {
    render(<Search mode="mixed" initial="TM" />)
    expect(field().getAttribute('inputmode')).toBeNull()
    fireEvent.click(field())
    expect(pad()).toBeNull()
    fireEvent.click(screen.getByRole('button', { name: 'Number pad: Item search' }))
    type(['3', '6', '0'])
    expect(stored()).toBe('"TM360"')
    key('Keyboard')
    expect(pad()).toBeNull()
    expect(localStorage.getItem(SEARCH_MODE_KEY)).toBeNull()
    expect(localStorage.getItem(NUMBER_MODE_KEY)).toBeNull()
    expect(field().getAttribute('inputmode')).toBeNull()
  })

  it('reaches the asset picker', () => {
    const onChange = vi.fn()
    render(<ReferencePicker source="asset" value="" onChange={onChange} country="KSA" />)
    fireEvent.click(screen.getByRole('button', { name: /^Number pad/ }))
    type(['4', '2'])
    done()
    expect(onChange).toHaveBeenCalledWith('42')
  })
})

describe('shared search box', () => {
  it('gets the pad only where it asks for it', () => {
    function Two() {
      const [a, setA] = useState('')
      return <><SearchBox pad="code" value={a} onChange={setA} placeholder="Item code" /><SearchBox value="" onChange={() => {}} placeholder="Notes" /></>
    }
    render(<Two />)
    fireEvent.click(screen.getByPlaceholderText('Notes'))
    expect(pad()).toBeNull()
    fireEvent.click(screen.getByPlaceholderText('Item code'))
    type(['0', '1'])
    expect(screen.getByPlaceholderText('Item code').value).toBe('01')
  })
})

describe('number fields that save when left', () => {
  it('shows the stored number and saves once, after Done', async () => {
    const save = vi.fn()
    render(<NumberInput type="number" aria-label="Received" defaultValue={4} onBlur={(e) => save(e.target.value)} />)
    const input = screen.getByLabelText('Received', { selector: 'input' })
    input.focus()
    fireEvent.click(input)
    expect(within(pad()).getByTestId('number-pad-value').textContent).toBe('4')
    expect(save).not.toHaveBeenCalled()
    type(['2'])
    expect(save).not.toHaveBeenCalled()
    done()
    await waitFor(() => expect(save).toHaveBeenCalledTimes(1))
    expect(save).toHaveBeenCalledWith('42')
  })
})

describe('number fields inside tables', () => {
  it('stays open while the table redraws', () => {
    function Table() {
      const [qty, setQty] = useState('')
      const columns = [{ key: 'qty', header: 'Qty', cell: () => <NumberInput type="number" aria-label="Row quantity" value={qty} onChange={(e) => setQty(e.target.value)} /> }]
      return <KitTable compact stableCells columns={columns} rows={[{ id: 1 }]} />
    }
    render(<Table />)
    const input = screen.getByLabelText('Row quantity', { selector: 'input' })
    fireEvent.click(input)
    type(['1', '2', '5'])
    expect(pad()).toBeTruthy()
    expect(screen.getByLabelText('Row quantity', { selector: 'input' })).toBe(input)
    expect(input.value).toBe('125')
  })

  it('keeps the pick quantity pad open on the picking screen', async () => {
    api.loadPickList.mockResolvedValue({
      status: 'ok', jobCard: 'JC1', workOrder: null,
      lines: [{ key: 'r:r1', source: 'reservation', reservationId: 'r1', stockId: 'st1', itemCode: 'A', site: 'NHC', locationPath: 'B01', qty: 2, onHand: 40 }],
    })
    render(<LanguageProvider><PickingPanel scope={{ country: 'KSA', site: 'all' }} can={() => true} /></LanguageProvider>)
    setNumberInputMode('keyboard')
    fireEvent.change(await screen.findByLabelText('Job card number'), { target: { value: 'JC1' } })
    fireEvent.submit(screen.getByLabelText('Job card number').closest('form'))
    await screen.findByDisplayValue('2')
    fireEvent.click(screen.getByRole('button', { name: /^Number pad/ }))
    const input = screen.getByDisplayValue('2')
    key('Delete last digit (hold to clear all)')
    type(['1', '5'])
    expect(pad()).toBeTruthy()
    expect(input.isConnected).toBe(true)
    expect(input.value).toBe('15')
  })
})

describe('purchase order lines', () => {
  it.each(['Quantity, line 1'])('offers no decimal point for the whole-number field %s', async (name) => {
    touch(true)
    render(<LanguageProvider><MemoryRouter><StockReplenishment /></MemoryRouter></LanguageProvider>)
    fireEvent.click(await screen.findByRole('tab', { name: /order/i }))
    fireEvent.click((await screen.findAllByRole('button', { name: 'Add line' }))[0])
    fireEvent.click(screen.getByRole('spinbutton', { name }))
    const pad = screen.getByRole('dialog')
    expect(within(pad).queryByRole('button', { name: 'Decimal point' })).toBeNull()
  })

  it('keeps a cleared quantity blank and will not create the order', async () => {
    touch(false)
    render(<LanguageProvider><MemoryRouter><StockReplenishment /></MemoryRouter></LanguageProvider>)
    fireEvent.click(await screen.findByRole('tab', { name: /order/i }))
    fireEvent.click((await screen.findAllByRole('button', { name: 'Add line' }))[0])
    const qty = screen.getByRole('spinbutton', { name: 'Quantity, line 1' })
    const price = screen.getByRole('spinbutton', { name: 'Unit cost, line 1' })
    fireEvent.change(screen.getByRole('textbox', { name: 'Supplier, line 1' }), { target: { value: 'Acme' } })
    fireEvent.change(price, { target: { value: '' } })
    expect(price.value).toBe('')
    fireEvent.change(qty, { target: { value: '' } })
    expect(qty.value).toBe('')
    fireEvent.click(screen.getByRole('button', { name: 'Create Purchase Order' }))
    expect(await screen.findByText('Enter a quantity on every order line.')).toBeTruthy()
    expect(api.createPO).not.toHaveBeenCalled()
  })

  it.each([[['1', '.', '2', '5'], 1.25], [['1', '.', '0', '5'], 1.05], [['0', '.', '0', '5'], 0.05]])('takes the decimal unit cost %j on the number pad as %s', async (keys, saved) => {
    touch(true)
    render(<LanguageProvider><MemoryRouter><StockReplenishment /></MemoryRouter></LanguageProvider>)
    fireEvent.click(await screen.findByRole('tab', { name: /order/i }))
    fireEvent.click((await screen.findAllByRole('button', { name: 'Add line' }))[0])
    fireEvent.change(screen.getByRole('textbox', { name: 'Supplier, line 1' }), { target: { value: 'Acme' } })
    fireEvent.click(screen.getByRole('spinbutton', { name: 'Unit cost, line 1' }))
    const pad = screen.getByRole('dialog')
    // Clear the starting value first, as a person would.
    for (let i = 0; i < 6; i += 1) fireEvent.click(within(pad).getByRole('button', { name: /^Delete last digit/ }))
    for (const key of keys) fireEvent.click(within(pad).getByRole('button', { name: key === '.' ? 'Decimal point' : key }))
    fireEvent.click(within(pad).getByRole('button', { name: 'Done' }))
    expect(screen.getByRole('spinbutton', { name: 'Unit cost, line 1' }).value).toBe(String(saved))
    fireEvent.click(screen.getByRole('button', { name: 'Create Purchase Order' }))
    await waitFor(() => expect(api.createPO).toHaveBeenCalledTimes(1))
    expect(api.createPO.mock.calls[0][0].items[0].unit_price).toBe(saved)
  })

  it('will not create the order when a unit cost was cleared', async () => {
    touch(false)
    render(<LanguageProvider><MemoryRouter><StockReplenishment /></MemoryRouter></LanguageProvider>)
    fireEvent.click(await screen.findByRole('tab', { name: /order/i }))
    fireEvent.click((await screen.findAllByRole('button', { name: 'Add line' }))[0])
    const price = screen.getByRole('spinbutton', { name: 'Unit cost, line 1' })
    fireEvent.change(screen.getByRole('textbox', { name: 'Supplier, line 1' }), { target: { value: 'Acme' } })
    fireEvent.change(price, { target: { value: '3' } })
    fireEvent.change(price, { target: { value: '' } })
    expect(price.value).toBe('')
    fireEvent.click(screen.getByRole('button', { name: 'Create Purchase Order' }))
    expect(await screen.findByText('Enter the unit cost on every order line. Enter 0 if it is free.')).toBeTruthy()
    expect(api.createPO).not.toHaveBeenCalled()
  })

  it.each([['0', 0], ['12.5', 12.5]])('saves a unit cost of "%s" as %s', async (typed, saved) => {
    touch(false)
    render(<LanguageProvider><MemoryRouter><StockReplenishment /></MemoryRouter></LanguageProvider>)
    fireEvent.click(await screen.findByRole('tab', { name: /order/i }))
    fireEvent.click((await screen.findAllByRole('button', { name: 'Add line' }))[0])
    const price = screen.getByRole('spinbutton', { name: 'Unit cost, line 1' })
    fireEvent.change(screen.getByRole('textbox', { name: 'Supplier, line 1' }), { target: { value: 'Acme' } })
    fireEvent.change(price, { target: { value: '3' } })
    fireEvent.change(price, { target: { value: typed } })
    fireEvent.click(screen.getByRole('button', { name: 'Create Purchase Order' }))
    await waitFor(() => expect(api.createPO).toHaveBeenCalledTimes(1))
    expect(api.createPO.mock.calls[0][0].items[0].unit_price).toBe(saved)
    const sent = api.createPO.mock.calls[0][0]
    expect(sent.total_amount).toBe(sent.items[0].quantity * saved)
  })
})
