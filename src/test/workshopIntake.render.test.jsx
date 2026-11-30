import { describe, it, expect, vi, beforeEach } from 'vitest'
import { render, screen, cleanup, fireEvent, waitFor } from '@testing-library/react'
import intakeEn from '../locales/en/workshopStatusIntake.json'

// Workshop Status -> Vehicle intake panel. Real pure logic and kit; the
// intake API, settings and the current user are mocked.
const DICT = { workshopStatusIntake: intakeEn }
function tr(key, vars) {
  let cur = DICT
  for (const part of key.split('.')) cur = cur && typeof cur === 'object' ? cur[part] : undefined
  if (typeof cur !== 'string') return key
  return vars ? cur.replace(/\{(\w+)\}/g, (m, k) => (vars[k] != null ? String(vars[k]) : m)) : cur
}
vi.mock('../contexts/LanguageContext', () => ({ useLanguage: () => ({ t: tr, language: 'en', dir: 'ltr' }) }))
vi.mock('../contexts/SettingsContext', () => ({ useSettings: () => ({ activeCountry: 'KSA' }) }))
vi.mock('../lib/api/workshopStatusNotifications', () => ({ getCurrentUserId: vi.fn(async () => 'me') }))
const api = vi.hoisted(() => ({
  listIntake: vi.fn(), confirmIntake: vi.fn(), returnIntake: vi.fn(), setIntakeOutcome: vi.fn(), releaseIntake: vi.fn(),
  setIntakeJobCard: vi.fn(), listRoster: vi.fn(async () => []), listRosterCandidates: vi.fn(async () => []),
  saveRosterEntry: vi.fn(), listAnomalies: vi.fn(async () => []), listIntakeSheets: vi.fn(async () => []),
  registerIntakeSheet: vi.fn(), lookupFleet: vi.fn(async () => new Map()), upsertIntakeRows: vi.fn(),
  listRegisterSites: vi.fn(async () => []), lookupOpenItems: vi.fn(async () => ({ items: new Map(), unavailable: [] })),
  listFleetGaps: vi.fn(async () => ({ rows: [], truncated: false })),
}))
vi.mock('../lib/api/workshopIntake', () => api)

import IntakePanel, { intakeViews } from '../components/workshopStatus/IntakePanel'

const base = { current_active: true, country: 'KSA', site: 'NHC', updated_at: '2026-11-28T08:00:00Z', intake_source: 'sheet' }
const ROWS = [
  { ...base, id: 'r1', asset_no: 'TM701', confirm_status: 'pending_confirm', routed_to: ['me'], submitted_by: 'other', submitted_by_name: 'Ali' },
  { ...base, id: 'r2', asset_no: 'TM628', confirm_status: 'pending_confirm', routed_to: ['me'], submitted_by: 'me', submitted_by_name: 'Me' },
]

beforeEach(() => {
  cleanup(); vi.clearAllMocks()
  api.listIntake.mockResolvedValue({ rows: ROWS, truncated: false })
})

describe('intakeViews', () => {
  it('shows only what the server allows', () => {
    expect(intakeViews({ view: true, intake: true })).toEqual(['sheet', 'list'])
    expect(intakeViews({ view: true, intake_confirm: true, roster: true })).toEqual(['waiting', 'list', 'roster'])
    expect(intakeViews({})).toEqual([])
  })
})

describe('IntakePanel waiting view', () => {
  it('lists vehicles routed to me and refuses my own entry', async () => {
    render(<IntakePanel permissions={{ view: true, intake_confirm: true }} permState="ready" initialView="waiting" />)
    await screen.findByText('TM701')
    const buttons = screen.getAllByRole('button', { name: 'Confirm' })
    expect(buttons).toHaveLength(1)
    expect(buttons[0]).not.toBeDisabled()
    expect(screen.getByText(intakeEn.waiting.ownEntry)).toBeTruthy()
  })

  it('confirms through the RPC and reloads', async () => {
    api.confirmIntake.mockResolvedValue({ results: [{ id: 'r1', outcome: 'confirmed' }] })
    render(<IntakePanel permissions={{ view: true, intake_confirm: true }} permState="ready" initialView="waiting" />)
    await screen.findByText('TM701')
    fireEvent.click(screen.getAllByRole('button', { name: 'Confirm' })[0])
    await waitFor(() => expect(api.confirmIntake).toHaveBeenCalledWith(['r1']))
    await screen.findByText('1 confirmed.')
    expect(api.listIntake).toHaveBeenCalledTimes(2)
  })

  it('needs a reason to return a vehicle', async () => {
    render(<IntakePanel permissions={{ view: true, intake_confirm: true }} permState="ready" initialView="waiting" />)
    await screen.findByText('TM701')
    fireEvent.click(screen.getAllByRole('button', { name: 'Return' })[0])
    const dialog = await screen.findByRole('dialog')
    const submit = [...dialog.querySelectorAll('button')].find((b) => b.textContent.trim() === 'Return')
    expect(submit).toBeDisabled()
    fireEvent.change(dialog.querySelector('textarea'), { target: { value: 'Wrong site entered' } })
    expect(submit).not.toBeDisabled()
  })

  it('shows an error with retry when the list fails', async () => {
    api.listIntake.mockRejectedValue(new Error('boom'))
    render(<IntakePanel permissions={{ view: true, intake_confirm: true }} permState="ready" initialView="waiting" />)
    await screen.findByText(intakeEn.loadErrorTitle)
  })

  it('denies without permission', () => {
    render(<IntakePanel permissions={{}} permState="ready" />)
    expect(screen.getByText(intakeEn.deniedTitle)).toBeTruthy()
  })
})

