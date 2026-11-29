/**
 * Compatibility localiser for legacy UI that still renders an English locale
 * value directly instead of calling t().  The paired locale catalog remains
 * the only source of translations; this module never sends page content to a
 * translation service and only changes text/accessible labels in the DOM.
 *
 * New code should continue to use t().  This bridge makes older and
 * role-specific screens switch atomically while they are migrated.
 */

import GENERATED_MEMORY from '../locales/legacy-ar-memory.json'

const ATTRS = ['placeholder', 'title', 'aria-label']
const originals = new WeakMap()

// Placeholders that only ever hold a number match digits only, so "{n} days"
// cannot swallow "Overdue days".
const NUMERIC_SLOTS = new Set(['n', 'count', 'pct', 'days', 'months', 'km', 'qty', 'page', 'pages', 'total', 'shown', 'linked', 'year', 'hours', 'minutes', 'percent', 'num', 'number'])

// A template whose fixed words are too few ("{currency} {value}", "{from} to
// {to}", "({serial})") would match unrelated screen text and reorder it, so it
// is used only when every free placeholder is numeric or it has real words.
function safeTemplate(source) {
  const letters = source.replace(/\{\w+\}/g, '').replace(/[^A-Za-z]/g, '').length
  const free = [...source.matchAll(/\{(\w+)\}/g)].some((m) => !NUMERIC_SLOTS.has(m[1]))
  if (!free) return letters >= 1
  return letters >= 8
}

function buildMemory() {
  const exact = new Map()
  const templates = []
  for (const [source, target] of Object.entries(GENERATED_MEMORY)) {
    exact.set(source, target)
    exact.set(source.toLowerCase(), target)
    if (!source.includes('{')) continue
    if (!safeTemplate(source)) continue
    const names = []
    const escaped = source.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
      .replace(/\\\{(\w+)\\\}/g, (_, name) => {
        names.push(name)
        return NUMERIC_SLOTS.has(name) ? '([\\d.,%+\\-]+)' : '(.+?)'
      })
    templates.push({ regex: new RegExp(`^${escaped}$`, 'i'), names, target })
  }
  return { exact, templates }
}

const memory = buildMemory()

export function translateLegacyText(value) {
  if (typeof value !== 'string') return value
  const trimmed = value.trim()
  if (!trimmed || !/[A-Za-z]/.test(trimmed)) return value
  let translated = memory.exact.get(trimmed) || memory.exact.get(trimmed.toLowerCase())
  if (!translated) {
    for (const item of memory.templates) {
      const match = trimmed.match(item.regex)
      if (!match) continue
      const vars = Object.fromEntries(item.names.map((name, i) => [name, match[i + 1]]))
      translated = item.target.replace(/\{(\w+)\}/g, (token, name) => vars[name] ?? token)
      break
    }
  }
  if (!translated) return value
  const leading = value.match(/^\s*/)?.[0] || ''
  const trailing = value.match(/\s*$/)?.[0] || ''
  return `${leading}${translated}${trailing}`
}

/**
 * Exact phrase lookup only (no {placeholder} templates). Used for data cells in
 * exports, where a template such as "{n} records" must never rewrite a value.
 */
export function translateLegacyExact(value) {
  if (typeof value !== 'string') return value
  const trimmed = value.trim()
  if (!trimmed || !/[A-Za-z]/.test(trimmed)) return value
  const translated = memory.exact.get(trimmed) || memory.exact.get(trimmed.toLowerCase())
  return translated || value
}

function localiseTextNode(node, enabled) {
  let saved = originals.get(node)
  if (!enabled) {
    // React may already have committed a new value. Only undo a value this
    // bridge still owns; restoring an older render would clobber t().
    if (saved && node.nodeValue === saved.last) node.nodeValue = saved.original
    originals.delete(node)
    return
  }
  if (!saved || node.nodeValue !== saved.last) {
    saved = { original: node.nodeValue, last: node.nodeValue }
  }
  const next = translateLegacyText(saved.original)
  if (next === saved.original) {
    originals.delete(node)
    return
  }
  saved.last = next
  originals.set(node, saved)
  if (node.nodeValue !== next) node.nodeValue = next
}

function localiseElement(element, enabled) {
  for (const attr of ATTRS) {
    if (!element.hasAttribute?.(attr)) continue
    let records = originals.get(element)
    if (!records) {
      records = {}
      originals.set(element, records)
    }
    const current = element.getAttribute(attr)
    let saved = records[attr]
    if (!enabled) {
      if (saved && current === saved.last) element.setAttribute(attr, saved.original)
      delete records[attr]
      continue
    }
    if (!saved || current !== saved.last) {
      saved = { original: current, last: current }
    }
    const next = translateLegacyText(saved.original)
    if (next === saved.original) {
      delete records[attr]
      continue
    }
    saved.last = next
    records[attr] = saved
    if (element.getAttribute(attr) !== next) element.setAttribute(attr, next)
  }
}

// The standard HTML translate="no" opts a subtree out (brand wordmarks such as
// TYRE PULSE must stay Latin in every language).
const NO_TRANSLATE = '[translate="no"]'
function optedOut(node) {
  const el = node.nodeType === Node.ELEMENT_NODE ? node : node.parentElement
  return !!el?.closest?.(NO_TRANSLATE)
}

export function localiseLegacyDom(root, enabled) {
  if (!root) return
  if (enabled && optedOut(root)) return
  if (root.nodeType === Node.TEXT_NODE) localiseTextNode(root, enabled)
  if (root.nodeType === Node.ELEMENT_NODE) localiseElement(root, enabled)
  const walker = document.createTreeWalker(root, NodeFilter.SHOW_ELEMENT | NodeFilter.SHOW_TEXT, {
    acceptNode: (n) => (enabled && n.nodeType === Node.ELEMENT_NODE && n.matches?.(NO_TRANSLATE)
      ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT),
  })
  let node = walker.nextNode()
  while (node) {
    if (node.nodeType === Node.TEXT_NODE) localiseTextNode(node, enabled)
    else localiseElement(node, enabled)
    node = walker.nextNode()
  }
}

export function observeLegacyDom(root, enabled) {
  localiseLegacyDom(root, enabled)
  const observer = new MutationObserver((records) => {
    for (const record of records) {
      if (record.type === 'characterData') localiseLegacyDom(record.target, enabled)
      for (const node of record.addedNodes) localiseLegacyDom(node, enabled)
      if (record.type === 'attributes') {
        localiseElement(record.target, enabled)
      }
    }
  })
  observer.observe(root, { subtree: true, childList: true, characterData: true, attributes: true, attributeFilter: ATTRS })
  return () => observer.disconnect()
}

export const legacyTranslationCount = memory.exact.size
