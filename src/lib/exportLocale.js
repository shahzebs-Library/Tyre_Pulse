/**
 * Language of a downloaded file (PDF / Excel).
 *
 * Exports are built outside React, so they cannot call t(). This module reads
 * the language the user picked in the app (the same `tp_language` choice the
 * LanguageProvider stores and the `lang` it sets on <html>) and offers three
 * translators, all of which return the English text unchanged in English:
 *
 *   xt(key, vars)  a fixed report string from the `reportExports` namespace
 *                  (src/locales/<lang>/reportExports.json).
 *   xp(text)       a label built by a page (column header, title, card label),
 *                  looked up in the app's English->Arabic phrase memory, which
 *                  is generated from every locale namespace
 *                  (scripts/build-ui-translation-memory.mjs).
 *   xc(value)      a data cell: exact phrase match only, so a status word such
 *                  as "Open" becomes Arabic but an asset code, a name or a
 *                  free-text note is never rewritten by a template.
 *
 * Stored database values stay English; only what is printed changes.
 * Call `await prepareExportLocale()` once at the start of an export.
 */

const NS = import.meta.glob('../locales/*/reportExports.json', { import: 'default' })
const STORAGE_KEY = 'tp_language'
const KNOWN = new Set(['en', 'ar', 'ur'])

let state = { lang: 'en', rtl: false, dict: null, en: null, phrase: null, exact: null }

/** The language the user chose in the app ('en' | 'ar' | 'ur'). */
export function exportLanguage() {
  try {
    const saved = typeof localStorage !== 'undefined' ? localStorage.getItem(STORAGE_KEY) : null
    if (saved && KNOWN.has(saved)) return saved
  } catch { /* storage unavailable */ }
  try {
    const lang = typeof document !== 'undefined' ? String(document.documentElement?.lang || '').slice(0, 2) : ''
    if (KNOWN.has(lang)) return lang
  } catch { /* no document */ }
  return 'en'
}

async function loadNs(lang) {
  const load = NS[`../locales/${lang}/reportExports.json`]
  if (!load) return null
  try { return await load() } catch { return null }
}

/**
 * Load the strings for `lang` (default: the app language). Never rejects; a
 * failed load leaves the export in English rather than blocking the download.
 */
export async function prepareExportLocale(lang = exportLanguage()) {
  const code = KNOWN.has(lang) ? lang : 'en'
  const en = (await loadNs('en')) || {}
  const dict = code === 'en' ? en : ((await loadNs(code)) || {})
  let phrase = null
  let exact = null
  if (code === 'ar') {
    try {
      const mem = await import('./uiTranslationMemory')
      phrase = mem.translateLegacyText
      exact = mem.translateLegacyExact
    } catch { /* phrase memory unavailable: labels stay English */ }
  }
  state = { lang: code, rtl: code === 'ar' || code === 'ur', dict, en, phrase, exact }
  return state
}

/** Back to English (tests, or a caller that wants an English-only file). */
export function resetExportLocale() {
  state = { lang: 'en', rtl: false, dict: null, en: null, phrase: null, exact: null }
}

export const exportIsRtl = () => state.rtl
export const exportLang = () => state.lang

function resolve(obj, path) {
  return path.split('.').reduce((o, k) => (o == null ? undefined : o[k]), obj)
}

function fill(str, vars) {
  if (!vars) return str
  return str.replace(/\{(\w+)\}/g, (m, k) => (vars[k] != null ? String(vars[k]) : m))
}

/** A fixed report string, `reportExports.<path>`; English fallback, then the key. */
export function xt(key, vars) {
  const path = key.startsWith('reportExports.') ? key.slice('reportExports.'.length) : key
  const v = resolve(state.dict, path)
  if (typeof v === 'string') return fill(v, vars)
  const e = resolve(state.en, path)
  if (typeof e === 'string') return fill(e, vars)
  return key
}

/** A page-built label (header, title). Arabic via the phrase memory. */
export function xp(text) {
  if (state.lang === 'en' || typeof text !== 'string' || !state.phrase) return text
  return state.phrase(text)
}

/** A data cell: exact phrase match only. */
export function xc(value) {
  if (state.lang === 'en' || typeof value !== 'string' || !state.exact) return value
  if (value.length > 60) return value
  return state.exact(value)
}

/** Today's date for a printed header in the export language (Latin digits). */
export function exportToday(fallback) {
  if (state.lang === 'en') return fallback
  try {
    return new Date().toLocaleDateString(`${state.lang}-u-nu-latn`, { day: 'numeric', month: 'long', year: 'numeric' })
  } catch { return fallback }
}
