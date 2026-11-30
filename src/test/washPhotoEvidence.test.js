import { describe, it, expect, vi, beforeEach } from 'vitest'

const calls = vi.hoisted(() => ({ upsert: [], insert: [] }))
vi.mock('../lib/supabase', () => {
  const chain = (row) => {
    const b = {
      select: () => b, eq: () => b, maybeSingle: async () => ({ data: row, error: null }),
      single: async () => ({ data: row, error: null }),
    }
    return b
  }
  return {
    supabase: {
      from: () => ({
        upsert: (p, o) => { calls.upsert.push({ p, o }); return chain({ id: 'w1', ...p }) },
        insert: (p) => { calls.insert.push(p); return chain({ id: 'w2', ...p }) },
      }),
    },
  }
})

import { washPhotoEvidence, washPhotosComplete } from '../lib/washDetails'
import { createWashRecord } from '../lib/api/washRecords'

describe('web wash photo evidence (same shape as the phone)', () => {
  it('orders before then after and indexes evidence by photo position', () => {
    const r = washPhotoEvidence([
      { ref: 'tp-storage://a', stage: 'after', taken_at: '2026-11-29T08:10:00Z' },
      { ref: 'tp-storage://b', stage: 'before', taken_at: '2026-11-29T08:00:00Z' },
    ])
    expect(r.photos).toEqual(['tp-storage://b', 'tp-storage://a'])
    expect(r.photo_evidence).toEqual([
      { index: 0, stage: 'before', taken_at: '2026-11-29T08:00:00.000Z' },
      { index: 1, stage: 'after', taken_at: '2026-11-29T08:10:00.000Z' },
    ])
  })
  it('needs at least one before and one after', () => {
    expect(washPhotosComplete([])).toBe(false)
    expect(washPhotosComplete([{ ref: 'x', stage: 'before' }])).toBe(false)
    expect(washPhotosComplete([{ ref: 'x', stage: 'before' }, { ref: 'y', stage: 'after' }])).toBe(true)
  })
})

describe('createWashRecord photos column', () => {
  beforeEach(() => { calls.upsert.length = 0; calls.insert.length = 0 })
  it('sends [] (never null) when there are no photos: photos is NOT NULL', async () => {
    await createWashRecord({ asset_no: 'TM-1', wash_type: 'Full', client_uuid: 'c1' })
    expect(calls.upsert[0].p.photos).toEqual([])
    await createWashRecord({ asset_no: 'TM-1', wash_type: 'Full' })
    expect(calls.insert[0].photos).toEqual([])
  })
})
