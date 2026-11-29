import { describe, it, expect, vi, beforeEach, beforeAll } from 'vitest'
import { render, screen, fireEvent, cleanup } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { LanguageProvider, useLanguage } from '../contexts/LanguageContext'

// RFID scanner: look the tag up by the LIVE column rfid_tags.tag_id, then the
// tyre by the tag's tyre_serial (no foreign key, so no embedded join).

const log = vi.hoisted(() => [])
const data = vi.hoisted(() => ({
  rfid_tags: { id: 't1', tag_id: 'RFID-ABC1', tyre_serial: 'YLY59042', asset_no: 'TM514', site: 'NHC', status: 'active' },
  tyre_records: { id: 'r1', serial_no: 'YLY59042', asset_no: 'TM514', brand: 'TRIANGLE', site: 'NHC', status: 'Active' },
  rfid_read_events: [],
}))
vi.mock('../lib/supabase', () => {
  const from = (table) => {
    const rec = { table, ops: [] }
    log.push(rec)
    const b = {}
    for (const op of ['select', 'ilike', 'eq', 'or', 'order', 'limit']) {
      b[op] = (...a) => { rec.ops.push([op, ...a]); return b }
    }
    b.maybeSingle = () => Promise.resolve({ data: data[table] ?? null, error: null })
    b.then = (res) => res({ data: data[table] ?? [], error: null })
    return b
  }
  return { supabase: { from } }
})
vi.mock('framer-motion', () => {
  const pass = ({ children, initial, animate, exit, transition, whileTap, whileHover, layout, ...rest }) => <div {...rest}>{children}</div>
  return { motion: new Proxy({}, { get: () => pass }), AnimatePresence: ({ children }) => <>{children}</> }
})

const { default: RfidScanner } = await import('../components/RfidScanner')

beforeEach(() => { cleanup(); log.length = 0 })

// The rfidScanner namespace loads lazily; warm it once so synchronous queries
// see the real English strings.
function WarmLocale() { const { t } = useLanguage(); return <span>{t('rfidScanner.title')}</span> }
beforeAll(async () => { render(<LanguageProvider><WarmLocale /></LanguageProvider>); await screen.findByText('RFID Scanner'); cleanup() })

describe('RfidScanner lookup', () => {
  it('queries rfid_tags by tag_id with no tyre_records embed, then the tyre by serial', async () => {
    render(<MemoryRouter><RfidScanner onClose={() => {}} /></MemoryRouter>)
    fireEvent.click(screen.getByRole('button', { name: /Manual/ }))
    fireEvent.change(screen.getByPlaceholderText(/RFID-ABC123/), { target: { value: 'rfid-abc1' } })
    fireEvent.click(screen.getByRole('button', { name: /Lookup RFID/ }))
    expect((await screen.findAllByText('YLY59042')).length).toBeGreaterThan(0)

    const tag = log.find((r) => r.table === 'rfid_tags')
    expect(tag.ops).toContainEqual(['ilike', 'tag_id', 'RFID-ABC1'])
    expect(tag.ops.find((o) => o[0] === 'select')[1]).not.toMatch(/tyre_records|tag_uid/)
    const tyre = log.find((r) => r.table === 'tyre_records')
    expect(tyre.ops).toContainEqual(['ilike', 'serial_no', 'YLY59042'])
    const ev = log.find((r) => r.table === 'rfid_read_events')
    expect(ev.ops).toContainEqual(['eq', 'tag_id', 'RFID-ABC1'])
    expect(screen.getByText(/RFID Tag · Active/)).toBeTruthy()
  })
})
