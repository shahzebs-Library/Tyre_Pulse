import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { render, screen, fireEvent, within, act, cleanup } from '@testing-library/react'
import { useState } from 'react'
import NumberInput from '../components/ui/NumberInput'
import Modal from '../components/ui/Modal'
import PositionSheet from '../components/inspections/PositionSheet'
import { LanguageProvider } from '../contexts/LanguageContext'
import { commitValue, keyFromKeyboard, pressKey, toDraft } from '../lib/numberPad'
import { NUMBER_MODE_KEY, getNumberInputMode, setNumberInputMode } from '../lib/numberInputMode'

function setPointer(coarse) {
  window.matchMedia = vi.fn((query) => ({
    matches: coarse && query === '(pointer: coarse)', media: query,
    addEventListener: () => {}, removeEventListener: () => {},
  }))
}

/** A controlled field, as the screens hold it. `map` is the screen's own onChange rule. */
function Field({ initial = '', map = (v) => v, onValue, ...props }) {
  const [value, setValue] = useState(initial)
  return (
    <label>Quantity
      <NumberInput type="number" {...props} value={value}
        onChange={(e) => { const next = map(e.target.value); onValue?.(next); setValue(next) }} />
    </label>
  )
}

const field = () => document.querySelector('input')
const pad = () => screen.queryByRole('dialog', { name: 'Quantity' })
const openPad = () => { field().focus(); fireEvent.click(field()); return screen.getByRole('dialog', { name: 'Quantity' }) }
const tap = (name) => fireEvent.click(within(pad()).getByRole('button', { name }))
const type = (digits) => [...digits].forEach((d) => tap(d === '.' ? 'Decimal point' : d))

beforeEach(() => { localStorage.clear(); setNumberInputMode('pad'); setPointer(true) })
afterEach(() => { cleanup(); vi.useRealTimers(); delete window.matchMedia })

describe('number pad editing rules', () => {
  it('never turns a blank into zero', () => {
    expect(toDraft('')).toBe('')
    expect(toDraft(null)).toBe('')
    expect(pressKey('5', 'back')).toBe('')
    expect(commitValue('')).toBe('')
    expect(commitValue('-')).toBe('')
  })

  it('handles decimals, signs and leading zeros', () => {
    expect(pressKey('', '.', { decimal: true })).toBe('0.')
    expect(pressKey('1.5', '.', { decimal: true })).toBe('1.5')
    expect(pressKey('12', '.', { decimal: false })).toBe('12')
    expect(commitValue('12.')).toBe('12')
    expect(pressKey('0', '7')).toBe('7')
    expect(pressKey('-0', '7', { negative: true })).toBe('-7')
    expect(pressKey('5', 'sign', { negative: true })).toBe('-5')
    expect(pressKey('5', 'sign')).toBe('5')
  })

  it('reads hardware keys including Arabic digits', () => {
    expect(keyFromKeyboard('٧')).toBe('7')
    expect(keyFromKeyboard('۳')).toBe('3')
    expect(keyFromKeyboard(',')).toBe('.')
    expect(keyFromKeyboard('a')).toBeNull()
  })
})

describe('desktop with a mouse', () => {
  it('renders exactly the plain input and opens no pad', () => {
    setPointer(false)
    const { container } = render(<NumberInput type="number" inputMode="numeric" min="0" className="input" aria-label="Qty" value="4" onChange={() => {}} />)
    const plain = render(<input type="number" inputMode="numeric" min="0" className="input" aria-label="Qty" value="4" onChange={() => {}} />)
    expect(container.innerHTML).toBe(plain.container.innerHTML)
    fireEvent.click(container.querySelector('input'))
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(screen.queryByRole('button')).toBeNull()
  })

  it('treats a browser without matchMedia as desktop', () => {
    delete window.matchMedia
    render(<Field />)
    fireEvent.click(field())
    expect(pad()).toBeNull()
    expect(field().hasAttribute('inputmode')).toBe(false)
  })
})

