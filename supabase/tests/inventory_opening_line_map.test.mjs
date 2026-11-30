// inv_opening_line_map must only accept the company's own item and location, and
// a location inside the caller's scope
// (supabase/migrations/20261130190000_inv_opening_line_map_company_check.sql,
// authored, not applied). PGlite over the live-shaped inventory harness.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { buildDb, call, q, one, id, U, ORG_A, code } from './inventory_harness.test.mjs'

const NAME = '20261130190000_inv_opening_line_map_company_check'
const UP = readFileSync(new URL(`../migrations/${NAME}.sql`, import.meta.url), 'utf8')
const DOWN = readFileSync(new URL(`../rollbacks/${NAME}_ROLLBACK.sql`, import.meta.url), 'utf8')
// The read-only check exactly as written in the migration header.
const headerSql = name => UP.split(`-- >>> ${name}`)[1].split(`-- <<< ${name}`)[0]
  .split('\n').map(l => l.replace(/^--/, '')).join('\n')
const WRONG_LINES = headerSql('wrong line check')
const VERIFY = headerSql('verify check')

const BRAKE = id(104); const UAE_ITEM = id(102); const B_ITEM = id(103)

async function setup ({ fixed = true } = {}) {
  const db = await buildDb()
  if (fixed) await db.exec(UP)
  const loc = (user, p) => call(db, user, 'inv_location_upsert', p).then(r => r.id)
  const L = {
    s1: await loc(U.admin, { country: 'KSA', site: 'S1', location_type: 'warehouse', code: 'WH1' }),
    s2: await loc(U.admin, { country: 'KSA', site: 'S2', location_type: 'warehouse', code: 'WH2' }),
    other: await loc(U.adminB, { country: 'KSA', site: 'S1', location_type: 'warehouse', code: 'WHB' }),
  }
  L.uae = id(700)
  await db.exec(`insert into inventory_locations(id, organisation_id, country, site, location_type, code)
    values ('${L.uae}', '${ORG_A}', 'UAE', 'S1', 'warehouse', 'WHU')`)
  // the preparer is limited to KSA, site S1
  await db.exec(`update profiles set sites = '{S1}' where id = '${U.counter}'`)
  const created = await call(db, U.counter, 'inv_opening_batch_create', { country: 'KSA', site: 'S1', reference: 'OB-MAP-1',
    source: 'import', lines: [{ item_code: 'UNKNOWN', location_code: 'NOWHERE', qty: 3 }] })
  const line = await one(db, 'select * from opening_balance_lines where batch_id = $1', [created.batch_id])
  // Like the web: the change names the version the line has now (absent before the migration).
  const map = async (p, user = U.counter) => {
    const { r } = await one(db, `select to_jsonb(l)->'map_revision' as r from opening_balance_lines l where id = $1`, [line.id])
    return call(db, user, 'inv_opening_line_map', { line_id: line.id, ...(r == null ? {} : { expected_revision: r }), ...p })
  }
  const read = () => one(db, 'select item_id, location_id, mapping_status from opening_balance_lines where id = $1', [line.id])
  return { db, L, line, map, read, batch: created.batch_id }
}

const refused = re => e => e?.code === '42501' && re.test(e.message)
const NO_ITEM = refused(/Item not found in your company/)
const NO_LOC = refused(/Location not found in your company/)
const OUT = refused(/outside your country or site scope/)

test('BEFORE the fix: another company\'s item and location are stored on the line (reproduction)', async () => {
  const { db, L, map, read } = await setup({ fixed: false })
  try {
    await map({ mapping_status: 'mapped', item_id: B_ITEM, location_id: L.other })
    assert.deepEqual(await read(), { item_id: B_ITEM, location_id: L.other, mapping_status: 'mapped' })
    assert.equal((await q(db, WRONG_LINES)).length, 1)
  } finally { await db.close() }
})

