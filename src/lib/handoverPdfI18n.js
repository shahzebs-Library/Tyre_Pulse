/**
 * Arabic and Urdu wording for the Vehicle Handover Authorization paper.
 *
 * The words live in the spec (docs/document-specs/handover-authorization.json,
 * `i18n`), keyed by the English text the renderer prints, so the web and the
 * Flutter app translate the same paper from the same file. English never reads
 * the block: `handoverTranslator(spec, 'en')` returns every string unchanged.
 *
 * Pure: no DOM, no jsPDF, so it is tested directly.
 */

const PLACEHOLDER = /\{(\w+)\}/g

function fill(template, vars = {}) {
  return String(template).replace(PLACEHOLDER, (m, k) => (vars[k] == null ? m : String(vars[k])))
}

/** True when the paper for `lang` is laid out right to left. */
export function handoverPaperIsRtl(spec, lang) {
  const rtl = spec?.i18n?.rtl
  return Array.isArray(rtl) && rtl.includes(String(lang || '').slice(0, 2))
}

/**
 * Translator for one language.
 *   s(text)            one label or value; unknown text prints as given.
 *   column(text)       a table column heading ("No" is the number column).
 *   t(key, vars)       a sentence template (falls back to the English one).
 *   cell(text)         a printed value: label, km / hours, "(position not
 *                      recorded)" and "(expired)" suffixes; codes, numbers,
 *                      dates and user text pass through untouched.
 */
export function handoverTranslator(spec, lang = 'en') {
  const code = String(lang || 'en').slice(0, 2)
  const i18n = spec?.i18n || {}
  const en = i18n.templates?.en || {}
  const strings = code === 'en' ? {} : (i18n.strings?.[code] || {})
  const templates = code === 'en' ? en : { ...en, ...(i18n.templates?.[code] || {}) }
  const rtl = handoverPaperIsRtl(spec, code)

  const s = (text) => {
    if (text == null) return text
    const key = String(text)
    return Object.prototype.hasOwnProperty.call(strings, key) ? strings[key] : key
  }
  const column = (text) => (String(text) === 'No' && strings['#No'] ? strings['#No'] : s(text))
  const t = (key, vars) => fill(templates[key] ?? en[key] ?? key, vars)

  const cell = (text) => {
    if (code === 'en' || text == null) return text
    const v = String(text)
    if (Object.prototype.hasOwnProperty.call(strings, v)) return strings[v]
    let m = /^(.*) \(position not recorded\)$/.exec(v)
    if (m) return t('position_missing', { view: s(m[1]) })
    m = /^(.*) \(expired\)$/.exec(v)
    if (m) return t('expired', { date: m[1] })
    m = /^(-?[\d,.]+) km$/.exec(v)
    if (m) return t('km', { n: m[1] })
    m = /^(-?[\d,.]+) h$/.exec(v)
    if (m) return t('hours', { n: m[1] })
    return v
  }

  return { lang: code, rtl, s, column, t, cell }
}