describe('number pad on touch', () => {
  it('suppresses the on-screen keyboard and enters a value through the screen onChange', () => {
    const onValue = vi.fn()
    render(<Field onValue={onValue} unit="pcs" decimal={false} min="0" step="1" />)
    expect(field().getAttribute('inputmode')).toBe('none')
    expect(field().readOnly).toBe(false)
    const dialog = openPad()
    expect(within(dialog).getByText('Empty')).toBeTruthy()
    expect(within(dialog).getByText('pcs')).toBeTruthy()
    type('105')
    expect(onValue.mock.calls.map((c) => c[0])).toEqual(['1', '10', '105'])
    expect(field().value).toBe('105')
    expect(within(dialog).getByTestId('number-pad-value').textContent).toBe('105')
    expect(field().getAttribute('min')).toBe('0')
    tap('Done')
    expect(pad()).toBeNull()
    expect(document.activeElement).toBe(field())
  })

  it('keeps the digit order left to right and is portalled to the body', () => {
    const { container } = render(<Field />)
    const dialog = openPad()
    expect(container.contains(dialog)).toBe(false)
    const grid = dialog.querySelector('.tp-numpad-grid')
    expect(grid.getAttribute('dir')).toBe('ltr')
    expect([...grid.querySelectorAll('button')].slice(0, 3).map((b) => b.textContent)).toEqual(['1', '2', '3'])
  })

  it('keeps the decimal point on a number field without a step, as the device keyboard had it', () => {
    render(<><NumberInput type="number" aria-label="Rate" value="" onChange={() => {}} /><NumberInput type="number" step="1" aria-label="Count" value="" onChange={() => {}} /></>)
    const sheet = () => within(screen.getByRole('dialog'))
    fireEvent.click(screen.getByRole('spinbutton', { name: 'Rate' }))
    expect(sheet().queryByRole('button', { name: 'Decimal point' })).not.toBeNull()
    fireEvent.click(sheet().getByRole('button', { name: 'Done' }))
    fireEvent.click(screen.getByRole('spinbutton', { name: 'Count' }))
    expect(sheet().queryByRole('button', { name: 'Decimal point' })).toBeNull()
  })

  it('offers no decimal point on an integer field', () => {
    render(<Field inputMode="numeric" />)
    openPad()
    expect(within(pad()).queryByRole('button', { name: 'Decimal point' })).toBeNull()
    expect(within(pad()).queryByRole('button', { name: 'Change plus or minus' })).toBeNull()
    fireEvent.keyDown(pad(), { key: '4' })
    fireEvent.keyDown(pad(), { key: '.' })
    expect(field().value).toBe('4')
  })

  it('takes decimals where the field allows them and sends only complete numbers', () => {
    const onValue = vi.fn()
    render(<Field onValue={onValue} step="any" />)
    openPad()
    type('7.')
    expect(field().value).toBe('7')
    expect(screen.getByTestId('number-pad-value').textContent).toBe('7.')
    type('25')
    expect(onValue).toHaveBeenLastCalledWith('7.25')
    expect(field().value).toBe('7.25')
  })

  it('deletes one digit per press and clears on a long press, leaving a blank', () => {
    vi.useFakeTimers()
    const onValue = vi.fn()
    render(<Field initial="345" onValue={onValue} />)
    openPad()
    const back = () => within(pad()).getByRole('button', { name: /Delete last digit/ })
    fireEvent.pointerDown(back()); fireEvent.pointerUp(back()); fireEvent.click(back())
    expect(field().value).toBe('34')
    fireEvent.pointerDown(back())
    act(() => { vi.advanceTimersByTime(600) })
    fireEvent.pointerUp(back()); fireEvent.click(back())
    expect(field().value).toBe('')
    expect(onValue).toHaveBeenLastCalledWith('')
    type('8')
    expect(field().value).toBe('8')
  })

  it('edits a signed stock adjustment that the screen stores as a number', () => {
    const onValue = vi.fn()
    render(<Field initial={0} map={(v) => +v} onValue={onValue} decimal={false} allowNegative />)
    openPad()
    tap('Change plus or minus')
    type('12')
    expect(onValue).toHaveBeenLastCalledWith(-12)
    expect(field().value).toBe('-12')
    // A screen that turns a blank into 0 is shown as 0, never hidden as blank.
    for (const key of ['Backspace', 'Delete', 'Backspace']) fireEvent.keyDown(pad(), { key })
    expect(field().value).toBe('0')
    expect(screen.getByTestId('number-pad-value').textContent).toBe('0')
  })

  it('shows what the field really holds when the screen rewrites the value', () => {
    render(<Field map={(v) => (Number(v) > 20 ? '20' : v)} />)
    openPad()
    type('99')
    expect(field().value).toBe('20')
    expect(screen.getByTestId('number-pad-value').textContent).toBe('20')
    tap(/Delete last digit/)
    expect(field().value).toBe('2')
  })

  it('accepts a hardware keyboard, with Enter as Done', () => {
    render(<Field step="any" />)
    openPad()
    for (const key of ['4', '2', '.', '5', 'Backspace', '9']) fireEvent.keyDown(pad(), { key })
    expect(field().value).toBe('42.9')
    fireEvent.keyDown(pad(), { key: 'Enter' })
    expect(pad()).toBeNull()
  })

  it('still lets a hardware keyboard type straight into the field', () => {
    const onValue = vi.fn()
    render(<Field onValue={onValue} />)
    expect(field().disabled || field().readOnly).toBe(false)
    fireEvent.change(field(), { target: { value: '61' } })
    expect(onValue).toHaveBeenLastCalledWith('61')
  })

  it('does not open for a disabled or read-only field, or inside a disabled fieldset', () => {
    for (const node of [
      <Field key="d" disabled />,
      <Field key="r" readOnly />,
      <fieldset key="f" disabled><Field /></fieldset>,
    ]) {
      const view = render(node)
      fireEvent.click(field())
      expect(screen.queryByRole('dialog')).toBeNull()
      view.unmount()
    }
  })

  it('does not click the row that holds the field', () => {
    const onRow = vi.fn()
    render(<div onClick={onRow}><Field /></div>)
    openPad()
    onRow.mockClear()
    type('1')
    tap('Done')
    expect(onRow).not.toHaveBeenCalled()
  })

  it('does not submit the form that holds the field', () => {
    const onSubmit = vi.fn((e) => e.preventDefault())
    render(<form onSubmit={onSubmit}><Field required /></form>)
    openPad()
    type('3')
    tap('Done')
    expect(onSubmit).not.toHaveBeenCalled()
  })
})

