/**
 * Which way a number field is typed on a touch device: the in-app number pad
 * (default) or the device keyboard. One choice for all number fields and a
 * separate one for code searches, remembered in localStorage. Storage can be missing or refuse writes (private mode, blocked
 * site data); the choice then lasts for this page only.
 */

export const NUMBER_MODE_KEY = 'tp_number_input_mode'
export const SEARCH_MODE_KEY = 'tp_search_input_mode'

const isMode = (v) => v === 'pad' || v === 'keyboard'

function preference(key) {
  const listeners = new Set()
  let memory = 'pad'
  let storageRefused = false
  return {
    get() {
      if (!storageRefused) {
        try {
          const saved = localStorage.getItem(key)
          return isMode(saved) ? saved : 'pad'
        } catch { /* storage unavailable: use the in-memory choice */ }
      }
      return memory
    },
    set(mode) {
      if (!isMode(mode)) return
      memory = mode
      try {
        localStorage.setItem(key, mode)
        storageRefused = false
      } catch { storageRefused = true }
      listeners.forEach((fn) => fn())
    },
    subscribe(listener) {
      listeners.add(listener)
      window.addEventListener('storage', listener)
      return () => {
        listeners.delete(listener)
        window.removeEventListener('storage', listener)
      }
    },
  }
}

const numbers = preference(NUMBER_MODE_KEY)
export const getNumberInputMode = numbers.get
export const setNumberInputMode = numbers.set
export const subscribeNumberInputMode = numbers.subscribe

// Code searches keep their own choice: switching to the keyboard to type a name
// must not turn the pad off on quantity fields, and the reverse.
const searches = preference(SEARCH_MODE_KEY)
export const getSearchInputMode = searches.get
export const setSearchInputMode = searches.set
export const subscribeSearchInputMode = searches.subscribe

/* ── Touch detection ─────────────────────────────────────────────────────── */

const QUERY = '(pointer: coarse)'
const media = () => (typeof window !== 'undefined' && typeof window.matchMedia === 'function'
  ? window.matchMedia(QUERY) : null)

/** True only when the PRIMARY pointer is a finger, so a mouse desktop is untouched. */
export function isCoarsePointer() {
  return media()?.matches === true
}

export function subscribeCoarsePointer(listener) {
  const mq = media()
  if (!mq?.addEventListener) return () => {}
  mq.addEventListener('change', listener)
  return () => mq.removeEventListener('change', listener)
}
