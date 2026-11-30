// inv_opening_line_map must only accept the company's own item and location, and
// a location inside the caller's scope
// (supabase/migrations/20261130190000_inv_opening_line_map_company_check.sql,
// authored, not applied). PGlite over the live-shaped inventory harness.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { buildDb, call, rpc, q, one, id, U, ORG_A, ORG_B, code } from './inventory_harness.test.mjs'

const NAME = '20261130190000_inv_opening_line_map_company_check'
const UP = readFileSync(new URL(`../migrations/${NAME}.sql`, import.meta.url), 'utf8')
const DOWN = readFileSync(new URL(`../rollbacks/${NAME}_ROLLBACK.sql`, import.meta.url), 'utf8')
// The read-only check exactly as written in the migration header.
const headerSql = name => UP.split(`-- >>> ${name}`)[1].split(`-- <<< ${name}`)[0]
  .split('\n').map(l => l.replace(/^--/, '')).join('\n')
const WRONG_LINES = headerSql('wrong line check')
const VERIFY = headerSql('verify check')

const BRAKE = id(104); const UAE_ITEM = id(102); const B_ITEM = id(103)
const PI = readFileSync(new URL('../migrations/20261122100000_inv_physical_inventory_master.sql', import.meta.url), 'utf8')
// A change of the active company, as another tab or an administrator would make it.
const setCompany = (db, user, org) => db.exec(`update profiles set organisation_id = '${org}', org_id = '${org}' where id = '${user}'`)
const batches = db => q(db, 'select organisation_id, reference from opening_balance_batches order by reference')
const saved = db => q(db, `select organisation_id from inventory_rpc_requests where fn = 'inv_opening_batch_create'`)
const CHANGED = e => e?.code === 'PT409' && /company changed/.test(e.message)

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
    source: 'import', expected_organisation_id: ORG_A, lines: [{ item_code: 'UNKNOWN', location_code: 'NOWHERE', qty: 3 }] })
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

const upload = (extra = {}) => ({ country: 'KSA', site: 'S1', reference: 'OB-CO-1', source: 'import', idempotency_key: 'upload-1',
  expected_organisation_id: ORG_A, lines: [{ item_code: 'BRK-07', location_code: 'WH1', qty: 2 }], ...extra })

test('an upload is written only to the company it was prepared for', async () => {
  const db = await buildDb()
  const create = (p, user = U.admin) => call(db, user, 'inv_opening_batch_create', p)
  try {
    await db.exec(UP)
    // the company changes after the browser checked it and before the request runs
    await setCompany(db, U.admin, ORG_B)
    await assert.rejects(create(upload()), CHANGED)
    assert.deepEqual([await batches(db), await saved(db)], [[], []])
    // a caller that names no company (an older web build) is refused
    for (const expected_organisation_id of [undefined, null, '', '  ']) {
      await assert.rejects(create(upload({ expected_organisation_id })), e => e?.code === '22023' && /Reload this page/.test(e.message))
    }
    await assert.rejects(create(upload({ expected_organisation_id: 'not-a-company' })), CHANGED)
    assert.deepEqual(await batches(db), [])
    await setCompany(db, U.admin, ORG_A)
    const first = await create(upload({ expected_organisation_id: ORG_A.toUpperCase() }))
    // saved, answer lost: sent again after a switch it cannot create a second batch there
    await setCompany(db, U.admin, ORG_B)
    await assert.rejects(create(upload({ expected_organisation_id: ORG_A.toUpperCase() })), CHANGED)
    await setCompany(db, U.admin, ORG_A)
    const again = await create(upload({ expected_organisation_id: ORG_A.toUpperCase() }))
    assert.deepEqual([again.batch_id, again.replayed], [first.batch_id, true])
    assert.deepEqual(await batches(db), [{ organisation_id: ORG_A, reference: 'OB-CO-1' }])
    assert.deepEqual(await saved(db), [{ organisation_id: ORG_A }])
  } finally { await db.close() }
})

test('a request saved before the check existed is not answered as a success for the wrong company', async () => {
  const db = await buildDb()
  const create = p => call(db, U.admin, 'inv_opening_batch_create', p)
  const elsewhere = e => e?.code === 'PT409' && /saved under another company/.test(e.message)
  try {
    // the new web build before the migration: the old function ignores the company it names
    await setCompany(db, U.admin, ORG_B)
    const old = await create(upload({ lines: [] }))
    await setCompany(db, U.admin, ORG_A)
    const matching = await create(upload({ lines: [], idempotency_key: 'upload-2', reference: 'OB-CO-2' }))
    await db.exec(UP)
    await setCompany(db, U.admin, ORG_B)
    await assert.rejects(create(upload({ lines: [] })), CHANGED)
    // a saved request whose batch is another company's, as a change during the old function could leave it
    await db.exec(`update opening_balance_batches set organisation_id = '${ORG_B}' where id = '${matching.batch_id}'`)
    await setCompany(db, U.admin, ORG_A)
    await assert.rejects(create(upload({ lines: [], idempotency_key: 'upload-2', reference: 'OB-CO-2' })), elsewhere)
    assert.equal((await batches(db)).length, 2)
    assert.ok(old.batch_id)
  } finally { await db.close() }
})