describe('keyboard choice', () => {
  const switchButton = () => screen.queryByRole('button', { name: /^Number pad/ })

  it('switches to the numeric keyboard and back, remembering the choice', () => {
    render(<><Field step="any" aria-label="Quantity" /></>)
    openPad()
    tap('Keyboard')
    expect(pad()).toBeNull()
    expect(localStorage.getItem(NUMBER_MODE_KEY)).toBe('keyboard')
    expect(field().getAttribute('inputmode')).toBe('decimal')
    expect(document.activeElement).toBe(field())
    fireEvent.click(field())
    expect(pad()).toBeNull()
    expect(switchButton().getAttribute('aria-label')).toBe('Number pad: Quantity')
    fireEvent.click(switchButton())
    expect(localStorage.getItem(NUMBER_MODE_KEY)).toBe('pad')
    expect(pad()).toBeTruthy()
    expect(switchButton()).toBeNull()
    expect(field().getAttribute('inputmode')).toBe('none')
  })

  it('uses a remembered keyboard choice on every field, numeric for integers', () => {
    localStorage.setItem(NUMBER_MODE_KEY, 'keyboard')
    render(<><Field decimal={false} /><NumberInput decimal type="number" aria-label="Hours" value="" onChange={() => {}} /></>)
    const [a, b] = document.querySelectorAll('input')
    expect(a.getAttribute('inputmode')).toBe('numeric')
    expect(b.getAttribute('inputmode')).toBe('decimal')
    fireEvent.click(a)
    expect(screen.queryByRole('dialog')).toBeNull()
    expect(screen.getAllByRole('button', { name: /^Number pad/ })).toHaveLength(2)
  })

  it('disables the switch button on a disabled field', () => {
    localStorage.setItem(NUMBER_MODE_KEY, 'keyboard')
    render(<Field disabled />)
    expect(switchButton().disabled).toBe(true)
  })

  it('still works when storage is unavailable', () => {
    // The setup file may install a plain-object storage; jsdom's own lives on the prototype.
    const target = typeof Storage !== 'undefined' && window.localStorage instanceof Storage ? Storage.prototype : window.localStorage
    const get = vi.spyOn(target, 'getItem').mockImplementation(() => { throw new Error('blocked') })
    const set = vi.spyOn(target, 'setItem').mockImplementation(() => { throw new Error('blocked') })
    expect(vi.isMockFunction(localStorage.setItem)).toBe(true)
    render(<Field />)
    openPad()
    tap('Keyboard')
    expect(getNumberInputMode()).toBe('keyboard')
    expect(switchButton()).toBeTruthy()
    fireEvent.click(switchButton())
    expect(getNumberInputMode()).toBe('pad')
    expect(pad()).toBeTruthy()
    get.mockRestore(); set.mockRestore()
  })
})