describe('IntakePanel sheet: only the asset code is typed', () => {
  it('fills plate, site and the open item, shows the source and sends a valid payload', async () => {
    window.localStorage.clear()
    api.listRegisterSites.mockResolvedValue([{ id: 's1', name: 'DIRIYAH-G2' }, { id: 's2', name: 'NHC' }])
    api.lookupFleet.mockResolvedValue(new Map([['TM410', { id: 'f1', asset_no: 'TM410', registration_no: '', vehicle_type: 'TR-MIXER', make: 'Sany', site: 'DIRIYAH-G2' }]]))
    api.lookupOpenItems.mockResolvedValue({ items: new Map([['TM410', [{ id: 'wo:w', source: 'work_order', ref: 'GCKR/JC/1819/1126', complaint: 'Mixer Accelerator cable', job_card_ref: 'GCKR/JC/1819/1126', work_type: 'Repair', priority: 'Medium', at: '2026-11-16' }]]]), unavailable: [] })
    api.upsertIntakeRows.mockResolvedValue({ new: 1, updated: 0, unchanged: 0, already_listed: 0, invalid: 0, released: 0, rows: [] })
    render(<IntakePanel permissions={{ view: true, intake: true }} permState="ready" initialView="sheet" />)
    const asset = await screen.findByLabelText('Asset code 1')
    fireEvent.change(asset, { target: { value: 'tm410' } })
    await screen.findByText('Plate missing in fleet register', {}, { timeout: 3000 })
    await screen.findByText('From work order GCKR/JC/1819/1126')
    const complaint = screen.getByLabelText('Complaint 1')
    expect(complaint.value).toBe('Mixer Accelerator cable')
    expect(complaint.readOnly).toBe(true)
    expect(screen.getByLabelText('Workshop site 1').value).toBe('DIRIYAH-G2')
    fireEvent.click(screen.getByRole('button', { name: /Send to supervisor \(1\)/ }))
    await waitFor(() => expect(api.upsertIntakeRows).toHaveBeenCalled())
    const [p] = api.upsertIntakeRows.mock.calls[0][0].rows
    expect(p).toMatchObject({ asset_no: 'tm410', complaint: 'Mixer Accelerator cable', job_card_ref: 'GCKR/JC/1819/1126', work_type: 'Repair', priority: 'Medium' })
    expect(p).not.toHaveProperty('site') // register site: the server fills it itself
    expect(p.production_out_at).toMatch(/Z$/)
  })

  it('keeps what an older saved draft typed, even with an open item', async () => {
    window.localStorage.clear()
    window.localStorage.setItem('tp.workshopIntake.draft.KSA', JSON.stringify([
      { source_key: 'old-1', asset_no: 'TM410', site: 'NHC', job_card_ref: 'MY-JC', complaint: 'Typed by me', work_type: '', priority: '', production_out_at: '', remarks: '' },
    ]))
    api.listRegisterSites.mockResolvedValue([{ id: 's1', name: 'DIRIYAH-G2' }, { id: 's2', name: 'NHC' }])
    api.lookupFleet.mockResolvedValue(new Map([['TM410', { id: 'f1', asset_no: 'TM410', vehicle_type: 'TR-MIXER', site: 'DIRIYAH-G2' }]]))
    api.lookupOpenItems.mockResolvedValue({ items: new Map([['TM410', [{ id: 'wo:w', source: 'work_order', ref: 'GCKR/JC/1819/1126', complaint: 'Mixer Accelerator cable', job_card_ref: 'GCKR/JC/1819/1126', work_type: 'Repair', priority: 'Medium' }]]]), unavailable: [] })
    api.upsertIntakeRows.mockResolvedValue({ new: 1, updated: 0, unchanged: 0, already_listed: 0, invalid: 0, released: 0, rows: [] })
    render(<IntakePanel permissions={{ view: true, intake: true }} permState="ready" initialView="sheet" />)
    const send = await screen.findByRole('button', { name: /Send to supervisor \(1\)/ }, { timeout: 3000 })
    await waitFor(() => expect(send).not.toBeDisabled(), { timeout: 3000 })
    expect(screen.getByLabelText('Complaint 1').value).toBe('Typed by me')
    expect(screen.getByLabelText('Workshop site 1').value).toBe('NHC')
    fireEvent.click(send)
    await waitFor(() => expect(api.upsertIntakeRows).toHaveBeenCalled())
    expect(api.upsertIntakeRows.mock.calls[0][0].rows[0])
      .toMatchObject({ complaint: 'Typed by me', job_card_ref: 'MY-JC', site: 'NHC' })
  })

  it('a vehicle not in the fleet register cannot be sent', async () => {
    window.localStorage.clear()
    api.lookupFleet.mockResolvedValue(new Map())
    render(<IntakePanel permissions={{ view: true, intake: true }} permState="ready" initialView="sheet" />)
    fireEvent.change(await screen.findByLabelText('Asset code 1'), { target: { value: 'ZZ999' } })
    await screen.findByText('Not in the fleet register', {}, { timeout: 3000 })
    expect(screen.getByRole('button', { name: /Send to supervisor \(0\)/ })).toBeDisabled()
  })
})
