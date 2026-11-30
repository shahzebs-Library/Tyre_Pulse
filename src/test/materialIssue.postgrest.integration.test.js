// @vitest-environment node
/**
 * The material issue register against a REAL PostgREST on a disposable local
 * PostgreSQL: the quoted `in` list, the `match` filter, `ilike` / `or`, paging
 * under a 1,000 row response cap and row security, through the real supabase-js.
 *
 * Skipped unless both binaries are named, so a machine without them is not red:
 *   POSTGREST_BIN   path to the postgrest executable
 *   PG_BIN          directory holding initdb, pg_ctl and psql
 *   POSTGREST_LIBS  optional DYLD_LIBRARY_PATH for an extracted (not installed) build
 * Data goes under the temporary directory (TMPDIR) and is deleted afterwards.
 * No network beyond 127.0.0.1 and no live database.
 */
import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest'
import { execFileSync, spawn } from 'node:child_process'
import { createHmac, randomUUID } from 'node:crypto'
import { mkdtempSync, mkdirSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:net'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { createClient } from '@supabase/supabase-js'

const h = vi.hoisted(() => ({ client: null }))
vi.mock('../lib/supabase', () => ({ supabase: { from: (table) => h.client.from(table) } }))

import { countUnslippedLines, listSlipsFromConsumption } from '../lib/api/materialIssue'
import { canonicalIssueNumber, slipFilterOptions, slipKey } from '../lib/materialIssue'

const { POSTGREST_BIN, PG_BIN, POSTGREST_LIBS } = process.env
const SECRET = 'local-integration-test-secret-0123456789'
const HIDDEN_SITE = 'HIDDEN-SITE'
const BASE = 'GC/MIS/0001/0326'
// Quotes, comma, brackets, backslash and the characters a URL or filter reads.
const ODD = 'Q,1"(X)\\{}[].*+?^$|%&=#;:\'<>~!@'
const LONG = `L/${'/'.repeat(1900)}`
// Asked of the language itself, not of the code under test.
const TRIMMED = Array.from({ length: 0x10000 }, (_, code) => String.fromCharCode(code)).filter((c) => c.trim() === '')

/* ---------------------------------------------------------------- seed */
const seed = []
function row(over = {}) {
  const r = {
    id: randomUUID(), issue_number: BASE, country: 'KSA', event_date: '2026-03-10', site: 'NHC',
    store_code: 'ST-1', item_description: 'Oil filter', line_cost: 10, ...over,
  }
  seed.push(r)
  return r
}
const old = { event_date: '2026-01-02' }
row()
row({ ...old, issue_number: ` ${BASE.toLowerCase()} `, country: ' ksa ' })
row({ ...old, item_description: 'Brake pad', site: ' DIRIYAH ', store_code: 'ST-2\t' })
// One stored spelling for every character String.trim() removes, on both ends.
for (const c of TRIMMED) row({ ...old, issue_number: `${c}${BASE}${c}` })
// Not trimmed by JavaScript, so these are other numbers and must stay apart.
for (const c of ['\u0085', '᠎', '​']) row({ ...old, issue_number: `${c}${BASE}` })
row({ ...old, issue_number: `${BASE}0` })
row({ ...old, site: HIDDEN_SITE })
row({ country: 'UAE' })
row({ ...old, country: 'UAE', issue_number: BASE.toLowerCase() })
row({ issue_number: ODD, event_date: '2026-03-09' })
row({ ...old, issue_number: ` ${ODD.toLowerCase()}\n` })
row({ issue_number: 'GC/ß', event_date: '2026-03-09' })
row({ ...old, issue_number: ' gc/ß' })
row({ issue_number: 'GC/SS', event_date: '2026-03-09' })
row({ issue_number: 'NULL', event_date: '2026-03-08' })
row({ issue_number: 'IN\nSIDE, "TWO"', event_date: '2026-03-08' })
row({ issue_number: LONG, event_date: '2026-03-08' })
row({ ...old, issue_number: LONG })
// One slip bigger than one response, and more identities than one batch.
for (let i = 0; i < 1500; i += 1) row({ issue_number: 'BIG', event_date: i ? '2026-01-03' : '2026-03-07' })
for (let i = 0; i < 230; i += 1) {
  // Every fortieth number is long.
  const issue_number = `GC/MIS/${1000 + i}/0326${i % 40 === 0 ? '/'.repeat(200) : ''}`
  row({ issue_number, event_date: '2026-03-05' })
  row({ issue_number: i % 2 ? issue_number : `${issue_number}\t`, ...old })
}
row({ issue_number: null })
row({ issue_number: null })

const visible = seed.filter((r) => r.site !== HIDDEN_SITE && r.issue_number != null)
const inMarch = (r) => r.event_date >= '2026-03-01' && r.event_date <= '2026-03-31'
const idsOf = (key) => visible.filter((r) => slipKey(r.country, r.issue_number) === key).map((r) => r.id).sort()
const keysWhere = (test) => [...new Set(visible.filter(test).map((r) => slipKey(r.country, r.issue_number)))].sort()

/* ------------------------------------------------------------- servers */
const lit = (v) => (v == null ? 'null' : `'${String(v).replace(/'/g, "''")}'`)
const freePort = () => new Promise((resolve, reject) => {
  const s = createServer()
  s.on('error', reject)
  s.listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => resolve(port)) })
})
function token(claims) {
  const part = (o) => Buffer.from(JSON.stringify(o)).toString('base64url')
  const body = `${part({ alg: 'HS256', typ: 'JWT' })}.${part(claims)}`
  return `${body}.${createHmac('sha256', SECRET).update(body).digest('base64url')}`
}

