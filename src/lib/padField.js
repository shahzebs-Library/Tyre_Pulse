/**
 * DOM helpers shared by the fields that open the in-app number pad.
 */

export const locked = (el) => !el || el.disabled || el.readOnly || el.matches(':disabled')

// The visible text of the field's own <label>, without its hints or buttons.
export function domLabel(el) {
  const named = el.getAttribute('aria-label')
  if (named) return named
  const by = el.getAttribute('aria-labelledby')
  const source = (by && document.getElementById(by.split(' ')[0])) || el.labels?.[0]
  if (!source) return ''
  const copy = source.cloneNode(true)
  copy.querySelectorAll('input, select, textarea, button, small, p, [role="alert"]').forEach((n) => n.remove())
  return copy.textContent.replace(/\s+/g, ' ').trim()
}

// Write through the browser's own setter so React sees a real change and calls
// the field's onChange with a real event.
export function typeInto(el, value) {
  const setter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, 'value').set
  setter.call(el, value)
  el.dispatchEvent(new Event('input', { bubbles: true }))
}

// Fields that stop a form from submitting on Enter when there is more than one
// of them and no submit button (the HTML rule for implicit submission).
const BLOCKS_SUBMIT = ['text', 'search', 'url', 'tel', 'email', 'password', 'date', 'month', 'week', 'time', 'datetime-local', 'number']

// The pad closed on an Enter that may still be held down. Its repeats must not
// reach the field or button behind and act a second time.
function swallowHeldEnter() {
  const stop = () => {
    document.removeEventListener('keydown', down, true)
    document.removeEventListener('keyup', up, true)
    window.removeEventListener('blur', stop)
  }
  const down = (e) => {
    if (e.key !== 'Enter') return
    if (!e.repeat) { stop(); return }
    e.preventDefault()
    e.stopPropagation()
  }
  const up = (e) => { if (e.key === 'Enter') stop() }
  document.addEventListener('keydown', down, true)
  document.addEventListener('keyup', up, true)
  window.addEventListener('blur', stop)
}

// What the Enter key does on a field: the field's own handler, then, unless that
// prevented it, the form submission the browser would make.
export function pressEnter(el) {
  const proceed = el.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter', code: 'Enter', bubbles: true, cancelable: true }))
  swallowHeldEnter()
  if (!proceed || !el.form) return
  const controls = Array.from(el.form.elements)
  const button = controls.find((n) => n.type === 'submit' || n.type === 'image')
  // A disabled button ignores the click, as it ignores Enter.
  if (button) button.click()
  else if (controls.filter((n) => n.tagName === 'INPUT' && BLOCKS_SUBMIT.includes(n.type)).length === 1) el.form.requestSubmit?.()
}

// The focus has to move inside the tap, or phones will not raise the keyboard.
export function refocus(el, inputMode) {
  if (!el) return
  if (inputMode) el.setAttribute('inputmode', inputMode)
  else el.removeAttribute('inputmode')
  el.blur()
  el.focus()
}

// The wrapper a pad field adds must not move the field. While the pad is the
// input method the wrapper takes no part in layout (display: contents), so the
// input sits in its grid or row exactly as on a desktop. With the keyboard the
// wrapper holds the field and its button, so it takes over the field's place in
// the parent (span, flex, width, margins).
const PLACE = /^(?:[\w-]+:)*-?(?:col-|row-|self-|justify-self-|order-|flex-(?:1|auto|none|initial)$|grow|shrink|basis-|w-full$|max-w-|m[trblxyse]?-)/
const MARGIN = /^(?:[\w-]+:)*-?m[trblxyse]?-/
const FIXED_WIDTH = /(?:^|\s)(?:[\w-]+:)*w-(?!full(?:\s|$))/

export function padLayout(base, { className, style }, bare) {
  if (bare) return { wrapper: `${base} tp-numpad-bare`, input: className }
  const classes = String(className || '').split(/\s+/).filter(Boolean)
  const fixed = style?.width != null || FIXED_WIDTH.test(className || '')
  return {
    wrapper: [base, ...classes.filter((c) => PLACE.test(c))].join(' '),
    input: [...classes.filter((c) => !MARGIN.test(c)), fixed && 'tp-numpad-fixed'].filter(Boolean).join(' ') || undefined,
  }
}
