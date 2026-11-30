/**
 * Drop-in replacement for <input> on number fields.
 *
 * With a mouse (fine pointer) it renders exactly the input it was given. On a
 * touch device it opens the in-app number pad instead of the on-screen
 * keyboard, or, if the person chose "Keyboard", keeps the device keyboard and
 * offers a small button to go back to the pad. The choice is remembered.
 *
 * The pad writes into the real input and fires its normal input event, so the
 * screen's own onChange, validation, min/max/step and value format all apply
 * unchanged. `inputMode="none"` hides the on-screen keyboard without making the
 * field read-only, so a hardware keyboard can still type into it.
 *
 * Extra props (never passed to the DOM):
 *   decimal        whether the field takes a decimal point (default: from step / inputMode)
 *   allowNegative  adds a sign key (stock adjustments)
 *   padLabel       heading on the pad (default: the field's own label)
 *   unit           unit shown beside the value
 */
import { forwardRef, useCallback, useEffect, useImperativeHandle, useRef, useState, useSyncExternalStore } from 'react'
import { flushSync } from 'react-dom'
import {
  getNumberInputMode, isCoarsePointer, setNumberInputMode, subscribeCoarsePointer, subscribeNumberInputMode,
} from '../../lib/numberInputMode'
import { domLabel, locked, padLayout, pressEnter, refocus, typeInto } from '../../lib/padField'
import NumberPad from './NumberPad'
import PadSwitch from './PadSwitch'

function takesDecimal({ decimal, step, inputMode }) {
  if (decimal !== undefined) return decimal
  if (inputMode === 'numeric') return false
  // A number field with no step took decimals on the device keyboard, so the
  // pad offers them too. Whole-number fields say so (step, inputMode or decimal).
  if (step === undefined || step === 'any' || inputMode === 'decimal') return true
  return !Number.isInteger(Number(step))
}

const NumberInput = forwardRef(function NumberInput({ decimal, allowNegative = false, padLabel, unit, ...props }, ref) {
  const coarse = useSyncExternalStore(subscribeCoarsePointer, isCoarsePointer, () => false)
  const mode = useSyncExternalStore(subscribeNumberInputMode, getNumberInputMode, () => 'pad')
  const inputRef = useRef(null)
  const [pad, setPad] = useState(null)
  const typedInPad = useRef(false)
  // A screen that saves when the field is left must not save while the pad is
  // up (the field loses focus to it), only once the pad is finished with.
  const padUp = useRef(false)
  const commitOnClose = useRef(false)
  useImperativeHandle(ref, () => inputRef.current)

  const isDecimal = takesDecimal({ decimal, step: props.step, inputMode: props.inputMode })
  // A signed field keeps the browser's default keyboard, which has a minus key.
  const keyboardMode = props.inputMode ?? (allowNegative ? undefined : isDecimal ? 'decimal' : 'numeric')

  const open = useCallback(() => {
    const el = inputRef.current
    if (locked(el)) return
    typedInPad.current = false
    commitOnClose.current = false
    padUp.current = true
    setPad({ label: padLabel || domLabel(el), initial: el.value })
  }, [padLabel])

  const change = useCallback((value) => {
    if (locked(inputRef.current)) return
    typedInPad.current = true
    typeInto(inputRef.current, value)
  }, [])

  // Focus returns to the field after the pad closes. If something was entered
  // on the pad, Enter there should behave as it normally does.
  function close() {
    commitOnClose.current = typedInPad.current && !!props.onBlur
    typedInPad.current = false
    padUp.current = false
    setPad(null)
  }

  // Runs after the pad has handed focus back: leave the field, so the screen
  // saves what was entered without waiting for another tap.
  useEffect(() => {
    if (pad || !commitOnClose.current) return
    commitOnClose.current = false
    const el = inputRef.current
    el?.focus()
    el?.blur()
  }, [pad])

  // Enter on a hardware keyboard while the pad is up: close it, then do what
  // Enter does on this field.
  function enterFromPad() {
    flushSync(close)
    if (inputRef.current) pressEnter(inputRef.current)
  }

  // A hardware keyboard types straight into the field and Enter is left alone.
  // Space, which a number never needs, brings the pad up.
  function onPadKeyDown(e) {
    props.onKeyDown?.(e)
    if (e.defaultPrevented || e.key !== ' ' || e.ctrlKey || e.metaKey || e.altKey || locked(inputRef.current)) return
    e.preventDefault()
    if (!e.repeat) open()
  }

  // Switching between pad and keyboard is not leaving the field: nothing is saved
  // until the person is finished with it.
  function switchToKeyboard() {
    padUp.current = true
    flushSync(() => { setNumberInputMode('keyboard'); setPad(null) })
    refocus(inputRef.current, keyboardMode)
    padUp.current = false
  }
  function switchToPad() {
    const el = inputRef.current
    if (locked(el)) return
    const wasTyping = document.activeElement === el
    padUp.current = true
    refocus(el, 'none')
    flushSync(() => setNumberInputMode('pad'))
    open()
    // What was typed on the keyboard is saved when the pad is finished with.
    if (wasTyping) typedInPad.current = true
  }

  if (!coarse) return <input {...props} ref={inputRef} />

  const padMode = mode === 'pad'
  const layout = padLayout('tp-numpad-field', props, padMode)
  return (
    <div className={layout.wrapper}>
      <input
        {...props}
        className={layout.input}
        ref={inputRef}
        inputMode={padMode ? 'none' : keyboardMode}
        aria-haspopup={padMode ? 'dialog' : undefined}
        onClick={(e) => { props.onClick?.(e); if (padMode && !e.defaultPrevented) open() }}
        onKeyDown={padMode ? onPadKeyDown : props.onKeyDown}
        onBlur={(e) => { if (!padUp.current) props.onBlur?.(e) }}
      />
      {!padMode && <PadSwitch disabled={props.disabled || props.readOnly} label={padLabel || props['aria-label']} onClick={switchToPad} />}
      {padMode && pad && (
        <NumberPad
          label={pad.label}
          unit={unit}
          value={props.value !== undefined ? props.value ?? '' : undefined}
          initialValue={pad.initial}
          decimal={isDecimal}
          negative={allowNegative}
          onChange={change}
          onClose={close}
          onEnter={enterFromPad}
          onKeyboard={switchToKeyboard}
        />
      )}
    </div>
  )
})

export default NumberInput
