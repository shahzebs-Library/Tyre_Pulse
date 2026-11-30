/**
 * Pure editing rules for the in-app number pad (components/ui/NumberPad.jsx).
 *
 * The pad edits a DRAFT string ('', '-', '12.', '12.5') and hands the field
 * only what a native number input would report: '' while the entry is
 * incomplete, otherwise a plain number string. A blank stays blank here; it is
 * never turned into 0.
 */

export const MAX_DIGITS = 15

const DRAFT = /^-?\d*\.?\d*$/

/**
 * The field's current value as a pad draft. A value the keys cannot edit (an
 * exponent such as 1e+21, or text typed on the keyboard) is kept exactly as it
 * is: it is never shown as blank.
 */
export function toDraft(value) {
  const s = String(value ?? '').trim()
  const plain = s.replace(',', '.')
  return DRAFT.test(plain) ? plain : s
}

/** One key press: a digit, '.', 'sign', 'back' or 'clear'. */
export function pressKey(draft, key, { decimal = false, negative = false } = {}) {
  if (key === 'clear') return ''
  if (!DRAFT.test(draft)) {
    // Appending to, or trimming one character off, such a value would silently
    // change it (1e+21 would become 100). Only an explicit delete removes it,
    // whole; a signed field may still flip its sign.
    if (key === 'back') return ''
    if (key !== 'sign' || !negative || !Number.isFinite(Number(draft))) return draft
  }
  if (key === 'back') return draft.slice(0, -1)
  if (key === 'sign') {
    if (!negative) return draft
    return draft.startsWith('-') ? draft.slice(1) : `-${draft}`
  }
  if (key === '.') {
    if (!decimal || draft.includes('.')) return draft
    return draft === '' || draft === '-' ? `${draft}0.` : `${draft}.`
  }
  if (!/^\d$/.test(key)) return draft
  // A lone zero is replaced, so a field showing 0 does not become "05".
  if (draft === '0' || draft === '-0') return `${draft.slice(0, -1)}${key}`
  if (draft.replace(/\D/g, '').length >= MAX_DIGITS) return draft
  return `${draft}${key}`
}

/**
 * One key press in a search box. A search value is text: it is only added to or
 * trimmed, so leading zeros, hyphens and letters stay exactly as entered.
 */
export function pressText(draft, key, { maxLength } = {}) {
  if (key === 'clear') return ''
  if (key === 'back') return Array.from(draft).slice(0, -1).join('')
  if (maxLength != null && draft.length >= Number(maxLength)) return draft
  return `${draft}${key}`
}

/** What the field receives for a draft. */
export function commitValue(draft) {
  const s = draft.endsWith('.') ? draft.slice(0, -1) : draft
  return s === '-' ? '' : s
}

/** A physical keyboard key (including Arabic digits) as a pad key, or null. */
export function keyFromKeyboard(key) {
  if (/^\d$/.test(key)) return key
  const code = key.length === 1 ? key.charCodeAt(0) : 0
  if (code >= 0x0660 && code <= 0x0669) return String(code - 0x0660)
  if (code >= 0x06f0 && code <= 0x06f9) return String(code - 0x06f0)
  if (key === '.' || key === ',' || key === '٫') return '.'
  if (key === '-') return 'sign'
  if (key === 'Backspace' || key === 'Delete') return 'back'
  return null
}