test('a company change while the upload is being saved undoes all of it', async () => {
  const db = await buildDb()
  const create = p => call(db, U.admin, 'inv_opening_batch_create', p)
  // Stand-ins for a change committed between two statements of the running function.
  const during = body => db.exec(`create or replace function public.t_switch() returns trigger language plpgsql security definer
    set search_path = public as $t$ begin ${body} return new; end $t$`)
  const flip = `update profiles set organisation_id = '${ORG_B}', org_id = '${ORG_B}' where id = '${U.admin}';`
  const nothing = async () => {
    assert.deepEqual([await batches(db), await saved(db)], [[], []])
    assert.equal((await one(db, `select organisation_id from profiles where id = '${U.admin}'`)).organisation_id, ORG_A)
    assert.equal((await one(db, 'select count(*)::int c from opening_balance_lines')).c, 0)
  }
  try {
    await db.exec(UP)
    // after the batch row, before the saved request: with lines and with none
    await during(flip)
    await db.exec('create trigger t_switch after insert on opening_balance_batches for each row execute function public.t_switch()')
    await assert.rejects(create(upload()), e => ['P0002', 'PT409', '42501'].includes(e?.code))
    await nothing()
    await assert.rejects(create(upload({ lines: [] })), e => e?.code === 'PT409' && /while this upload was being saved/.test(e.message))
    await nothing()
    // between the company check and the batch insert: the row itself lands elsewhere
    await db.exec('drop trigger t_switch on opening_balance_batches')
    await during(`new.organisation_id := '${ORG_B}';`)
    await db.exec('create trigger t_switch before insert on opening_balance_batches for each row execute function public.t_switch()')
    await assert.rejects(create(upload({ lines: [] })), e => e?.code === 'PT409')
    await nothing()
  } finally { await db.close() }
})

test('after a company change the other opening balance writes refuse and change nothing', async () => {
  const { db, L, map, read, batch } = await setup()
  const status = async () => (await one(db, 'select status from opening_balance_batches where id = $1', [batch])).status
  try {
    await map({ mapping_status: 'mapped', item_id: BRAKE, location_id: L.s1 })
    const before = await read()
    await setCompany(db, U.counter, ORG_B)
    await assert.rejects(map({ mapping_status: 'excluded' }), code('P0002'))
    await assert.rejects(call(db, U.counter, 'inv_opening_batch_submit', { batch_id: batch }), code('P0002'))
    assert.deepEqual([await read(), await status()], [before, 'draft'])
    await setCompany(db, U.counter, ORG_A)
    await call(db, U.counter, 'inv_opening_batch_submit', { batch_id: batch })
    await setCompany(db, U.approver, ORG_B)
    for (const fn of ['inv_opening_batch_decide', 'inv_opening_batch_approve']) {
      for (const decision of ['approve', 'reject']) {
        await assert.rejects(call(db, U.approver, fn, { batch_id: batch, decision, note: 'n' }), e => ['P0002', '42501'].includes(e?.code))
      }
    }
    assert.equal(await status(), 'submitted')
    assert.equal((await one(db, 'select count(*)::int c from stock_movements where organisation_id = $1', [ORG_B])).c, 0)
    // the helpers that add lines stay closed to clients
    for (const helper of ['_inv_opening_batch_create(text,text,text,text)', '_inv_opening_batch_add_line(uuid,jsonb)', '_inv_opening_batch_seed_legacy(uuid)']) {
      assert.equal((await one(db, `select has_function_privilege('authenticated', 'public.${helper}', 'EXECUTE') a`)).a, false, helper)
    }
  } finally { await db.close() }
})

