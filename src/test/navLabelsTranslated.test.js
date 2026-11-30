import { describe, it, expect } from 'vitest'
import { NAV_CATALOG } from '../components/Layout'
import en from '../locales/en/nav.json'
import ar from '../locales/ar/nav.json'
import ur from '../locales/ur/nav.json'

// Every sidebar page and section must have its own label in every language;
// an untranslated item silently falls back to English in an Arabic sidebar.
const LOCALES = { en, ar, ur }
const items = NAV_CATALOG.flatMap((g) => g.items)
const parents = [...new Set(items.map((i) => i.parent).filter(Boolean))]

describe('sidebar labels are translated', () => {
  it.each(Object.keys(LOCALES))('every nav item resolves in %s', (lang) => {
    const missing = items.filter((i) => !String(LOCALES[lang].items?.[i.key] || '').trim()).map((i) => i.key)
    expect([...new Set(missing)]).toEqual([])
  })

  it.each(Object.keys(LOCALES))('every nav group and sub-heading resolves in %s', (lang) => {
    const g = NAV_CATALOG.map((x) => x.key).filter((k) => !String(LOCALES[lang].groups?.[k] || '').trim())
    const p = parents.filter((k) => !String(LOCALES[lang].parents?.[k] || '').trim())
    expect({ groups: g, parents: p }).toEqual({ groups: [], parents: [] })
  })

  it('Arabic and Urdu labels are not left in English', () => {
    for (const lang of ['ar', 'ur']) {
      const same = items.filter((i) => LOCALES[lang].items[i.key] === en.items[i.key] && /^[A-Za-z &/()-]+$/.test(en.items[i.key]) && !/^[A-Z0-9 ]+$/.test(en.items[i.key]))
      expect([lang, same.map((i) => i.key)]).toEqual([lang, []])
    }
  })
})
