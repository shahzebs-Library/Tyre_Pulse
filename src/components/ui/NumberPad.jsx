/**
 * The in-app number pad: a bottom sheet with large keys, used by NumberInput on
 * touch devices. Every key updates the field at once, exactly as typing would;
 * Done, Escape and a tap outside only close the sheet. `onEnter` runs for Enter
 * on a hardware keyboard (default: the same as Done).
 *
 * `text` is the search-box form (CodeSearchInput): the value is plain text, the
 * bottom-left key is a hyphen, and `onDone` runs for Done instead of onClose.
 */
import { useEffect, useId, useRef, useState } from 'react'
import { createPortal } from 'react-dom'
import { Check, Delete, Keyboard } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'
import { commitValue, keyFromKeyboard, pressKey, pressText, toDraft } from '../../lib/numberPad'
import useDialogBehavior from './useDialogBehavior'
import './numberPad.css'

export const LONG_PRESS_MS = 500

// The sheet is portalled, but React events still bubble through the component
// tree. Without this a tap on a key would also click the row or card that
// happens to hold the field.
const stop = (e) => e.stopPropagation()

export default function NumberPad({
  label, unit, value, initialValue, decimal = false, negative = false, text = false, maxLength,
  onChange, onClose, onDone = onClose, onEnter = onDone, onKeyboard,
}) {
  const { t } = useLanguage()
  const panelRef = useRef(null)
  const id = useId()
  // `sent` is what the field last received from the pad (null: nothing yet).
  const asDraft = (v) => (text ? String(v ?? '') : toDraft(v))
  const [entry, setEntry] = useState(() => ({ draft: asDraft(value ?? initialValue), sent: null }))
  const hold = useRef({ timer: null, fired: false })

  useDialogBehavior(true, panelRef, onClose)
  useEffect(() => () => clearTimeout(hold.current.timer), [])

  // If the screen refused or rewrote what was sent (a clamp, a read-only
  // moment), show what the field really holds. That includes a screen that
  // turns a blank into 0: the pad never shows "Empty" over a stored number.
  const external = value === undefined || value === null ? null : String(value)
  const { draft, sent } = entry
  const diverged = sent !== null && external !== null && external !== sent
    && (text || external === '' || sent === '' || Number(external) !== Number(sent))
  const shown = diverged ? asDraft(external) : draft
  const shownRef = useRef(shown)
  shownRef.current = shown

  function press(key) {
    const next = text ? pressText(shownRef.current, key, { maxLength }) : pressKey(shownRef.current, key, { decimal, negative })
    if (next === shownRef.current) return
    shownRef.current = next
    const out = text ? next : commitValue(next)
    setEntry({ draft: next, sent: out })
    onChange(out)
  }

  function startHold() {
    clearTimeout(hold.current.timer)
    hold.current.fired = false
    hold.current.timer = setTimeout(() => { hold.current.fired = true; press('clear') }, LONG_PRESS_MS)
  }
  const endHold = () => clearTimeout(hold.current.timer)
  function backspace() {
    // The click that follows a long press must not delete a second time.
    if (hold.current.fired) { hold.current.fired = false; return }
    press('back')
  }

  // A hardware keyboard attached to a touch device types straight into the pad.
  function onKeyDown(e) {
    e.stopPropagation()
    if (e.ctrlKey || e.metaKey || e.altKey) return
    if (e.key === 'Enter') {
      // Enter on a focused key or on "Keyboard" presses that button.
      const button = e.target.closest?.('button')
      if (button && !button.classList.contains('tp-numpad-done')) return
      e.preventDefault()
      if (!e.repeat) onEnter()
      return
    }
    // Space on a focused button presses that button, even where Space can be typed.
    if (e.key === ' ' && e.target.closest?.('button')) return
    // A search takes letters too, exactly as typed.
    const key = !text ? keyFromKeyboard(e.key)
      : e.key === 'Backspace' || e.key === 'Delete' ? 'back' : e.key.length === 1 ? e.key : null
    if (!key) return
    e.preventDefault()
    press(key)
  }

  // A tapped key does not take the focus, so a hardware Enter that follows still
  // finishes the entry instead of pressing the key again.
  const keepFocus = (e) => e.preventDefault()
  const digit = (d) => (
    <button key={d} type="button" className="tp-numpad-key" onMouseDown={keepFocus} onClick={() => press(d)}>{d}</button>
  )
  const sign = negative && (
    <button type="button" className="tp-numpad-key" onMouseDown={keepFocus} onClick={() => press('sign')} aria-label={t('common.numberPad.sign')}>+/−</button>
  )

  return createPortal(
    <div
      className={text ? 'tp-numpad-overlay tp-numpad-search' : 'tp-numpad-overlay'}
      onMouseDown={stop}
      onClick={(e) => { e.stopPropagation(); if (e.target === e.currentTarget) onClose() }}
      onPointerDown={stop}
      onPointerUp={stop}
      onTouchStart={stop}
      onTouchEnd={stop}
      onKeyDown={onKeyDown}
      onKeyUp={stop}
      onChange={stop}
    >
      <div ref={panelRef} role="dialog" aria-modal="true" aria-labelledby={`${id}-label`} aria-describedby={`${id}-value`} tabIndex={-1} className="tp-numpad">
        <div className="tp-numpad-head">
          <p id={`${id}-label`} className="tp-numpad-label">{label || t('common.numberPad.enter')}</p>
          <button type="button" className="tp-numpad-switch" onClick={onKeyboard}>
            <Keyboard size={20} aria-hidden="true" /> {t('common.numberPad.keyboard')}
          </button>
        </div>
        <p id={`${id}-value`} className="tp-numpad-value" aria-live="polite" aria-atomic="true">
          {shown === ''
            ? <span className="tp-numpad-empty">{t('common.numberPad.empty')}</span>
            : <bdi dir="ltr" data-testid="number-pad-value">{shown}</bdi>}
          {unit ? <span className="tp-numpad-unit"><bdi>{unit}</bdi></span> : null}
        </p>
        {decimal && negative && <div className="tp-numpad-extra" dir="ltr">{sign}</div>}
        {/* Digits keep the 1-2-3 order in right-to-left languages too. */}
        <div className="tp-numpad-grid" dir="ltr">
          {['1', '2', '3', '4', '5', '6', '7', '8', '9'].map(digit)}
          {text
            ? <button type="button" className="tp-numpad-key" onMouseDown={keepFocus} onClick={() => press('-')} aria-label={t('common.numberPad.hyphen')}>-</button>
            : decimal
            ? <button type="button" className="tp-numpad-key" onMouseDown={keepFocus} onClick={() => press('.')} aria-label={t('common.numberPad.decimal')}>.</button>
            : sign || <span aria-hidden="true" />}
          {digit('0')}
          <button type="button" className="tp-numpad-key" onMouseDown={keepFocus} aria-label={t('common.numberPad.delete')}
            onClick={backspace} onPointerDown={startHold} onPointerUp={endHold} onPointerLeave={endHold} onPointerCancel={endHold}
            onContextMenu={(e) => e.preventDefault()}>
            <Delete size={26} aria-hidden="true" />
          </button>
        </div>
        <div className="tp-numpad-foot">
          <button type="button" className="btn-primary tp-numpad-done" onClick={onDone}>
            <Check size={20} aria-hidden="true" /> {t('common.numberPad.done')}
          </button>
        </div>
      </div>
    </div>,
    document.body,
  )
}
