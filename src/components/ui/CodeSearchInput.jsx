/**
 * Drop-in replacement for <input> on a search box where people type codes.
 *
 * With a mouse it renders exactly the input it was given. On a touch device:
 *   pad="code"   (mostly digits, such as item codes) the number pad opens first,
 *                with "Keyboard" to switch; the choice is remembered, apart
 *                from the one for quantity fields.
 *   pad="mixed"  (letters needed, such as asset numbers and serials) the normal
 *                keyboard, with a small button that opens the pad.
 *
 * The value stays text: nothing is converted or reformatted. Results update as
 * typed, and "Done" does what Enter does on that box.
 *
 * A value that starts with a digit is a code and reads left to right, in every
 * language, so "310504-" is not shown reversed in Arabic or Urdu.
 */
import { forwardRef, useImperativeHandle, useRef, useState, useSyncExternalStore } from 'react'
import { flushSync } from 'react-dom'
import {
  getSearchInputMode, isCoarsePointer, setSearchInputMode, subscribeCoarsePointer, subscribeSearchInputMode,
} from '../../lib/numberInputMode'
import { domLabel, locked, padLayout, pressEnter, refocus, typeInto } from '../../lib/padField'
import NumberPad from './NumberPad'
import PadSwitch from './PadSwitch'

const CodeSearchInput = forwardRef(function CodeSearchInput({ pad = 'code', padLabel, ...props }, ref) {
  const coarse = useSyncExternalStore(subscribeCoarsePointer, isCoarsePointer, () => false)
  const mode = useSyncExternalStore(subscribeSearchInputMode, getSearchInputMode, () => 'pad')
  const inputRef = useRef(null)
  const [sheet, setSheet] = useState(null)
  const padUp = useRef(false)
  useImperativeHandle(ref, () => inputRef.current)
  // Only followed for a box the screen does not control.
  const [own, setOwn] = useState(props.defaultValue ?? '')
  const controlled = props.value !== undefined
  const dir = /^\d/.test(String((controlled ? props.value : own) ?? '')) ? 'ltr' : props.dir
  const onInput = (e) => { if (!controlled) setOwn(e.target.value); props.onInput?.(e) }

  const codes = pad === 'code'
  const padMode = codes && mode === 'pad'

  function open() {
    const el = inputRef.current
    if (locked(el)) return
    // Keep the box and its results above the sheet.
    el.scrollIntoView?.({ block: 'start' })
    padUp.current = true
    setSheet({ label: padLabel || domLabel(el) || props.placeholder || '', initial: el.value })
  }
  function close() {
    padUp.current = false
    setSheet(null)
  }
  function done() {
    flushSync(close)
    if (inputRef.current) pressEnter(inputRef.current)
  }
  function switchToKeyboard() {
    padUp.current = false
    flushSync(() => { if (codes) setSearchInputMode('keyboard'); setSheet(null) })
    refocus(inputRef.current, props.inputMode)
  }
  function switchToPad() {
    const el = inputRef.current
    if (locked(el)) return
    if (codes) {
      refocus(el, 'none')
      flushSync(() => setSearchInputMode('pad'))
    } else el.blur() // puts the keyboard away; the choice is for this entry only
    open()
  }

  if (!coarse) return <input {...props} ref={inputRef} dir={dir} onInput={onInput} />

  const layout = padLayout('tp-numpad-field tp-search-field', props, padMode)

  return (
    <div className={layout.wrapper}>
      <input
        {...props}
        className={layout.input}
        ref={inputRef}
        dir={dir}
        onInput={onInput}
        inputMode={padMode ? 'none' : props.inputMode}
        aria-haspopup={padMode ? 'dialog' : undefined}
        onClick={(e) => { props.onClick?.(e); if (padMode && !e.defaultPrevented) open() }}
        onBlur={(e) => { if (!padUp.current) props.onBlur?.(e) }}
      />
      {!padMode && <PadSwitch disabled={props.disabled || props.readOnly} label={padLabel || props['aria-label']} onClick={switchToPad} />}
      {sheet && (
        <NumberPad
          text
          label={sheet.label}
          value={props.value !== undefined ? props.value ?? '' : undefined}
          initialValue={sheet.initial}
          maxLength={props.maxLength}
          onChange={(value) => { if (!locked(inputRef.current)) typeInto(inputRef.current, value) }}
          onClose={close}
          onDone={done}
          onKeyboard={switchToKeyboard}
        />
      )}
    </div>
  )
})

export default CodeSearchInput
