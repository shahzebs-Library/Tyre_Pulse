import { describe, it, expect, vi } from 'vitest'
import { render, screen } from '@testing-library/react'
import fs from 'node:fs'
import path from 'node:path'

vi.mock('../lib/monitoring', () => ({ captureError: vi.fn() }))

const { default: AppErrorBoundary } = await import('../components/AppErrorBoundary')

function Boom() { throw new Error('boom') }

describe('AppErrorBoundary', () => {
  it('still shows the recovery screen with the artwork loaded lazily', async () => {
    const spy = vi.spyOn(console, 'error').mockImplementation(() => {})
    render(<AppErrorBoundary><Boom /></AppErrorBoundary>)
    expect(screen.getByRole('heading', { name: /something went wrong/i })).toBeTruthy()
    expect(screen.getByRole('button', { name: /reload/i })).toBeTruthy()
    spy.mockRestore()
  })

  it('does not statically import the illustrations barrel (keeps it out of first paint)', () => {
    const src = fs.readFileSync(path.resolve(__dirname, '../components/AppErrorBoundary.jsx'), 'utf8')
    expect(src).not.toMatch(/^import[^\n]*from ['"]\.\/illustrations['"]/m)
    expect(src).toMatch(/import\(['"]\.\/illustrations['"]\)/)
  })
})