const requests = []
let dir
let postgrest
let postgrestLog = ''

function pg(tool, args, input) {
  return execFileSync(join(PG_BIN, tool), args, {
    input, encoding: 'utf8', stdio: ['pipe', 'pipe', 'pipe'], env: { ...process.env, LC_ALL: 'en_US.UTF-8', PGCLIENTENCODING: 'UTF8' },
  })
}

async function startServers() {
  dir = mkdtempSync(join(tmpdir(), 'mi-pgrst-'))
  const data = join(dir, 'data')
  const sock = join(dir, 's')
  mkdirSync(sock)
  pg('initdb', ['-D', data, '-U', 'postgres', '--encoding=UTF8', '--locale=en_US.UTF-8', '-A', 'trust'])
  execFileSync(join(PG_BIN, 'pg_ctl'), ['-D', data, '-w', '-l', join(dir, 'pg.log'), '-o', `-c listen_addresses='' -k ${sock}`, 'start'],
    { stdio: 'ignore', env: { ...process.env, LC_ALL: 'en_US.UTF-8' } })
  const columns = ['id', 'issue_number', 'country', 'event_date', 'site', 'store_code', 'item_description', 'line_cost']
  const schema = `
    create role anon nologin; create role authenticated nologin;
    create role authenticator login noinherit; grant anon, authenticated to authenticator;
    create table public.parts_consumption (
      id uuid primary key, issue_number text, work_order_no text, event_date date, txn_date text, asset_code text,
      asset_description text, asset_type text, site text, store_code text, cost_center text, item_code text,
      item_description text, qty text, uom text, unit_cost numeric, line_cost numeric, tyre_cost numeric,
      spare_cost numeric, oil_cost numeric, cost_category text, currency text, country text, source_system text,
      source_row text);
    alter table public.parts_consumption enable row level security;
    create policy sel on public.parts_consumption for select to authenticated using (true);
    create policy ctry on public.parts_consumption as restrictive for select to public
      using (country is null or lower(btrim(country)) = any (array['ksa','uae']));
    create policy site on public.parts_consumption as restrictive for select to public
      using (site is null or btrim(site) = '' or upper(btrim(site)) = any (array['NHC','DIRIYAH']));
    grant select on public.parts_consumption to authenticated;
    insert into public.parts_consumption (${columns.join(',')}) values
    ${seed.map((r) => `(${columns.map((c) => lit(r[c])).join(',')})`).join(',\n')};
  `
  pg('psql', ['-h', sock, '-U', 'postgres', '-d', 'postgres', '-q', '-v', 'ON_ERROR_STOP=1'], schema)

  const port = await freePort()
  const conf = join(dir, 'postgrest.conf')
  writeFileSync(conf, [
    `db-uri = "postgres://authenticator@/postgres?host=${encodeURIComponent(sock)}"`,
    'db-schemas = "public"', 'db-anon-role = "anon"', 'db-config = false', 'db-max-rows = 1000',
    `jwt-secret = "${SECRET}"`, 'server-host = "127.0.0.1"', `server-port = ${port}`,
  ].join('\n'))
  postgrest = spawn(POSTGREST_BIN, [conf], {
    env: { ...process.env, ...(POSTGREST_LIBS ? { DYLD_LIBRARY_PATH: POSTGREST_LIBS } : {}) },
  })
  postgrest.stdout.on('data', (d) => { postgrestLog += d })
  postgrest.stderr.on('data', (d) => { postgrestLog += d })

  const base = `http://127.0.0.1:${port}`
  const jwt = token({ role: 'authenticated', exp: Math.floor(Date.now() / 1000) + 3600 })
  h.client = createClient(base, jwt, {
    auth: { persistSession: false, autoRefreshToken: false },
    global: {
      // supabase-js adds the gateway prefix; PostgREST itself serves from the root.
      fetch: async (input, init) => {
        const url = String(input).replace('/rest/v1/', '/')
        const response = await fetch(url, init)
        requests.push({ url, status: response.status, body: init?.method === 'HEAD' ? '' : await response.clone().text() })
        return response
      },
    },
  })
  for (let i = 0; i < 200; i += 1) {
    try {
      const probe = await fetch(`${base}/parts_consumption?select=id&limit=1`, { headers: { Authorization: `Bearer ${jwt}` } })
      if (probe.ok) return
    } catch { /* not listening yet */ }
    await new Promise((resolve) => setTimeout(resolve, 100))
  }
  throw new Error(`PostgREST did not start: ${postgrestLog.slice(-2000)}`)
}