describe('inside other dialogs', () => {
  it('Escape closes only the pad, and the modal keeps its focus trap', () => {
    const onClose = vi.fn()
    render(<Modal open onClose={onClose} title="Correct reading"><Field /></Modal>)
    openPad()
    expect(screen.getAllByRole('dialog')).toHaveLength(2)
    expect(document.activeElement).toBe(pad())
    type('6')
    fireEvent.keyDown(document.activeElement, { key: 'Escape' })
    expect(pad()).toBeNull()
    expect(onClose).not.toHaveBeenCalled()
    expect(screen.getByRole('dialog', { name: 'Correct reading' })).toBeTruthy()
    expect(document.activeElement).toBe(field())
    fireEvent.keyDown(document.activeElement, { key: 'Escape' })
    expect(onClose).toHaveBeenCalledTimes(1)
  })

  it('a tap outside the pad closes the pad but not the modal', () => {
    const onClose = vi.fn()
    render(<Modal open onClose={onClose} title="Correct reading"><Field /></Modal>)
    openPad()
    const backdrop = pad().parentElement
    fireEvent.mouseDown(backdrop)
    fireEvent.click(backdrop)
    expect(pad()).toBeNull()
    expect(onClose).not.toHaveBeenCalled()
  })

  it('records tyre pressure on the position sheet without closing it', () => {
    const onClose = vi.fn()
    function Sheet() {
      const [pos, setPos] = useState({ position: 'FL', label: 'FL', condition: 'Good', pressure: '' })
      return <PositionSheet pos={pos} posIdx={0} total={4} unfilledCount={4} lang="en"
        onUpdate={(k, v) => setPos((p) => ({ ...p, [k]: v }))} onNext={() => {}} onPrev={() => {}} onClose={onClose} />
    }
    render(<Sheet />)
    const input = screen.getByLabelText('Pressure (PSI)')
    fireEvent.click(input)
    const dialog = screen.getByRole('dialog', { name: 'Pressure (PSI) | FL' })
    expect(within(dialog).queryByRole('button', { name: 'Decimal point' })).toBeNull()
    for (const d of ['1', '1', '8']) fireEvent.click(within(dialog).getByRole('button', { name: d }))
    expect(input.value).toBe('118')
    fireEvent.keyDown(dialog, { key: 'Escape' })
    expect(screen.queryByRole('dialog', { name: 'Pressure (PSI) | FL' })).toBeNull()
    expect(onClose).not.toHaveBeenCalled()
  })

  it('speaks Arabic with the digits still left to right', async () => {
    localStorage.setItem('tp_language', 'ar')
    const spy = vi.spyOn(window.navigator, 'language', 'get').mockReturnValue('ar-SA')
    render(<LanguageProvider><Field /></LanguageProvider>)
    fireEvent.click(field())
    const dialog = screen.getByRole('dialog', { name: 'Quantity' })
    expect(await within(dialog).findByRole('button', { name: 'تم' })).toBeTruthy()
    expect(within(dialog).getByRole('button', { name: /لوحة المفاتيح/ })).toBeTruthy()
    expect(dialog.querySelector('.tp-numpad-grid').getAttribute('dir')).toBe('ltr')
    spy.mockRestore()
  })
})

