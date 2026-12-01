/**
 * Package 2.06: the location editor must not erase capacity or storage rules
 * after a failed or partial read. The save goes through the real
 * saveLocationWithRules, so the assertions are on the RPC payload itself.
 */
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { render, screen, fireEvent, waitFor, within } from '@testing-library/react'

const RULE_KEYS = ['capacity_qty', 'capacity_uom', 'restriction', 'restriction_note', 'van_asset_no']

const db = vi.hoisted(() => ({ rpc: vi.fn(), read: vi.fn() }))

vi.mock('../lib/api/_client', async (importOriginal) => {
  const actual = await importOriginal()
  const builder = () => {
    const q = {
      select: () => q, or: () => q, eq: () => q, order: () => q, range: () => q,
      then: (ok, no) => db.read().then(ok, no),
    }
    return q
  }
  return { ...actual, supabase: { from: builder, rpc: (...a) => db.rpc(...a) } }
})
vi.mock('../lib/api/inventory', async (importOriginal) => {
  const actual = await importOriginal()
  return {
    ...actual,
    listLocations: () => Promise.resolve({
      status: 'ok',
      truncated: false,
      rows: [
        { id: 'wh1', country: 'KSA', site: 'NHC', parent_id: null, location_type: 'warehouse', code: 'WH1', name: 'Main', active: true, responsible_user_id: null },
        { id: 'b1', country: 'KSA', site: 'NHC', parent_id: 'wh1', location_type: 'bin', code: 'B01', name: 'Bin one', active: true, responsible_user_id: 'user-7' },
        { id: 'b2', country: 'KSA', site: 'NHC', parent_id: 'wh1', location_type: 'bin', code: 'B02', name: 'Bin two', active: true, responsible_user_id: null },
        { id: 'v1', country: 'KSA', site: 'NHC', parent_id: 'wh1', location_type: 'service_van', code: 'VAN1', name: 'Van one', active: true, responsible_user_id: null },
      ],
    }),
    listAssignablePeople: () => Promise.resolve([{ id: 'user-7', full_name: 'Store Lead' }]),
  }
})
vi.mock('../lib/api/sites', () => ({ listSites: () => Promise.resolve([{ name: 'NHC', country: 'KSA' }]) }))
vi.mock('../contexts/AuthContext', () => ({ useAuth: () => ({ profile: { id: 'u1', role: 'Manager' }, isSuperAdmin: false }) }))

import LocationsSection from '../components/inventory/LocationsSection'
import { LanguageProvider } from '../contexts/LanguageContext'
import { saveLocationWithRules } from '../lib/api/warehouseAssets'

const HIT = {
  location_id: 'b1', capacity_qty: 40, capacity_uom: 'EA', restriction: 'tyres_only', restriction_note: 'Tyres only', van_asset_no: null, responsible_user_id: 'someone-else',
}
const ok = (rows) => Promise.resolve({ data: rows, error: null })
const failed = () => Promise.resolve({ data: null, error: { code: '57014', message: 'canceling statement due to statement timeout' } })
const missingView = () => Promise.resolve({ data: null, error: { code: '42P01', message: 'relation does not exist' } })

