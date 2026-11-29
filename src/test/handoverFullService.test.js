import { beforeEach, describe, expect, it, vi } from 'vitest'

// A Supabase seam whose insert/update refuses any payload naming a column the
// simulated database does not have (PostgREST PGRST204), so the service's
// step-down from the full-handover columns can be checked end to end.
const h = vi.hoisted(() => {
  class ServiceError extends Error {
    constructor(message, code, cause) { super(message); this.name = 'ServiceError'; this.code = code; this.cause = cause }
  }
  const state = { known: null, inserts: [], updates: [], selects: [], upserts: [], saved: new Map() }
  const missing = (keys) => {
    const bad = state.known ? keys.filter((k) => !state.known.has(k)) : []
    return bad.length ? { code: 'PGRST204', message: `Could not find the '${bad[0]}' column of 'handover_reports' in the schema cache` } : null
  }
  const colsOf = (s) => String(s || '').split(',').map((c) => c.trim()).filter(Boolean)
  const from = vi.fn(() => ({
    // Idempotent save: ON CONFLICT (client_uuid) DO NOTHING returns no row
    // when the same client_uuid was already saved.
    upsert: (p, opts) => ({
      select: (cols) => ({
        maybeSingle: () => {
          state.inserts.push(p); state.upserts.push(opts)
          const err = missing([...Object.keys(p), ...colsOf(cols)])
          if (err) return Promise.resolve({ data: null, error: err })
          if (state.saved.has(p.client_uuid)) return Promise.resolve({ data: null, error: null })
          const row = { id: 'row-1', ...p }
          state.saved.set(p.client_uuid, row)
          return Promise.resolve({ data: row, error: null })
        },
      }),
    }),
    select: () => ({
      eq: (k, v) => ({
        single: () => {
          state.selects.push([k, v])
          const row = state.saved.get(v)
          return Promise.resolve(row ? { data: row, error: null } : { data: null, error: { code: 'PGRST116', message: 'no rows' } })
        },
      }),
    }),
    insert: (p) => ({
      select: (cols) => ({
        single: () => {
          state.inserts.push(p)
          const err = missing([...Object.keys(p), ...colsOf(cols)])
          return Promise.resolve(err ? { data: null, error: err } : { data: { id: 'row-1', ...p }, error: null })
        },
      }),
    }),
    update: (p) => ({
      eq: () => ({
        select: (cols) => ({
          single: () => {
            state.updates.push(p)
            const err = missing([...Object.keys(p), ...colsOf(cols)])
            return Promise.resolve(err ? { data: null, error: err } : { data: { id: 'row-1', ...p }, error: null })
          },
        }),
      }),
    }),
  }))
  return { ServiceError, state, from, rpc: vi.fn() }
})

vi.mock('../lib/api/_client', () => ({
  supabase: { from: h.from, rpc: h.rpc },
  unwrap: (result) => { if (result?.error) throw result.error; return result?.data },
  applyCountry: (q) => q,
  ServiceError: h.ServiceError,
  isMissingColumn: (err) => ['PGRST204', '42703'].includes(String(err?.code || '')),
}))

import {
  createHandoverReport, updateHandoverReport, decideHandoverReceipt, getVehicleOpenHandoverIssues,
  COLS, FULL_COLS,
} from '../lib/api/handoverReports'

const FULL = {
  asset_no: 'tm514', handover_type: 'shift_change', shift: 'night', adblue_pct: '40', fuel_level_pct: '60',
  client_uuid: '11111111-2222-4333-8444-555555555555', fit_to_drive: false, to_site: '',
  notes: 'Left mirror cracked.',
  checklist: [{ key: 'mirrors', item: 'Mirrors', result: 'defect', note: 'Cracked', photo: 'tp-storage://tyre-photos/m.jpg' }],
  equipment: [{ key: 'keys', item: 'Keys', present: true, count: '2' }, { key: 'jack', item: 'Jack', present: false }],
  documents: [{ key: 'insurance', item: 'Insurance', present: false }],
  defects: [{ key: 'mirrors', item: 'Mirrors', note: 'Cracked', photo: 'tp-storage://tyre-photos/m.jpg' }],
}

beforeEach(() => {
  h.state.known = null; h.state.inserts = []; h.state.updates = []; h.state.upserts = []; h.state.selects = []; h.state.saved = new Map()
  h.rpc.mockReset()
})