test('the physical inventory hand-off still prepares its batch, naming the session company', async () => {
  const db = await buildDb()
  try {
    await db.exec(PI)
    await db.exec(UP)
    await db.exec(UP) // a second run leaves the one changed line alone
    const def = (await one(db, `select pg_get_functiondef('public.inv_pi_to_opening_batch(jsonb)'::regprocedure) d`)).d
    assert.equal(def.split(`'expected_organisation_id', s.organisation_id`).length, 2)
    assert.equal((await one(db, VERIFY)).hand_off_names_company, true)
    const loc = (await call(db, U.admin, 'inv_location_upsert', { country: 'KSA', site: 'S1', location_type: 'warehouse', code: 'WH1' })).id
    const session = await call(db, U.keeper, 'inv_pi_session_start', { country: 'KSA', site: 'S1', location_id: loc })
    await rpc(db, U.keeper, 'inv_pi_capture', [JSON.stringify({ session_id: session.id, client_uuid: '00000000-0000-4000-8000-000000000001',
      kind: 'identified', item_id: BRAKE, quantity: 4 })])
    await call(db, U.keeper, 'inv_pi_session_close', { session_id: session.id })
    await setCompany(db, U.keeper, ORG_B)
    await assert.rejects(call(db, U.keeper, 'inv_pi_to_opening_batch', { session_id: session.id }), code('P0002'))
    await setCompany(db, U.keeper, ORG_A)
    const ob = await call(db, U.keeper, 'inv_pi_to_opening_batch', { session_id: session.id })
    assert.equal(ob.lines, 1)
    assert.equal((await one(db, 'select organisation_id from opening_balance_batches where id = $1', [ob.id])).organisation_id, ORG_A)
    // rollback restores the hand-off, and it works with the earlier upload function
    await db.exec(DOWN)
    const back = (await one(db, `select pg_get_functiondef('public.inv_pi_to_opening_batch(jsonb)'::regprocedure) d`)).d
    assert.equal(back.includes('expected_organisation_id'), false)
    await db.exec(UP)
    assert.equal((await one(db, VERIFY)).hand_off_names_company, true)
    // an unexpected hand-off body stops the migration, changing nothing
    await db.exec(DOWN)
    await db.exec(`create or replace function public.inv_pi_to_opening_batch(p_payload jsonb) returns jsonb
      language plpgsql security definer set search_path = public, pg_temp as $f$ begin return null; end $f$`)
    await assert.rejects(db.exec(UP), /does not hold the expected create call/)
    await db.exec('rollback')
    const check = await one(db, VERIFY)
    assert.deepEqual([check.company_check, check.upload_check], [false, false])
  } finally { await db.close() }
})

test('web entry points: write with the checks, refuse after the rollback and work again once re-applied', async () => {
  const { db } = await setup({ fixed: false })
  const create = (reference, key) => call(db, U.admin, 'inv_opening_batch_create_checked', { idempotency_key: key,
    expected_organisation_id: ORG_A, country: 'KSA', site: 'S1', reference, source: 'manual',
    lines: [{ item_code: 'X', location_code: 'Y', qty: 1 }] })
  const refs = async () => (await batches(db)).map(b => b.reference).filter(r => r.startsWith('OB-WEB'))
  try {
    await assert.rejects(create('OB-WEB-0', 'web-0'), e => e.code === '42883')
    await db.exec(UP)
    await create('OB-WEB-1', 'web-1')
    await assert.rejects(call(db, U.admin, 'inv_opening_batch_create_checked', { idempotency_key: 'web-x', country: 'KSA',
      reference: 'OB-WEB-X', source: 'manual' }), e => e.code === '22023')
    await db.exec(DOWN)
    for (const fn of ['inv_opening_batch_create_checked', 'inv_opening_line_map_checked']) {
      await assert.rejects(call(db, U.admin, fn, { idempotency_key: 'web-2', expected_organisation_id: ORG_A }),
        e => e.code === '42883' && /Nothing was saved/.test(e.message))
    }
    await assert.rejects(create('OB-WEB-2', 'web-3'), e => e.code === '42883')
    assert.deepEqual(await refs(), ['OB-WEB-1'])
    await db.exec(UP)
    await create('OB-WEB-3', 'web-4')
    assert.deepEqual(await refs(), ['OB-WEB-1', 'OB-WEB-3'])
    // someone else's function under one of those names stops the migration
    await db.exec(`create or replace function public.inv_opening_line_map_checked(p_payload jsonb) returns jsonb
      language sql as $f$ select p_payload $f$`)
    await assert.rejects(db.exec(UP), /web entry point name already exists/)
    await db.exec('rollback')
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
      rpc_open: true, readable: true, col: 'integer NO 0', upload_check: true, upload_grants: true, hand_off_names_company: true, web_entries: true })
    const uploader = () => one(db, `select regexp_replace(prosrc, '\\s+', '', 'g') s,
        has_function_privilege('authenticated', oid, 'EXECUTE') a, has_function_privilege('anon', oid, 'EXECUTE') n
      from pg_proc where oid = 'public.inv_opening_batch_create(jsonb)'::regprocedure`)
    const uploadAfter = await uploader()
    await db.exec(DOWN)
    const uploadBefore = await uploader()
    assert.notEqual(uploadBefore.s, uploadAfter.s)
    assert.deepEqual([uploadBefore.a, uploadBefore.n], [true, false])
    // an unexpected upload function stops the migration, changing nothing
    await db.exec(`create or replace function public.inv_opening_batch_create(p_payload jsonb) returns jsonb
      language plpgsql security definer set search_path = public, pg_temp as $f$ begin return null; end $f$`)
    await assert.rejects(db.exec(UP), /inv_opening_batch_create is not the expected body/)
    await db.exec('rollback')
    assert.equal((await body()).s, before.s)
    await db.exec(DOWN)
    assert.equal((await uploader()).s, uploadBefore.s)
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
