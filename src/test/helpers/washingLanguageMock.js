// Test stand-in for LanguageContext on the washing screens. The washing
// namespace is lazy-loaded in the app, so a render outside the provider would
// show placeholders; here its keys resolve synchronously from the real English
// file (with {var} interpolation) and every other key falls through to the
// real translator.
import en from '../../locales/en/washing.json'

function lookup(key, vars) {
  const parts = key.split('.')
  if (parts[0] !== 'washing') return undefined
  let cur = en
  for (const part of parts.slice(1)) cur = cur?.[part]
  if (typeof cur !== 'string') return undefined
  return vars ? cur.replace(/\{(\w+)\}/g, (m, k) => (vars[k] != null ? String(vars[k]) : m)) : cur
}

export async function washingLanguage(importOriginal) {
  const actual = await importOriginal()
  // One stable t, as the real provider gives: the page lists `t` in effect
  // dependencies, so a fresh function per render would reload forever.
  let fallback = null
  const t = (key, vars) => lookup(key, vars) ?? fallback(key, vars)
  return {
    ...actual,
    useLanguage: () => {
      const base = actual.useLanguage()
      fallback = base.t
      return { ...base, t }
    },
  }
}