describe('a hardware keyboard on a touch device', () => {
  const enter = (extra) => fireEvent.keyDown(field(), { key: 'Enter', ...extra })
  const space = (extra) => fireEvent.keyDown(field(), { key: ' ', ...extra })
  const enterOnPad = (extra) => fireEvent.keyDown(pad(), { key: 'Enter', ...extra })
  const release = () => fireEvent.keyUp(document.activeElement || document.body, { key: 'Enter' })
  afterEach(() => { fireEvent.keyUp(document.body, { key: 'Enter' }) })

  it('leaves Enter to the field and the browser', () => {
    const onKeyDown = vi.fn()
    render(<Field onKeyDown={onKeyDown} />)
    field().focus()
    expect(enter()).toBe(true) // not prevented, so the browser still submits
    expect(pad()).toBeNull()
    fireEvent.change(field(), { target: { value: '5' } })
    expect(enter()).toBe(true)
    expect(onKeyDown).toHaveBeenCalledTimes(2)
  })

  it('opens the pad with Space', () => {
    render(<Field />)
    field().focus()
    expect(space()).toBe(false) // default prevented
    expect(pad()).toBeTruthy()
  })

  it('does not open with Space when the screen handles it, the field is locked or the keyboard was chosen', () => {
    const view = render(<Field onKeyDown={(e) => e.preventDefault()} />)
    space()
    expect(pad()).toBeNull()
    view.unmount()
    const off = render(<Field disabled />)
    space()
    expect(pad()).toBeNull()
    off.unmount()
    localStorage.setItem(NUMBER_MODE_KEY, 'keyboard')
    render(<Field />)
    expect(space()).toBe(true)
    expect(pad()).toBeNull()
  })

  it('on Enter in the pad closes it and runs the field\u2019s own Enter action once, even when held', () => {
    const added = vi.fn()
    const submit = vi.fn((e) => e.preventDefault())
    // A part-entry row: Enter adds the part instead of saving the whole record.
    function PartEntry() {
      const [qty, setQty] = useState('')
      return (
        <form onSubmit={submit}>
          <label>Quantity
            <NumberInput type="number" value={qty} onChange={(e) => setQty(e.target.value)}
              onKeyDown={(e) => { if (e.key === 'Enter') { e.preventDefault(); added(qty) } }} />
          </label>
          <button>Save</button>
        </form>
      )
    }
    render(<PartEntry />)
    openPad()
    type('12')
    enterOnPad()
    expect(pad()).toBeNull()
    expect(added).toHaveBeenCalledTimes(1)
    expect(added).toHaveBeenCalledWith('12')
    expect(submit).not.toHaveBeenCalled()
    expect(enter({ repeat: true })).toBe(false)
    expect(added).toHaveBeenCalledTimes(1)
    release()
    enter()
    expect(added).toHaveBeenCalledTimes(2)
  })

  const inForm = (onSubmit, extra, required) => render(
    <form onSubmit={(e) => { e.preventDefault(); onSubmit() }}>
      <Field />
      {required && <input aria-label="Reason" required />}
      {extra}
    </form>,
  )
  const finish = () => { openPad(); type('3'); enterOnPad() }

  it('submits the form on Enter in the pad as the browser would, and only once when held', () => {
    const onSubmit = vi.fn()
    inForm(onSubmit, <button>Save</button>)
    finish()
    expect(pad()).toBeNull()
    expect(onSubmit).toHaveBeenCalledTimes(1)
    expect(enter({ repeat: true })).toBe(false)
    expect(fireEvent.keyDown(screen.getByRole('button', { name: 'Save' }), { key: 'Enter', repeat: true })).toBe(false)
    expect(onSubmit).toHaveBeenCalledTimes(1)
  })

  it('respects a disabled submit button, validation and the several-fields rule', () => {
    const onSubmit = vi.fn()
    let view = inForm(onSubmit, <button disabled>Save</button>)
    finish()
    view.unmount()
    view = inForm(onSubmit, <button>Save</button>, true)
    finish()
    view.unmount()
    view = inForm(onSubmit, <input aria-label="Note" />)
    finish()
    view.unmount()
    expect(onSubmit).not.toHaveBeenCalled()
    inForm(onSubmit)
    finish()
    expect(onSubmit).toHaveBeenCalledTimes(1)
  })

  it('ignores a repeated Enter while the pad is up', () => {
    const onSubmit = vi.fn()
    inForm(onSubmit, <button>Save</button>)
    openPad()
    type('3')
    expect(enterOnPad({ repeat: true })).toBe(false)
    expect(pad()).toBeTruthy()
    expect(onSubmit).not.toHaveBeenCalled()
  })

  it('treats Enter on the Done button like Enter on the pad, and does not let a tapped key keep the focus', () => {
    const onSubmit = vi.fn()
    inForm(onSubmit, <button>Save</button>)
    openPad()
    expect(fireEvent.mouseDown(within(pad()).getByRole('button', { name: '4' }))).toBe(false)
    type('4')
    fireEvent.keyDown(within(pad()).getByRole('button', { name: 'Done' }), { key: 'Enter' })
    expect(pad()).toBeNull()
    expect(onSubmit).toHaveBeenCalledTimes(1)
  })
})

