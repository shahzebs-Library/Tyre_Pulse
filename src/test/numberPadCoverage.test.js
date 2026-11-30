import { describe, it, expect } from 'vitest'

// A screen that offers the number pad offers it on every number field it has:
// one pad field beside a plain number input is a half-converted screen.
const sources = import.meta.glob(['../components/**/*.jsx', '../pages/**/*.jsx'], { query: '?raw', import: 'default', eager: true })
const padScreens = Object.entries(sources).filter(([file, code]) =>
  !file.endsWith('/NumberInput.jsx') && /ui\/NumberInput'|from '\.\/NumberInput'/.test(code))

describe('screens with the number pad', () => {
  it('are found', () => {
    expect(padScreens.length).toBeGreaterThan(50)
  })

  it('keep no plain number input', () => {
    const left = padScreens.flatMap(([file, code]) =>
      [...code.matchAll(/<input\b[\s\S]*?\/>/g)]
        .filter(([tag]) => /type="number"|inputMode="(numeric|decimal)"/.test(tag))
        .map((m) => `${file}:${code.slice(0, m.index).split('\n').length}`))
    expect(left).toEqual([])
  })
})