test('another company\'s item or location is refused in every status and nothing changes', async () => {
  const { db, L, map, read } = await setup()
  try {
    const before = await read()
    assert.equal(before.mapping_status, 'needs_review')
    for (const mapping_status of ['mapped', 'needs_review', 'excluded']) {
      await assert.rejects(map({ mapping_status, item_id: B_ITEM, location_id: L.s1 }), NO_ITEM)
      await assert.rejects(map({ mapping_status, item_id: BRAKE, location_id: L.other }), NO_LOC)
    }
    await assert.rejects(map({ mapping_status: 'needs_review', item_id: B_ITEM }), NO_ITEM)
    await assert.rejects(map({ mapping_status: 'needs_review', location_id: L.other }), NO_LOC)
    // an id that does not exist at all
    await assert.rejects(map({ mapping_status: 'needs_review', item_id: id(999) }), NO_ITEM)
    await assert.rejects(map({ mapping_status: 'needs_review', location_id: id(999) }), NO_LOC)
    assert.deepEqual(await read(), before)
    assert.deepEqual(await q(db, WRONG_LINES), [])
    const stored = await one(db, `select count(*)::int c from inventory_rpc_requests where fn = 'inv_opening_line_map'`)
    assert.equal(stored.c, 0)
  } finally { await db.close() }
})

test('a location outside the preparer\'s site or country is refused', async () => {
  const { db, L, map, read } = await setup()
  try {
    const before = await read()
    await assert.rejects(map({ mapping_status: 'mapped', item_id: BRAKE, location_id: L.s2 }), OUT)
    await assert.rejects(map({ mapping_status: 'mapped', item_id: UAE_ITEM, location_id: L.uae }), OUT)
    await assert.rejects(map({ mapping_status: 'needs_review', location_id: L.s2 }), OUT)
    assert.deepEqual(await read(), before)
  } finally { await db.close() }
})

test('the company\'s own item and an in-scope location still map; then the batch can be submitted', async () => {
  const { db, L, map, read, batch } = await setup()
  try {
    await map({ mapping_status: 'needs_review', item_id: BRAKE })
    await map({ mapping_status: 'mapped', location_id: L.s1 })
    assert.deepEqual(await read(), { item_id: BRAKE, location_id: L.s1, mapping_status: 'mapped' })
    // keeping the stored ids (none sent) stays allowed, also after the scope narrows elsewhere
    await db.exec(`update profiles set sites = '{S2}' where id = '${U.counter}'`)
    await map({ mapping_status: 'mapped' })
    await call(db, U.counter, 'inv_opening_batch_submit', { batch_id: batch })
    assert.equal((await one(db, 'select status from opening_balance_batches where id = $1', [batch])).status, 'submitted')
  } finally { await db.close() }
})

test('a line already holding a wrong id cannot be saved as mapped, but can be excluded or re-mapped', async () => {
  const { db, L, line, map, read } = await setup({ fixed: false })
  try {
    await map({ mapping_status: 'needs_review', item_id: B_ITEM, location_id: L.other })
    await db.exec(UP)
    await assert.rejects(map({ mapping_status: 'mapped' }), NO_ITEM)
    await assert.rejects(map({ mapping_status: 'mapped', item_id: BRAKE }), NO_LOC)
    await map({ mapping_status: 'excluded' })
    assert.equal((await read()).mapping_status, 'excluded')
    assert.equal((await q(db, WRONG_LINES))[0].line_id, line.id)
    await map({ mapping_status: 'mapped', item_id: BRAKE, location_id: L.s1 })
    assert.deepEqual(await q(db, WRONG_LINES), [])
  } finally { await db.close() }
})