describe('values the keys cannot edit', () => {
  it('keeps an exponent value, and never appends to or trims it', () => {
    expect(toDraft('1e+21')).toBe('1e+21')
    expect(pressKey('1e+21', '5', { decimal: true })).toBe('1e+21')
    expect(pressKey('1e+21', '.', { decimal: true })).toBe('1e+21')
    expect(pressKey('1e+21', 'back')).toBe('')
    expect(pressKey('1e+21', 'sign', { negative: true })).toBe('-1e+21')
    expect(toDraft('twelve')).toBe('twelve')
    expect(pressKey('twelve', '1')).toBe('twelve')
  })

  it('shows an existing large number and leaves the field untouched until it is deleted', () => {
    const onValue = vi.fn()
    render(<Field initial={1e21} map={(v) => (v === '' ? '' : Number(v))} onValue={onValue} step="any" />)
    openPad()
    expect(screen.getByTestId('number-pad-value').textContent).toBe('1e+21')
    type('5')
    expect(onValue).not.toHaveBeenCalled()
    expect(field().value).toBe('1e+21')
    tap(/Delete last digit/)
    type('5')
    expect(field().value).toBe('5')
  })
})

describe('placement in the screen layout', () => {
  const draw = () => render(<NumberInput type="number" aria-label="Quantity" className="input sm:col-span-2 mt-1" value="" onChange={() => {}} />)
  const wrapper = () => field().parentElement

  it('stays out of layout while the pad is used, so the field keeps its own classes', () => {
    draw()
    expect(wrapper().classList.contains('tp-numpad-bare')).toBe(true)
    expect(field().className).toBe('input sm:col-span-2 mt-1')
  })

  it('takes over the span and margins once it holds the keyboard button', () => {
    localStorage.setItem(NUMBER_MODE_KEY, 'keyboard')
    draw()
    expect(wrapper().classList.contains('tp-numpad-bare')).toBe(false)
    expect(wrapper().classList.contains('sm:col-span-2')).toBe(true)
    expect(wrapper().classList.contains('mt-1')).toBe(true)
    expect(field().classList.contains('mt-1')).toBe(false)
    expect(field().classList.contains('tp-numpad-fixed')).toBe(false)
  })

  it('keeps a fixed width on a narrow field', () => {
    localStorage.setItem(NUMBER_MODE_KEY, 'keyboard')
    render(<NumberInput type="number" aria-label="Quantity" className="input w-20" value="" onChange={() => {}} />)
    expect(field().classList.contains('tp-numpad-fixed')).toBe(true)
  })
})

describe('a field that saves when it is left, switched to the keyboard mid-entry', () => {
  it('keeps what was typed on the pad and saves it when the field is left', () => {
    const save = vi.fn()
    render(<NumberInput type="number" step="1" aria-label="Quantity" defaultValue="2" onBlur={(e) => save(e.target.value)} />)
    openPad()
    fireEvent.click(within(pad()).getByRole('button', { name: /^Delete last digit/ }))
    type('7')
    expect(save).not.toHaveBeenCalled()
    tap('Keyboard')
    expect(save).not.toHaveBeenCalled()
    expect(field().value).toBe('7')
    expect(document.activeElement).toBe(field())
    act(() => field().blur())
    expect(save).toHaveBeenCalledTimes(1)
    expect(save).toHaveBeenLastCalledWith('7')
  })

  it('does not save when the pad is brought back mid-entry, only when it is finished with', () => {
    const save = vi.fn()
    render(<NumberInput type="number" step="1" aria-label="Quantity" defaultValue="2" onBlur={(e) => save(e.target.value)} />)
    openPad()
    tap('Keyboard')
    fireEvent.change(field(), { target: { value: '9' } })
    const button = screen.getByRole('button', { name: /number pad/i })
    // The tap must not take the focus out of the field.
    expect(fireEvent.mouseDown(button)).toBe(false)
    fireEvent.click(button)
    expect(pad()).toBeTruthy()
    expect(save).not.toHaveBeenCalled()
    tap('Done')
    expect(save).toHaveBeenCalledTimes(1)
    expect(save).toHaveBeenLastCalledWith('9')
  })
})
