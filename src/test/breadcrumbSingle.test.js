import { describe, it, expect } from 'vitest'
import fs from 'node:fs'
import path from 'node:path'

// The shell hides its own breadcrumb when a page draws one. That rule keys on
// the page trail's `-crumb` class (or data-page-crumb), because the Arabic and
// Urdu DOM translator rewrites aria-label="Breadcrumb"; a page trail without
// either marker would show a second trail in every non-English language.
const ROOT = path.join(__dirname, '..')
function walk(dir, out = []) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = path.join(dir, e.name)
    if (e.isDirectory()) { if (e.name !== 'test') walk(p, out) } else if (/\.jsx$/.test(e.name)) out.push(p)
  }
  return out
}

describe('one breadcrumb per page', () => {
  it('the hide rule does not depend on the aria-label alone', () => {
    const css = fs.readFileSync(path.join(ROOT, 'index.css'), 'utf8')
    const rule = css.split('\n').find((l) => l.includes('.tp-shell-crumb { display: none; }'))
    expect(rule).toMatch(/\[class\*="-crumb"\]/)
    expect(rule).toMatch(/\[data-page-crumb\]/)
  })

  it('every page trail labelled Breadcrumb carries a -crumb class or data-page-crumb', () => {
    const bad = []
    for (const f of walk(ROOT)) {
      const src = fs.readFileSync(f, 'utf8')
      for (const m of src.matchAll(/<(nav|span|div|p)\b[^>]*aria-label=(?:"Breadcrumb"|\{[^}]*breadcrumb[^}]*\})[^>]*>/gi)) {
        const tag = m[0]
        if (f.endsWith(path.join('ui', 'Breadcrumbs.jsx'))) continue
        if (!/className="[^"]*-crumbs?\b|data-page-crumb/.test(tag)) bad.push(`${path.relative(ROOT, f)}: ${tag.slice(0, 80)}`)
      }
    }
    expect(bad).toEqual([])
  })
})
