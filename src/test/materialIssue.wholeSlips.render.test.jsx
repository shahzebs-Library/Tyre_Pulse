import { beforeAll, beforeEach, afterEach, it, expect, vi } from 'vitest'
import { render, screen, fireEvent, cleanup, waitFor, within } from '@testing-library/react'
import { MemoryRouter } from 'react-router-dom'
import { createFakeDb, line } from './materialIssueFakeDb'

const h = vi.hoisted(() => ({ db: null }))
// The REAL page, loader and engine run; only the database is stood in for.
vi.mock('../lib/supabase', () => ({
  supabase: {
    from: (t) => h.db.from(t),
    rpc: async () => ({ data: null, error: { code: 'PGRST202', message: 'not found' } }),
  },
}))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCountry: 'KSA' }) }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { role: 'Manager' } }) }))
vi.mock('../components/charts/EChart', () => ({ default: () => null }))
vi.mock('../components/ui/EnterpriseTable', () => ({
  default: ({ data }) => <ul>{data.map((s) => <li key={s.key}>{`${s.issueNumber} lines ${s.lineCount}`}</li>)}</ul>,
}))

import StoreMaterialIssue from '../pages/StoreMaterialIssue'
import { LanguageProvider, useLanguage } from '../contexts/LanguageContext'

const NOTE = 'Each slip shows the lines your site access allows; lines for other sites may be missing and totals cover the shown lines only.'
const pad = (n) => String(n).padStart(2, '0')
const now = new Date()
const today = `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`

function WarmLocale() { const { t } = useLanguage(); return <span>{t('wmsissue.common.na')}</span> }
beforeAll(async () => { render(<LanguageProvider><WarmLocale /></LanguageProvider>); await screen.findByText('N/A'); cleanup() })
beforeEach(() => {
  h.db = createFakeDb()
  // The later line has the OLDER id, so the first line read carries the other
  // site, store and item: exactly what the slip header holds.
  h.db.reset([
    line({ id: '1', event_date: today, site: 'LATER-SITE', store_code: 'LATER-STORE', item_description: 'Brake pad' }),
    line({ id: '2', event_date: today, site: 'FIRST-SITE', store_code: 'FIRST-STORE', item_description: 'Oil filter' }),
  ])
})
afterEach(cleanup)

const open = () => render(<MemoryRouter><StoreMaterialIssue /></MemoryRouter>)
const slipRow = () => screen.findByText('GC/MIS/0001/0326 lines 2')
const asked = (text) => h.db.queries.some((q) => JSON.stringify(q.steps).includes(text))

it('keeps a slip on screen when a search matches only a later line', async () => {
  open(); await slipRow()
  fireEvent.change(screen.getByPlaceholderText('Slip, job card, asset...'), { target: { value: 'brake' } })
  await waitFor(() => expect(asked('ilike.%brake%')).toBe(true))
  expect(await slipRow()).toBeTruthy()
})

it('offers a site and store found only on a later line and keeps the slip when selected', async () => {
  open(); await slipRow()
  const site = screen.getByRole('option', { name: 'LATER-SITE' }).closest('select')
  fireEvent.change(site, { target: { value: 'LATER-SITE' } })
  await waitFor(() => expect(asked('["eq","site","LATER-SITE"]')).toBe(true))
  await slipRow()
  const store = screen.getByRole('option', { name: 'LATER-STORE' }).closest('select')
  fireEvent.change(store, { target: { value: 'LATER-STORE' } })
  await waitFor(() => expect(asked('["eq","store_code","LATER-STORE"]')).toBe(true))
  await slipRow()
  expect(site.value).toBe('LATER-SITE')
  expect(store.value).toBe('LATER-STORE')
  expect(within(site).getByRole('option', { name: 'FIRST-SITE' })).toBeTruthy()
})

it('filters by a site and a store literally named All, and by none when cleared', async () => {
  h.db.reset([
    line({ id: '1', event_date: today, site: 'All', store_code: 'All' }),
    line({ id: '2', event_date: today, issue_number: 'GC/MIS/0002/0326', site: 'OTHER', store_code: 'OTHER' }),
  ])
  open()
  const other = 'GC/MIS/0002/0326 lines 1'
  await screen.findByText(other)
  for (const [name, column] of [['All sites', 'site'], ['All stores', 'store_code']]) {
    const select = screen.getByRole('option', { name }).closest('select')
    fireEvent.change(select, { target: { value: within(select).getByRole('option', { name: 'All' }).value } })
    await waitFor(() => expect(asked(`["eq","${column}","All"]`)).toBe(true))
    await screen.findByText('GC/MIS/0001/0326 lines 1')
    expect(screen.queryByText(other)).toBeNull()
    fireEvent.change(select, { target: { value: '' } })
    await screen.findByText(other)
  }
})

it('states the site access limit on the register and on returns', async () => {
  open(); await slipRow()
  expect(screen.getByText(NOTE)).toBeTruthy()
  fireEvent.click(screen.getByRole('button', { name: 'Returns (MRT)' }))
  await screen.findByText('Return register')
  expect(screen.getByText(NOTE)).toBeTruthy()
})

it('says some slips may be left out when the register is capped', async () => {
  const rows = Array.from({ length: 60001 }, (_, i) => line({ id: `c${i}`, event_date: today, qty: 0 }))
  h.db.reset(rows)
  open()
  expect(await screen.findByText(/Some slips may be left out; each shown slip includes all lines your access allows\./, {}, { timeout: 15000 })).toBeTruthy()
  expect(screen.getByText('GC/MIS/0001/0326 lines 60001')).toBeTruthy()
}, 30000)