describe('createHandoverReport on an updated database', () => {
  it('is idempotent on client_uuid: a retry after a lost response returns the saved row', async () => {
    const first = await createHandoverReport(FULL)
    expect(h.state.upserts[0]).toEqual({ onConflict: 'client_uuid', ignoreDuplicates: true })
    const retry = await createHandoverReport(FULL)
    expect(retry.id).toBe(first.id)
    expect(h.state.saved.size).toBe(1)
    expect(h.state.selects).toEqual([['client_uuid', FULL.client_uuid]])
  })

  it('sends the full-handover fields in one insert', async () => {
    const row = await createHandoverReport(FULL)
    expect(h.state.inserts).toHaveLength(1)
    expect(h.state.inserts[0]).toMatchObject({
      handover_type: 'shift_change', shift: 'night', adblue_pct: 40, fit_to_drive: false,
      client_uuid: FULL.client_uuid, open_issues_reviewed: false,
    })
    expect(h.state.inserts[0].equipment[0]).toMatchObject({ key: 'keys', present: true, count: 2 })
    expect(row._basic).toBeUndefined()
  })

  it('refuses AdBlue above 100%', async () => {
    await expect(createHandoverReport({ ...FULL, adblue_pct: '120' })).rejects.toThrow(/AdBlue/)
  })
})

describe('createHandoverReport on a database without the full-handover columns', () => {
  it('retries without the new columns, folds the type and keeps the details in the notes', async () => {
    h.state.known = new Set([...FULL_COLS.split(','), 'approval_status'])
    const row = await createHandoverReport(FULL)
    expect(h.state.inserts).toHaveLength(2)
    const second = h.state.inserts[1]
    for (const k of ['client_uuid', 'shift', 'adblue_pct', 'checklist', 'equipment', 'documents', 'defects', 'fit_to_drive', 'to_site']) {
      expect(second).not.toHaveProperty(k)
    }
    expect(second.handover_type).toBe('checkout')
    expect(second.notes).toMatch(/Left mirror cracked/)
    expect(second.notes).toMatch(/Handover type: Shift change/)
    expect(second.notes).toMatch(/Fit to drive: NO/)
    expect(second.notes).toMatch(/Missing equipment: Jack/)
    expect(second.notes).toMatch(/Missing documents: Insurance/)
    expect(row._basic).toBe(true)
  })

  it('a to-workshop handover folds to check-in', async () => {
    h.state.known = new Set([...FULL_COLS.split(','), 'approval_status'])
    await createHandoverReport({ ...FULL, handover_type: 'to_workshop' })
    expect(h.state.inserts[1].handover_type).toBe('checkin')
  })

  it('steps all the way down to the base columns on the oldest database', async () => {
    h.state.known = new Set([...COLS.split(','), 'approval_status'])
    const row = await createHandoverReport(FULL)
    expect(h.state.inserts).toHaveLength(3)
    expect(h.state.inserts[2]).not.toHaveProperty('site')
    expect(h.state.inserts[2].approval_status).toBe('pending_supervisor')
    expect(row).toMatchObject({ _legacy: true, _basic: true })
  })

  it('updates drop the new columns too', async () => {
    h.state.known = new Set([...FULL_COLS.split(','), 'approval_status'])
    await updateHandoverReport('row-1', { shift: 'day', notes: 'x', handover_type: 'yard_out' })
    const last = h.state.updates[h.state.updates.length - 1]
    expect(last).not.toHaveProperty('shift')
    expect(last.handover_type).toBe('checkout')
  })
})

describe('receiver decision and open issues RPCs', () => {
  it('reports notAvailable when the function is not on the database', async () => {
    h.rpc.mockResolvedValueOnce({ data: null, error: { code: 'PGRST202', message: 'Could not find the function public.decide_handover_receipt' } })
    await expect(decideHandoverReceipt('row-1', { decision: 'accepted' })).resolves.toEqual({ ok: false, notAvailable: true })
  })

  it('refuses a refusal without a reason before calling the server', async () => {
    await expect(decideHandoverReceipt('row-1', { decision: 'refused', note: '  ' })).rejects.toThrow(/reason/)
    expect(h.rpc).not.toHaveBeenCalled()
  })

  it('passes the decision through', async () => {
    h.rpc.mockResolvedValueOnce({ data: { ok: true }, error: null })
    await decideHandoverReceipt('row-1', { decision: 'accepted_with_notes', note: 'Low tyre', reviewedOpenIssues: true })
    expect(h.rpc).toHaveBeenCalledWith('decide_handover_receipt', {
      p_id: 'row-1', p_decision: 'accepted_with_notes', p_note: 'Low tyre', p_reviewed_open_issues: true,
    })
  })

  it('open issues resolve to null when the function is missing, {} when there is no history', async () => {
    h.rpc.mockResolvedValueOnce({ data: null, error: { code: 'PGRST202', message: 'missing' } })
    expect(await getVehicleOpenHandoverIssues('tm514')).toBeNull()
    h.rpc.mockResolvedValueOnce({ data: {}, error: null })
    expect(await getVehicleOpenHandoverIssues('tm514')).toEqual({})
    h.rpc.mockResolvedValueOnce({ data: { handover_id: 'h1', defects: [] }, error: null })
    expect(await getVehicleOpenHandoverIssues('tm514')).toMatchObject({ handover_id: 'h1' })
  })
})
