import { describe, it, expect, vi, beforeEach } from 'vitest'

// Cost/M3 uploads must reach the console Import History. import_files.storage_path
// is NOT NULL and the identity trigger refuses a path that does not start with
// the caller's org, so the log write must send one in the pipeline's shape.

const h = vi.hoisted(() => ({ inserts: [], fileError: null }))
vi.mock('../lib/api/imports', () => ({
  importStoragePath: vi.fn(async ({ country, module, filename }) => `ORG1/${country || 'NA'}/${module}/uuid-1/${filename}`),
}))
vi.mock('../lib/api/_client', async (importOriginal) => {
  const actual = await importOriginal()
  const from = (table) => ({
    insert: (row) => {
      h.inserts.push([table, row])
      const res = table === 'import_files'
        ? { data: h.fileError ? null : { id: 'file-1' }, error: h.fileError }
        : { data: null, error: null }
      return { select: () => ({ single: () => Promise.resolve(res) }), then: (r) => r(res) }
    },
  })
  return { ...actual, supabase: { from } }
})

const { logIntakeToHistory } = await import('../lib/api/costPerM3.js')

beforeEach(() => { h.inserts = []; h.fileError = null })

describe('logIntakeToHistory', () => {
  it('sends an org-prefixed storage_path and links the batch to the file', async () => {
    await logIntakeToHistory({ filename: 'sco.xlsx', sizeBytes: 100, module: 'sco', country: 'KSA',
      result: { read: 10, inserted: 8, updated: 1, skipped: 1, failed: 0 }, at: '2026-11-29T00:00:00Z' })
    const [t1, file] = h.inserts[0]
    expect(t1).toBe('import_files')
    expect(file.storage_path).toBe('ORG1/KSA/cost_m3_sco/uuid-1/sco.xlsx')
    expect(file.original_filename).toBe('sco.xlsx')
    const [t2, batch] = h.inserts[1]
    expect(t2).toBe('import_batches')
    expect(batch).toMatchObject({ file_id: 'file-1', country: 'KSA', module: 'sco', imported_rows: 9, import_status: 'committed' })
  })

  it('does not write an orphan batch when the file record is refused, and never throws', async () => {
    h.fileError = { code: '42501', message: 'denied' }
    await expect(logIntakeToHistory({ filename: 'x.xlsx', module: 'sany', country: 'KSA', result: {} })).resolves.toBeUndefined()
    expect(h.inserts.map((i) => i[0])).toEqual(['import_files'])
  })
})