test('a change made against an older version of the line is refused under any request reference', async () => {
  const { db, L, line, map, read } = await setup()
  const rev = async () => (await one(db, 'select map_revision as r from opening_balance_lines where id = $1', [line.id])).r
  const mapped = { mapping_status: 'mapped', item_id: BRAKE, location_id: L.s1 }
  // chosen first, against version 0, and still on its way
  const earlier = { mapping_status: 'excluded', expected_revision: 0, idempotency_key: 'earlier-request' }
  const later = { ...mapped, expected_revision: 0, idempotency_key: 'later-request' }
  try {
    assert.equal(await rev(), 0)
    await map(later)
    assert.equal(await rev(), 1)
    await assert.rejects(map(earlier), code('PT409'))
    assert.deepEqual(await read(), { item_id: BRAKE, location_id: L.s1, mapping_status: 'mapped' })
    // a retry of the saved request is answered, writes nothing and moves no number
    assert.equal((await map(later)).replayed, true)
    assert.equal(await rev(), 1)
    // changed and changed back: the values match version 0 again, the old request is still refused
    await map({ mapping_status: 'needs_review' })
    await map(mapped)
    assert.equal(await rev(), 3)
    await assert.rejects(map(earlier), code('PT409'))
    await assert.rejects(map({ ...earlier, expected_revision: 2, idempotency_key: 'another' }), code('PT409'))
    await assert.rejects(map({ ...earlier, expected_revision: 4, idempotency_key: 'ahead' }), code('PT409'))
    // a caller that names no version (an older client) is refused, whatever its reference
    for (const expected_revision of [undefined, null, '']) {
      await assert.rejects(map({ mapping_status: 'excluded', expected_revision }), e => e?.code === '22023' && /Reload this page/.test(e.message))
    }
    assert.deepEqual(await read(), { item_id: BRAKE, location_id: L.s1, mapping_status: 'mapped' })
    assert.equal(await rev(), 3)
    // refused requests are not recorded, so the same reference can be used for a current change
    await map({ ...earlier, expected_revision: 3 })
    assert.deepEqual([(await read()).mapping_status, await rev()], ['excluded', 4])
    // a refused change moves no number
    await assert.rejects(map({ mapping_status: 'mapped', item_id: B_ITEM }), NO_ITEM)
    assert.equal(await rev(), 4)
  } finally { await db.close() }
})

test('the batch rules are unchanged: only the preparer, missing ids still refused', async () => {
  const { db, L, map } = await setup()
  try {
    await assert.rejects(map({ mapping_status: 'mapped', item_id: BRAKE, location_id: L.s1 }, U.keeper), code('42501'))
    await assert.rejects(map({ mapping_status: 'mapped', item_id: BRAKE }), code('22023'))
    await assert.rejects(map({ mapping_status: 'nonsense' }), code('22023'))
    await assert.rejects(map({ mapping_status: 'excluded' }, U.adminB), code('P0002'))
  } finally { await db.close() }
})

test('migration: stays closed to clients, safe to re-run, unexpected body aborts, rollback restores', async () => {
  const { db } = await setup({ fixed: false })
  const body = () => one(db, `select regexp_replace(prosrc, '\\s+', '', 'g') s, prosecdef, proconfig,
      has_function_privilege('authenticated', oid, 'EXECUTE') a, has_function_privilege('anon', oid, 'EXECUTE') n
    from pg_proc where oid = 'public._inv_opening_line_map(uuid,jsonb)'::regprocedure`)
  try {
    const before = await body()
    await db.exec(UP)
    await db.exec(UP)
    const after = await body()
    assert.notEqual(after.s, before.s)
    assert.equal(after.prosecdef, true); assert.match(String(after.proconfig), /search_path=public, pg_temp/)
    assert.deepEqual([after.a, after.n], [false, false])
    const pub = await one(db, `select has_function_privilege('authenticated', 'public.inv_opening_line_map(jsonb)', 'EXECUTE') a,
      has_function_privilege('anon', 'public.inv_opening_line_map(jsonb)', 'EXECUTE') n`)
    assert.deepEqual([pub.a, pub.n], [true, false])
    assert.deepEqual(await one(db, VERIFY), { company_check: true, version_check: true, inner_open: false,
      rpc_open: true, readable: true, col: 'integer NO 0' })
    await db.exec(DOWN)
    const restored = await body()
    assert.equal(restored.s, before.s); assert.deepEqual([restored.a, restored.n], [false, false])
    // the column stays, and applying again after a rollback works
    assert.equal((await one(db, 'select count(*)::int c from opening_balance_lines where map_revision = 0')).c, 1)
    await db.exec(UP)
    assert.equal((await body()).s, after.s)
    await db.exec(DOWN)
    await db.exec(`create or replace function public._inv_opening_line_map(p_line uuid, p jsonb) returns void
      language plpgsql security definer set search_path = public, pg_temp as $f$ begin return; end $f$`)
    await assert.rejects(db.exec(UP), /not the expected body/)
    await db.exec('rollback')
    assert.equal((await body()).s, 'beginreturn;end')
    // a column of that name with another definition also stops it, changing nothing
    await db.exec(DOWN)
    await db.exec(`alter table opening_balance_lines alter column map_revision drop default`)
    await assert.rejects(db.exec(UP), /another definition/)
    await db.exec('rollback')
    assert.equal((await body()).s, before.s)
  } finally { await db.close() }
})