const renderIt = () => render(<LanguageProvider><LocationsSection scope={{ country: 'KSA', site: 'all' }} /></LanguageProvider>)
const openEditor = async (code) => {
  fireEvent.click(await screen.findByRole('button', { name: `Edit ${code}` }))
  return screen.findByRole('dialog')
}
const save = async (dialog) => {
  fireEvent.click(within(dialog).getByRole('button', { name: 'Save' }))
  await waitFor(() => expect(db.rpc).toHaveBeenCalled())
  const [fn, { p_payload: payload }] = db.rpc.mock.calls.at(-1)
  expect(fn).toBe('inv_location_upsert')
  return payload
}
const capacity = (dialog) => within(dialog).getByLabelText(/Capacity \(/)
const unit = (dialog) => within(dialog).getByLabelText(/Capacity unit/)
const rule = (dialog) => within(dialog).getByLabelText(/Storage rule/)
const typeBox = (dialog) => within(dialog).getByLabelText('Type')
const parentBox = (dialog) => within(dialog).getByLabelText('Inside')

beforeEach(() => {
  db.rpc.mockReset(); db.read.mockReset()
  db.rpc.mockResolvedValue({ data: { id: 'b1' }, error: null })
})

describe('location editor and unread rules', () => {
  it.each([
    ['a failed read', failed, /could not be read/],
    ['a missing view (not set up)', missingView, /not set up yet, so they and the type cannot be changed/],
    ['a read without this location', () => ok([{ ...HIT, location_id: 'other' }]), /could not be read/],
  ])('after %s sends none of the rule keys and keeps parent and owner', async (_name, answer, reason) => {
    db.read.mockImplementation(answer)
    renderIt()
    const dialog = await openEditor('B01')
    expect(await within(dialog).findByText(reason)).toBeTruthy()
    expect(capacity(dialog).disabled).toBe(true)
    expect(unit(dialog).disabled).toBe(true)
    expect(rule(dialog).disabled).toBe(true)
    expect(within(dialog).getByRole('button', { name: /Retry/ })).toBeTruthy()
    fireEvent.change(within(dialog).getByLabelText('Name'), { target: { value: 'Renamed' } })
    const payload = await save(dialog)
    for (const k of RULE_KEYS) expect(payload).not.toHaveProperty(k)
    expect(payload).toMatchObject({ id: 'b1', name: 'Renamed', parent_id: 'wh1', responsible_user_id: 'user-7' })
  })

  it('after an ok read sends the saved rules, with parent and owner from the location row', async () => {
    db.read.mockImplementation(() => ok([HIT]))
    renderIt()
    const dialog = await openEditor('B01')
    await waitFor(() => expect(capacity(dialog).value).toBe('40'))
    expect(capacity(dialog).disabled).toBe(false)
    expect(within(dialog).queryByRole('button', { name: /Retry/ })).toBeNull()
    const payload = await save(dialog)
    expect(payload).toMatchObject({
      parent_id: 'wh1', responsible_user_id: 'user-7', capacity_qty: 40, capacity_uom: 'EA', restriction: 'tyres_only', restriction_note: 'Tyres only', van_asset_no: null,
    })
  })

  it('Retry reads again and then unlocks the rules', async () => {
    db.read.mockImplementation(failed)
    renderIt()
    const dialog = await openEditor('B01')
    await within(dialog).findByText(/could not be read/)
    db.read.mockImplementation(() => ok([HIT]))
    fireEvent.click(within(dialog).getByRole('button', { name: /Retry/ }))
    await waitFor(() => expect(capacity(dialog).value).toBe('40'))
    expect(within(dialog).queryByText(/could not be read/)).toBeNull()
    expect(typeBox(dialog).disabled).toBe(false)
    expect((await save(dialog)).capacity_qty).toBe(40)
  })

  it.each([
    ['a failed read', failed],
    ['a missing view', missingView],
    ['a read without this location', () => ok([])],
  ])('after %s the type cannot be changed, so a bin never becomes a van without a vehicle', async (_name, answer) => {
    db.read.mockImplementation(answer)
    renderIt()
    const dialog = await openEditor('B01')
    await within(dialog).findByRole('button', { name: /Retry/ })
    expect(typeBox(dialog).disabled).toBe(true)
    expect(within(dialog).getByText(/and the type cannot be changed/)).toBeTruthy()
    // The rest of the form stays editable, and the saved type is what is sent.
    expect((await save(dialog)).location_type).toBe('bin')
  })

  it('a service van whose vehicle was not read cannot be moved; a bin still can', async () => {
    db.read.mockImplementation(failed)
    renderIt()
    let dialog = await openEditor('VAN1')
    await within(dialog).findByRole('button', { name: /Retry/ })
    expect(parentBox(dialog).disabled).toBe(true)
    expect(within(dialog).getByText(/cannot be moved until they are read/)).toBeTruthy()
    expect((await save(dialog)).parent_id).toBe('wh1')
    dialog = await openEditor('B01')
    await within(dialog).findByRole('button', { name: /Retry/ })
    expect(parentBox(dialog).disabled).toBe(false)
  })

  it('a service van with its vehicle read can be moved', async () => {
    db.read.mockImplementation(() => ok([{ location_id: 'v1', van_asset_no: 'MX-214' }]))
    renderIt()
    const dialog = await openEditor('VAN1')
    await waitFor(() => expect(parentBox(dialog).disabled).toBe(false))
    fireEvent.change(parentBox(dialog), { target: { value: '' } })
    expect(await save(dialog)).toMatchObject({ parent_id: null, van_asset_no: 'MX-214' })
  })

  it('stays locked during a save, even when the rules arrive before it finishes', async () => {
    let rulesArrive
    let saveFinishes
    db.read.mockImplementationOnce(() => ok([])).mockImplementationOnce(() => new Promise((r) => { rulesArrive = () => r({ data: [HIT], error: null }) }))
      .mockImplementation(() => ok([]))
    db.rpc.mockImplementation(() => new Promise((r) => { saveFinishes = () => r({ data: { id: 'b1' }, error: null }) }))
    renderIt()
    const dialog = await openEditor('B01')
    const payload = await save(dialog)
    expect(payload).not.toHaveProperty('capacity_qty')
    rulesArrive()
    await waitFor(() => expect(capacity(dialog).value).toBe('40'))
    for (const box of [capacity(dialog), unit(dialog), rule(dialog), typeBox(dialog), parentBox(dialog), within(dialog).getByLabelText('Name')]) {
      expect(box.matches(':disabled')).toBe(true)
    }
    saveFinishes()
    await waitFor(() => expect(screen.queryByRole('dialog')).toBeNull())
  })

  it('keeps the type locked while the rules are still being read', async () => {
    db.read.mockImplementationOnce(() => ok([])).mockImplementation(() => new Promise(() => {}))
    renderIt()
    const dialog = await openEditor('B01')
    expect(typeBox(dialog).disabled).toBe(true)
    expect(capacity(dialog).disabled).toBe(true)
  })

  it('with the rules read, a change to service van requires the vehicle', async () => {
    db.read.mockImplementation(() => ok([HIT]))
    renderIt()
    const dialog = await openEditor('B01')
    await waitFor(() => expect(typeBox(dialog).disabled).toBe(false))
    fireEvent.change(typeBox(dialog), { target: { value: 'service_van' } })
    fireEvent.click(within(dialog).getByRole('button', { name: 'Save' }))
    expect(await within(dialog).findByRole('alert')).toBeTruthy()
    expect(db.rpc).not.toHaveBeenCalled()
    fireEvent.change(within(dialog).getByLabelText(/Van \(fleet/), { target: { value: 'MX-214' } })
    expect(await save(dialog)).toMatchObject({ location_type: 'service_van', van_asset_no: 'MX-214' })
  })

  it('with the rules read, a service van can become a bin and its vehicle is cleared', async () => {
    db.read.mockImplementation(() => ok([{ location_id: 'b1', van_asset_no: 'MX-214' }]))
    renderIt()
    const dialog = await openEditor('B01')
    // The location row says bin; pick van, then bin again, with a vehicle held in the draft.
    await waitFor(() => expect(typeBox(dialog).disabled).toBe(false))
    fireEvent.change(typeBox(dialog), { target: { value: 'service_van' } })
    expect(within(dialog).getByLabelText(/Van \(fleet/).value).toBe('MX-214')
    fireEvent.change(typeBox(dialog), { target: { value: 'bin' } })
    expect(await save(dialog)).toMatchObject({ location_type: 'bin', van_asset_no: null })
  })

  it('a slow read for one location never fills the editor of another', async () => {
    let release
    db.read.mockImplementationOnce(() => ok([])) // utilisation table under the list
      .mockImplementationOnce(() => new Promise((r) => { release = () => r({ data: [HIT], error: null }) }))
      .mockImplementation(() => ok([{ location_id: 'b2', capacity_qty: 7, capacity_uom: 'L' }]))
    renderIt()
    let dialog = await openEditor('B01')
    fireEvent.click(within(dialog).getByRole('button', { name: 'Cancel' }))
    dialog = await openEditor('B02')
    await waitFor(() => expect(capacity(dialog).value).toBe('7'))
    release()
    await new Promise((r) => setTimeout(r, 0))
    expect(capacity(dialog).value).toBe('7')
    expect(unit(dialog).value).toBe('L')
  })

  it('a new location needs no read and sends its rules', async () => {
    db.read.mockImplementation(failed)
    renderIt()
    fireEvent.click(await screen.findByRole('button', { name: /Add location/ }))
    const dialog = await screen.findByRole('dialog')
    expect(capacity(dialog).disabled).toBe(false)
    expect(typeBox(dialog).disabled).toBe(false)
    expect(within(dialog).queryByText(/could not be read/)).toBeNull()
  })
})

describe('saveLocationWithRules', () => {
  it('omits the five rule keys only when asked to', async () => {
    const draft = { id: 'b1', site: 'NHC', parent_id: 'wh1', location_type: 'bin', code: 'B01', name: 'Bin', responsible_user_id: 'user-7' }
    await saveLocationWithRules(draft, 'k1', { includeRules: false })
    await saveLocationWithRules(draft, 'k2')
    const [first, second] = db.rpc.mock.calls.map((c) => c[1].p_payload)
    for (const k of RULE_KEYS) { expect(first).not.toHaveProperty(k); expect(second).toHaveProperty(k) }
    expect(first).toMatchObject({ parent_id: 'wh1', responsible_user_id: 'user-7', idempotency_key: 'k1' })
  })
})