/* --------------------------------------------------------------- tests */
describe.skipIf(!POSTGREST_BIN || !PG_BIN)('material issue register against a real PostgREST', () => {
  beforeAll(startServers, 120000)
  afterAll(() => {
    postgrest?.kill('SIGTERM')
    if (!dir) return
    try { pg('pg_ctl', ['-D', join(dir, 'data'), '-m', 'immediate', 'stop']) } catch { /* never started */ }
    rmSync(dir, { recursive: true, force: true })
  })

  const march = { country: 'All', from: '2026-03-01', to: '2026-03-31' }
  async function load(opts) {
    requests.length = 0
    const result = await listSlipsFromConsumption(opts)
    expect(requests.filter((r) => r.status >= 300)).toEqual([])
    for (const slip of result.slips) {
      expect(slip.lines.map((l) => l.id).sort(), slip.issueNumber.slice(0, 40)).toEqual(idsOf(slip.key))
    }
    return result
  }
  const keys = (result) => result.slips.map((s) => s.key).sort()
  const of = (marker) => requests.filter((r) => r.url.includes(marker))

  it('returns every visible line of every slip, in all stored spellings', async () => {
    const r = await load(march)
    expect(keys(r)).toEqual(keysWhere(inMarch))
    expect(r.truncated).toBe(false)
    const base = r.slips.find((s) => s.key === slipKey('KSA', BASE))
    expect(base.lineCount).toBe(3 + TRIMMED.length)
    expect(r.lines.some((l) => l.site === HIDDEN_SITE)).toBe(false)
    expect(r.slips.find((s) => s.issueNumber === 'BIG').lineCount).toBe(1500)
    expect(r.slips.find((s) => s.key === slipKey('KSA', ODD)).lineCount).toBe(2)
    expect(r.slips.find((s) => s.key === slipKey('KSA', 'GC/ß')).lineCount).toBe(2)
    expect(r.slips.find((s) => s.key === slipKey('KSA', 'GC/SS')).lineCount).toBe(1)
    expect(r.slips.find((s) => s.issueNumber === LONG).lineCount).toBe(2)
    // Newest matched line first.
    const newest = (s) => s.lines.filter(inMarch).map((l) => l.event_date).sort().at(-1)
    const dates = r.slips.map(newest)
    expect(dates).toEqual([...dates].sort().reverse())
    // More identities than one batch, long numbers split by encoded length, and
    // a batch larger than one capped response paged to the end.
    expect(of('issue_number=in.').length).toBeGreaterThan(3)
    expect(of('issue_number=in.').some((q) => q.url.includes('offset=1000'))).toBe(true)
  }, 60000)

  it('reads exactly the padded or lower-case numbers with the match filter', async () => {
    await load(march)
    // Read twice (before and after the line reads), one response each here.
    const reads = of('issue_number=match.')
    expect(reads).toHaveLength(2)
    const got = JSON.parse(reads[0].body).map((x) => x.issue_number).sort()
    const want = visible.map((x) => x.issue_number).filter((v) => canonicalIssueNumber(v) !== v).sort()
    expect(want.length).toBeGreaterThan(TRIMMED.length)
    expect(got).toEqual(want)
  }, 60000)

  it('keeps countries apart and applies the country filter to the slips', async () => {
    const r = await load({ ...march, country: 'UAE' })
    expect(keys(r)).toEqual([slipKey('UAE', BASE)])
    expect(r.slips[0].lineCount).toBe(2)
  }, 60000)

  it('shows the whole slip for a search, and for a padded site or store it offers', async () => {
    const searched = await load({ ...march, from: '2026-01-01', search: 'brake' })
    expect(keys(searched)).toEqual([slipKey('KSA', BASE)])
    const options = slipFilterOptions(searched.slips)
    expect(options.sites).toContain(' DIRIYAH ')
    expect(options.stores).toContain('ST-2\t')
    for (const filter of [{ site: ' DIRIYAH ' }, { store: 'ST-2\t' }]) {
      const r = await load({ ...march, from: '2026-01-01', ...filter })
      expect(keys(r)).toEqual([slipKey('KSA', BASE)])
    }
  }, 60000)

  it('never cuts a slip at the line cap', async () => {
    const r = await load({ ...march, max: 40 })
    expect(r.truncated).toBe(true)
    expect(r.slips.length).toBeGreaterThan(0)
    expect(r.lines.length).toBe(r.slips.reduce((n, s) => n + s.lineCount, 0))
  }, 60000)

  it('counts lines with no slip number', async () => {
    expect(await countUnslippedLines({ country: 'KSA', from: '2026-03-01', to: '2026-03-31' })).toBe(2)
  })
})
