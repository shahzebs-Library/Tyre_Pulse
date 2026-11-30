// inv_transfer_return_remaining fix
// (supabase/migrations/20261122110000_inv_transfer_return_remaining_fix.sql, applied 2026-11-21).
// Before the fix a call without `lines` (or with []) flipped an in_transit transfer to
// partially_received while no stock moved. PGlite over the live-shaped inventory harness.
import { test } from 'node:test'
import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { buildDb, rpc, call, q, one, id, U, code } from './inventory_harness.test.mjs'

const PENDING = f => readFileSync(new URL(`../${f.endsWith('_ROLLBACK.sql') ? 'rollbacks' : 'migrations'}/${f}`, import.meta.url), 'utf8')
const UP = PENDING('20261122110000_inv_transfer_return_remaining_fix.sql')
const DOWN = PENDING('20261122110000_inv_transfer_return_remaining_fix_ROLLBACK.sql')
// Request-level replay on receive (20261130180000, authored, not applied).
const REPLAY_UP = PENDING('20261130180000_inv_transfer_move_replay.sql')
const REPLAY_DOWN = PENDING('20261130180000_inv_transfer_move_replay_ROLLBACK.sql')
// The read-only over-count query exactly as written in the migration header.
const OVER_COUNT = REPLAY_UP.split('-- >>> over-count check')[1].split('-- <<< over-count check')[0]
  .split('\n').map(l => l.replace(/^--/, '')).join('\n')
const rcv = (db, user, payload) => rpc(db, user, 'inv_transfer_receive', [j(payload)])
const FILTER = id(100); const BRAKE = id(104)
const j = JSON.stringify
const ret = (db, payload) => rpc(db, U.keeper, 'inv_transfer_return_remaining', [j(payload)])

async function setup ({ fixed = true, replay = fixed } = {}) {
  const db = await buildDb()
  if (fixed) await db.exec(UP)
  if (replay) await db.exec(REPLAY_UP)
  const loc = p => call(db, U.admin, 'inv_location_upsert', p).then(r => r.id)
  const L = {
    s1: await loc({ country: 'KSA', site: 'S1', location_type: 'warehouse', code: 'WH1' }),
    s2: await loc({ country: 'KSA', site: 'S2', location_type: 'warehouse', code: 'WH2' }),
  }
  const post = p => rpc(db, U.keeper, 'inv_post_movement', [j(p)])
  const f = await post({ idempotency_key: 'r-f', item_id: FILTER, location_id: L.s1, movement_type: 'receipt', qty_change: 10, unit_cost: 4 })
  const b = await post({ idempotency_key: 'r-b', item_id: BRAKE, location_id: L.s1, movement_type: 'receipt', qty_change: 5, unit_cost: 20 })
  let n = 0
  const dispatch = async (qf = 6, qb = 3) => {
    const d = await rpc(db, U.keeper, 'inv_transfer_dispatch', [j({ idempotency_key: `d-${++n}`, from_location_id: L.s1, to_location_id: L.s2,
      lines: [{ scanned_code: `TP:STK:${f.stock_id}`, qty: qf }, { scanned_code: `TP:STK:${b.stock_id}`, qty: qb }] })])
    // dispatch does not promise line order, so lines[0] is always the filter line
    const lines = await q(db, `select * from stock_transfer_lines where transfer_id = $1
      order by (item_id = '${FILTER}') desc`, [d.transfer_id])
    return { id: d.transfer_id, lines }
  }
  const totals = item => one(db, `select sum(qty_on_hand)::numeric qty, sum(valued_value)::numeric v, sum(qty_reserved)::numeric r
    from stock_records where item_id = $1`, [item]).then(r => ({ qty: Number(r.qty), v: Number(r.v), r: Number(r.r) }))
  const qtyAt = sid => one(db, 'select qty_on_hand, qty_reserved from stock_records where id = $1', [sid])
    .then(r => ({ qty: Number(r.qty_on_hand), res: Number(r.qty_reserved) }))
  const transfer = tid => one(db, 'select status, cancel_reason from stock_transfers where id = $1', [tid])
  const ledger = tid => q(db, `select movement_type, qty_change::numeric q, stock_id from stock_movements
    where source_doc_type = 'stock_transfer' and source_doc_id = $1 order by created_at, id`, [tid])
  return { db, L, f, b, dispatch, totals, qtyAt, transfer, ledger }
}

test('BEFORE the fix: no lines marks the transfer partly received and moves nothing (reproduction)', async () => {
  const { db, f, dispatch, qtyAt, transfer } = await setup({ fixed: false })
  try {
    const t = await dispatch()
    const r = await ret(db, { idempotency_key: 'bug-1', transfer_id: t.id, reason: 'not needed' })
    assert.equal(r.status, 'partially_received')
    assert.equal((await transfer(t.id)).status, 'partially_received')
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 6) // still in transit
    assert.equal((await qtyAt(f.stock_id)).qty, 4)
  } finally { await db.close() }
})

test('absent lines: every remaining quantity returns to source, ledger written, stock conserved', async () => {
  const { db, f, b, dispatch, totals, qtyAt, transfer, ledger } = await setup()
  try {
    const before = { f: await totals(FILTER), b: await totals(BRAKE) }
    const t = await dispatch()
    const r = await ret(db, { idempotency_key: 'all-1', transfer_id: t.id, reason: 'cancelled job' })
    assert.equal(r.status, 'cancelled'); assert.equal(r.returned_lines, 2); assert.equal(Number(r.returned_qty), 9)
    assert.equal((await transfer(t.id)).cancel_reason, 'cancelled job')
    for (const ln of t.lines) assert.equal((await qtyAt(ln.transit_stock_id)).qty, 0)
    assert.equal((await qtyAt(f.stock_id)).qty, 10); assert.equal((await qtyAt(b.stock_id)).qty, 5)
    const lines = await q(db, `select qty_returned::numeric r, qty_received::numeric x from stock_transfer_lines where transfer_id = $1 order by (item_id = '${FILTER}') desc`, [t.id])
    assert.deepEqual(lines.map(l => [Number(l.r), Number(l.x)]), [[6, 0], [3, 0]])
    // ledger: dispatch (out source, in transit) + return (out transit, in source), signs mirror
    const lg = await ledger(t.id)
    const ret1 = lg.filter(m => m.stock_id === t.lines[0].transit_stock_id).map(m => [m.movement_type, Number(m.q)])
    assert.deepEqual(ret1, [['transfer_in', 6], ['transfer_out', -6]])
    const src = lg.filter(m => m.stock_id === f.stock_id).map(m => [m.movement_type, Number(m.q)])
    assert.deepEqual(src, [['transfer_out', -6], ['transfer_in', 6]])
    assert.equal(lg.reduce((s, m) => s + Number(m.q), 0), 0)
    assert.deepEqual(await totals(FILTER), before.f); assert.deepEqual(await totals(BRAKE), before.b)
  } finally { await db.close() }
})

test('partial receipt, then empty lines returns only what is still in transit', async () => {
  const { db, f, dispatch, totals, qtyAt, transfer } = await setup()
  try {
    const before = await totals(FILTER)
    const t = await dispatch()
    const rc = await rpc(db, U.site2Only, 'inv_transfer_receive', [j({ idempotency_key: 'rcv-1', transfer_id: t.id,
      lines: [{ line_id: t.lines[0].id, received_qty: 4 }] })])
    assert.equal(rc.status, 'partially_received')
    const r = await ret(db, { idempotency_key: 'rest-1', transfer_id: t.id, reason: 'short', lines: [] })
    assert.equal(r.status, 'completed'); assert.equal(Number(r.returned_qty), 5) // 2 filters + 3 brakes
    assert.equal((await transfer(t.id)).status, 'completed')
    assert.equal((await qtyAt(f.stock_id)).qty, 6) // 10 - 6 dispatched + 2 returned
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 0)
    assert.deepEqual(await totals(FILTER), before)
  } finally { await db.close() }
})

test('explicit lines still return only the chosen quantity', async () => {
  const { db, f, dispatch, qtyAt } = await setup()
  try {
    const t = await dispatch()
    const r = await ret(db, { idempotency_key: 'one-1', transfer_id: t.id, reason: 'one back', lines: [{ line_id: t.lines[0].id, qty: 2 }] })
    assert.equal(r.status, 'partially_received')
    assert.equal((await qtyAt(f.stock_id)).qty, 6); assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 4)
    await assert.rejects(ret(db, { idempotency_key: 'one-2', transfer_id: t.id, reason: 'x', lines: [{ line_id: t.lines[0].id, qty: 5 }] }), code('22023'))
  } finally { await db.close() }
})

test('replay: same key + payload moves nothing twice; same key + other payload is refused', async () => {
  const { db, f, dispatch, totals, qtyAt, ledger } = await setup()
  try {
    const t = await dispatch()
    const p = { idempotency_key: 'rep-1', transfer_id: t.id, reason: 'back' }
    const first = await ret(db, p)
    const n = (await ledger(t.id)).length
    const again = await ret(db, p)
    assert.equal(again.replayed, true); assert.equal(again.status, first.status)
    assert.equal((await ledger(t.id)).length, n)
    assert.equal((await qtyAt(f.stock_id)).qty, 10)
    await assert.rejects(ret(db, { ...p, reason: 'different' }), code('23505'))
    assert.equal((await totals(FILTER)).qty, 10)
  } finally { await db.close() }
})

test('refusals change nothing: completed transfer, non-array lines, receive with no lines', async () => {
  const { db, dispatch, transfer, ledger } = await setup()
  try {
    const t = await dispatch()
    const n = (await ledger(t.id)).length
    await assert.rejects(ret(db, { idempotency_key: 'bad-1', transfer_id: t.id, reason: 'x', lines: { line_id: t.lines[0].id } }), code('22023'))
    await assert.rejects(rpc(db, U.site2Only, 'inv_transfer_receive', [j({ idempotency_key: 'rcv-0', transfer_id: t.id, lines: [] })]), code('22023'))
    await assert.rejects(rpc(db, U.site2Only, 'inv_transfer_receive', [j({ idempotency_key: 'rcv-00', transfer_id: t.id })]), code('22023'))
    await assert.rejects(ret(db, { idempotency_key: 'bad-2', transfer_id: t.id, lines: [] }), code('22023')) // no reason
    assert.deepEqual(await transfer(t.id), { status: 'in_transit', cancel_reason: null })
    assert.equal((await ledger(t.id)).length, n)
    await ret(db, { idempotency_key: 'ok-1', transfer_id: t.id, reason: 'done' })
    await assert.rejects(ret(db, { idempotency_key: 'ok-2', transfer_id: t.id, reason: 'again' }), code('22023'))
    assert.equal((await transfer(t.id)).status, 'cancelled')
    // a refused call leaves no idempotency record, so the key can be reused correctly
    const rr = await one(db, `select count(*)::int c from inventory_rpc_requests where idempotency_key in ('bad-1','bad-2','ok-2')`)
    assert.equal(rr.c, 0)
  } finally { await db.close() }
})

test('reservations on the in-transit balance are released by the shortfall, ledgered', async () => {
  const { db, f, dispatch, totals, qtyAt } = await setup()
  try {
    const t = await dispatch()
    const transitId = t.lines[0].transit_stock_id
    const res = await rpc(db, U.keeper, 'inv_reserve', [j({ idempotency_key: 'res-t', stock_id: transitId, qty: 2 })])
    assert.equal((await qtyAt(transitId)).res, 2)
    const r = await ret(db, { idempotency_key: 'resret-1', transfer_id: t.id, reason: 'back' })
    assert.equal(r.status, 'cancelled'); assert.equal(Number(r.reservations_released_qty), 2)
    assert.deepEqual(await qtyAt(transitId), { qty: 0, res: 0 })
    const sr = await one(db, 'select status, qty_released::numeric r from stock_reservations where id = $1', [res.id])
    assert.equal(sr.status, 'released'); assert.equal(Number(sr.r), 2)
    const rel = await q(db, `select reserved_change::numeric rc from stock_movements where movement_type = 'release' and stock_id = $1`, [transitId])
    assert.deepEqual(rel.map(x => Number(x.rc)), [-2])
    assert.equal((await qtyAt(f.stock_id)).qty, 10)
    assert.deepEqual(await totals(FILTER), { qty: 10, v: 40, r: 0 })
  } finally { await db.close() }
})

test('a reservation that does not block the return is left alone', async () => {
  const { db, dispatch, qtyAt } = await setup()
  try {
    const t = await dispatch(6, 3)
    const transitId = t.lines[0].transit_stock_id
    await rpc(db, U.keeper, 'inv_reserve', [j({ idempotency_key: 'res-k', stock_id: transitId, qty: 2 })])
    const r = await ret(db, { idempotency_key: 'part-r', transfer_id: t.id, reason: 'part', lines: [{ line_id: t.lines[0].id, qty: 3 }] })
    assert.equal(Number(r.reservations_released_qty), 0)
    assert.deepEqual(await qtyAt(transitId), { qty: 3, res: 2 })
  } finally { await db.close() }
})

test('surface + rollback: helpers stay closed, rollback restores the live bodies', async () => {
  const { db } = await setup()
  try {
    const priv = await q(db, `select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public' and p.proname in ('_inv_transfer_move','_inv_transfer_return_remaining')
        and (has_function_privilege('authenticated', p.oid, 'EXECUTE') or has_function_privilege('anon', p.oid, 'EXECUTE'))`)
    assert.deepEqual(priv, [])
    const pub = await one(db, `select has_function_privilege('authenticated', 'public.inv_transfer_return_remaining(jsonb)', 'EXECUTE') ok`)
    assert.equal(pub.ok, true)
    const sec = await q(db, `select proname, prosecdef, proconfig from pg_proc where proname in ('_inv_transfer_move','_inv_transfer_return_remaining')`)
    for (const s of sec) { assert.equal(s.prosecdef, true); assert.match(String(s.proconfig), /search_path=public, pg_temp/) }
    await db.exec(DOWN)
    const body = await one(db, `select pg_get_functiondef('public._inv_transfer_move(jsonb,text)'::regprocedure) d`)
    assert.equal(body.d.includes('jsonb_array_length'), false)
    const body2 = await one(db, `select pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure) d`)
    assert.equal(body2.d.includes('_inv_req_begin'), false)
  } finally { await db.close() }
})

// ── Receive: a retried receipt cannot count twice (20261130180000) ──────────

const lineCounts = (db, tid) => q(db, `select qty_received::numeric x, qty_returned::numeric r from stock_transfer_lines
  where transfer_id = $1 order by (item_id = '${FILTER}') desc`, [tid])
  .then(rows => rows.map(l => [Number(l.x), Number(l.r)]))
const overRows = db => q(db, OVER_COUNT)
const requests = (db, key) => one(db, 'select count(*)::int c from inventory_rpc_requests where idempotency_key = $1', [key])
  .then(r => r.c)
const partial = (t, key, qty = 3) => ({ idempotency_key: key, transfer_id: t.id,
  lines: [{ line_id: t.lines[0].id, received_qty: qty }] })
const full = (t, key) => ({ idempotency_key: key, transfer_id: t.id,
  lines: t.lines.map(l => ({ line_id: l.id, received_qty: Number(l.qty_dispatched) })) })

test('BEFORE the replay fix: a retried partial receipt counts twice and a retried full receipt is refused (reproduction)', async () => {
  const { db, dispatch, qtyAt, transfer, ledger } = await setup({ replay: false })
  try {
    const t = await dispatch()
    const p = partial(t, 'old-1')
    await rcv(db, U.site2Only, p)
    const n = (await ledger(t.id)).length
    await rcv(db, U.site2Only, p)
    assert.equal((await ledger(t.id)).length, n) // no stock moved twice
    assert.deepEqual((await lineCounts(db, t.id))[0], [6, 0]) // but 3 is counted as 6
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 3) // 3 stranded in transit
    const over = await overRows(db)
    assert.deepEqual(over.map(o => [o.line_id, Number(o.received_over), Number(o.returned_over)]), [[t.lines[0].id, 3, 0]])
    const u = await dispatch(2, 1)
    const all = full(u, 'old-2')
    await rcv(db, U.site2Only, all)
    assert.equal((await transfer(u.id)).status, 'completed')
    await assert.rejects(rcv(db, U.site2Only, all), code('22023'))
  } finally { await db.close() }
})

test('retry of a partial receipt: replayed, nothing counted or moved again', async () => {
  const { db, dispatch, qtyAt, transfer, ledger, totals } = await setup()
  try {
    const t = await dispatch()
    const before = await totals(FILTER)
    const p = partial(t, 'new-1')
    const first = await rcv(db, U.site2Only, p)
    assert.equal(first.status, 'partially_received'); assert.equal(first.replayed, undefined)
    const n = (await ledger(t.id)).length
    for (let i = 0; i < 2; i += 1) {
      const again = await rcv(db, U.site2Only, p)
      assert.equal(again.replayed, true); assert.equal(again.status, first.status); assert.equal(again.transfer_id, t.id)
    }
    assert.deepEqual((await lineCounts(db, t.id))[0], [3, 0])
    assert.equal((await ledger(t.id)).length, n)
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 3)
    assert.equal((await transfer(t.id)).status, 'partially_received')
    assert.deepEqual(await totals(FILTER), before)
    assert.equal(await requests(db, 'new-1'), 1)
    assert.deepEqual(await overRows(db), [])
    // a second, separate receipt of the rest still works
    const rest = await rcv(db, U.site2Only, partial(t, 'new-1b'))
    assert.equal(rest.status, 'partially_received')
    assert.deepEqual((await lineCounts(db, t.id))[0], [6, 0])
  } finally { await db.close() }
})

test('retry of a full receipt answers as success instead of "nothing left in transit"', async () => {
  const { db, dispatch, transfer, ledger } = await setup()
  try {
    const t = await dispatch()
    const p = full(t, 'new-2')
    const first = await rcv(db, U.site2Only, p)
    assert.equal(first.status, 'completed')
    const n = (await ledger(t.id)).length
    const again = await rcv(db, U.site2Only, p)
    assert.equal(again.replayed, true); assert.equal(again.status, 'completed')
    assert.deepEqual(await lineCounts(db, t.id), [[6, 0], [3, 0]])
    assert.equal((await ledger(t.id)).length, n)
    assert.equal((await transfer(t.id)).status, 'completed')
    // a NEW key on the completed transfer is still refused
    await assert.rejects(rcv(db, U.site2Only, full(t, 'new-2b')), code('22023'))
  } finally { await db.close() }
})

test('the same key with a changed payload, or on a return, is refused and writes nothing', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    await rcv(db, U.site2Only, partial(t, 'new-3', 2))
    const n = (await ledger(t.id)).length
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'new-3', 4)), code('23505'))
    // an extra line under a used key: before the fix the first line was counted again
    await assert.rejects(rcv(db, U.site2Only, { idempotency_key: 'new-3', transfer_id: t.id,
      lines: [{ line_id: t.lines[0].id, received_qty: 2 }, { line_id: t.lines[1].id, received_qty: 1 }] }), code('23505'))
    await assert.rejects(ret(db, { idempotency_key: 'new-3', transfer_id: t.id, reason: 'x' }), code('23505'))
    assert.deepEqual(await lineCounts(db, t.id), [[2, 0], [0, 0]])
    assert.equal((await ledger(t.id)).length, n)
  } finally { await db.close() }
})

test('a refused receipt stores nothing; a replay still needs the permission and a key', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    const n = (await ledger(t.id)).length
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'new-4', 99)), code('22023'))
    assert.equal(await requests(db, 'new-4'), 0)
    assert.equal((await ledger(t.id)).length, n)
    await assert.rejects(rcv(db, U.site2Only, { transfer_id: t.id, lines: [{ line_id: t.lines[0].id, received_qty: 1 }] }), code('22023'))
    const ok = partial(t, 'new-4')
    await rcv(db, U.site2Only, ok) // the corrected receipt may reuse the refused key
    await assert.rejects(rcv(db, U.viewer, ok), code('42501'))
    assert.deepEqual((await lineCounts(db, t.id))[0], [3, 0])
  } finally { await db.close() }
})

test('a retried return is still replayed once, also after a partial receipt', async () => {
  const { db, f, dispatch, qtyAt, ledger } = await setup()
  try {
    const t = await dispatch()
    const p = partial(t, 'new-5', 4)
    await rcv(db, U.site2Only, p)
    const back = { idempotency_key: 'new-5-ret', transfer_id: t.id, reason: 'short' }
    const first = await ret(db, back)
    const n = (await ledger(t.id)).length
    assert.equal((await ret(db, back)).replayed, true)
    const late = await rcv(db, U.site2Only, p) // the receipt retried after the transfer closed
    assert.equal(late.replayed, true); assert.equal(late.status, 'partially_received')
    assert.equal(first.status, 'completed')
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[4, 2], [0, 3]])
    assert.equal((await qtyAt(f.stock_id)).qty, 6)
    // one stored request per call: the shared mover is not recorded a second time
    const c = await q(db, `select fn from inventory_rpc_requests where idempotency_key like 'new-5%' order by fn`)
    assert.deepEqual(c.map(x => x.fn), ['inv_transfer_receive', 'inv_transfer_return_remaining'])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

// ── Receipts posted before the apply (no stored request, ledger keys only) ──

// Receive with the old function, then apply the new file: the state live data is in.
async function postedBefore (send) {
  const s = await setup({ replay: false })
  const t = await s.dispatch()
  const sent = await send(s, t)
  await s.db.exec(REPLAY_UP)
  const snapshot = async () => ({ lines: await lineCounts(s.db, t.id), ledger: (await s.ledger(t.id)).length,
    transit: [await s.qtyAt(t.lines[0].transit_stock_id), await s.qtyAt(t.lines[1].transit_stock_id)],
    transfer: await s.transfer(t.id) })
  return { ...s, t, sent, snapshot }
}
const CHANGED = e => e?.code === '23505' && /already sent with different lines or quantities\. Nothing was received/.test(e.message)

test('pre-apply partial receipt: the first retry is recognised, never counted again', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'pre-1', 2)))
  try {
    const before = await snapshot()
    const p = partial(t, 'pre-1', 2)
    const again = await rcv(db, U.site2Only, p)
    assert.deepEqual(again, { transfer_id: t.id, status: 'partially_received', replayed: true })
    assert.equal(await requests(db, 'pre-1'), 0) // the ledger stays the only record of an old key
    assert.equal((await rcv(db, U.site2Only, p)).replayed, true)
    assert.deepEqual(await snapshot(), before)
    assert.deepEqual(await overRows(db), [])
    // a genuine second partial receipt of the same line and quantity, with its own key, is posted
    const second = await rcv(db, U.site2Only, partial(t, 'pre-1-second', 2))
    assert.equal(second.replayed, undefined)
    assert.deepEqual((await snapshot()).lines[0], [4, 0])
    assert.equal((await rcv(db, U.site2Only, p)).replayed, true)
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('pre-apply completed receipt: the retry answers as success', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, full(t, 'pre-2')))
  try {
    const before = await snapshot()
    const again = await rcv(db, U.site2Only, full(t, 'pre-2'))
    assert.deepEqual(again, { transfer_id: t.id, status: 'completed', replayed: true })
    // line order in the request does not matter, on any later retry
    const swapped = full(t, 'pre-2'); swapped.lines.reverse()
    assert.equal((await rcv(db, U.site2Only, swapped)).replayed, true)
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('pre-apply receipt: the same content in any accepted spelling is the same receipt', async () => {
  const variants = [
    l => l,
    l => [...l].reverse(),
    l => l.map(x => ({ line_id: x.line_id.toUpperCase(), received_qty: String(x.received_qty), condition: x.condition.toUpperCase() })),
    l => l.map(x => ({ line_id: x.line_id, qty: x.received_qty, condition: x.condition, remarks: 'typed later' })),
    l => l.map(x => x.condition === 'good' ? { line_id: x.line_id, received_qty: x.received_qty } : x),
  ]
  for (const [i, vary] of variants.entries()) {
    const lines = t => [{ line_id: t.lines[0].id, received_qty: 2, condition: 'damaged' },
      { line_id: t.lines[1].id, received_qty: 1, condition: 'good' }]
    const { db, t, snapshot } = await postedBefore(async ({ db }, t) =>
      rcv(db, U.site2Only, { idempotency_key: ' pre-3 ', transfer_id: t.id, lines: lines(t) }))
    try {
      const before = await snapshot()
      const r = await rcv(db, U.site2Only, { idempotency_key: 'pre-3', transfer_id: t.id, lines: vary(lines(t)) })
      assert.equal(r.replayed, true, `variant ${i}`)
      assert.deepEqual(await snapshot(), before, `variant ${i}`)
    } finally { await db.close() }
  }
})

test('pre-apply receipt: other content under the same key is refused and the original still replays', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'pre-4', 2)))
  try {
    const before = await snapshot()
    const a = { line_id: t.lines[0].id, received_qty: 2 }
    const b = { line_id: t.lines[1].id, received_qty: 1 }
    const send = lines => rcv(db, U.site2Only, { idempotency_key: 'pre-4', transfer_id: t.id, lines })
    await assert.rejects(send([{ ...a, received_qty: 3 }]), CHANGED)
    await assert.rejects(send([{ ...a, received_qty: 1 }]), CHANGED)
    await assert.rejects(send([{ ...a, condition: 'damaged' }]), CHANGED)
    await assert.rejects(send([a, b]), CHANGED) // an extra line: the old code counted the first one again
    await assert.rejects(send([b, { ...a, received_qty: 4 }]), CHANGED)
    await assert.rejects(send([]), CHANGED)
    assert.equal(await requests(db, 'pre-4'), 0)
    assert.deepEqual(await snapshot(), before)
    assert.equal((await send([a])).replayed, true)
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('pre-apply multi-line receipt: a retry with fewer lines is refused', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only,
    { idempotency_key: 'pre-5', transfer_id: t.id, lines: [{ line_id: t.lines[0].id, received_qty: 2 }, { line_id: t.lines[1].id, received_qty: 1 }] }))
  try {
    const before = await snapshot()
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'pre-5', 2)), CHANGED)
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('pre-apply key: another line under it is refused and cannot displace the genuine retry', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'pre-6', 2)))
  try {
    const before = await snapshot()
    const other = { idempotency_key: 'pre-6', transfer_id: t.id, lines: [{ line_id: t.lines[1].id, received_qty: 1 }] }
    await assert.rejects(rcv(db, U.site2Only, other), CHANGED)
    assert.equal(await requests(db, 'pre-6'), 0)
    assert.deepEqual(await snapshot(), before)
    assert.equal((await rcv(db, U.site2Only, partial(t, 'pre-6', 2))).replayed, true)
    // the other line is received with its own key, and the old retry still replays
    assert.equal((await rcv(db, U.site2Only, { ...other, idempotency_key: 'pre-6-b' })).replayed, undefined)
    assert.deepEqual((await snapshot()).lines, [[2, 0], [1, 0]])
    assert.equal((await rcv(db, U.site2Only, partial(t, 'pre-6', 2))).replayed, true)
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('pre-apply key: another transfer under it is refused and cannot displace the genuine retry', async () => {
  const { db, t, dispatch, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'pre-9', 2)))
  try {
    const u = await dispatch(2, 1)
    const before = await snapshot()
    await assert.rejects(rcv(db, U.site2Only, partial(u, 'pre-9', 2)), CHANGED)
    await assert.rejects(rcv(db, U.site2Only, full(u, 'pre-9')), CHANGED)
    assert.deepEqual(await lineCounts(db, u.id), [[0, 0], [0, 0]])
    assert.equal(await requests(db, 'pre-9'), 0)
    assert.equal((await rcv(db, U.site2Only, partial(t, 'pre-9', 2))).replayed, true)
    assert.deepEqual(await snapshot(), before)
    assert.equal((await rcv(db, U.site2Only, full(u, 'pre-9-new'))).status, 'completed')
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('pre-apply key used for two old receipts: neither retry nor their sum is answered', async () => {
  const first = t => ({ idempotency_key: 'pre-10', transfer_id: t.id, lines: [{ line_id: t.lines[0].id, received_qty: 2 }] })
  const second = t => ({ idempotency_key: 'pre-10', transfer_id: t.id, lines: [{ line_id: t.lines[1].id, received_qty: 1 }] })
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => {
    await rcv(db, U.site2Only, first(t))
    await rcv(db, U.site2Only, second(t))
  })
  try {
    const before = await snapshot()
    const sum = { ...first(t), lines: [...first(t).lines, ...second(t).lines] }
    for (const p of [first(t), second(t), sum]) await assert.rejects(rcv(db, U.site2Only, p), CHANGED)
    assert.deepEqual(await snapshot(), before)
    assert.equal(await requests(db, 'pre-10'), 0)
    await rcv(db, U.site2Only, partial(t, 'pre-10-new', 1))
    assert.deepEqual((await snapshot()).lines, [[3, 0], [1, 0]])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('pre-apply key that also posted on another transfer: neither side is answered', async () => {
  let u
  const { db, t, snapshot } = await postedBefore(async ({ db, dispatch }, t) => {
    await rcv(db, U.site2Only, partial(t, 'pre-11', 2))
    u = await dispatch(2, 1)
    await rcv(db, U.site2Only, full(u, 'pre-11'))
  })
  try {
    const before = await snapshot()
    const other = await lineCounts(db, u.id)
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'pre-11', 2)), CHANGED)
    await assert.rejects(rcv(db, U.site2Only, full(u, 'pre-11')), CHANGED)
    assert.deepEqual(await snapshot(), before)
    assert.deepEqual(await lineCounts(db, u.id), other)
    assert.equal(await requests(db, 'pre-11'), 0)
  } finally { await db.close() }
})

test('pre-apply key that also posted a dispatch leg is refused', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db, L, f }, t) => {
    await rcv(db, U.site2Only, partial(t, 'pre-12', 2))
    // the dispatch body itself, so no request row is stored for the key
    await db.query("select set_config('test.uid', $1, false)", [U.keeper])
    await db.query('select public._inv_transfer_dispatch($1)', [j({ idempotency_key: 'pre-12', from_location_id: L.s1,
      to_location_id: L.s2, lines: [{ scanned_code: `TP:STK:${f.stock_id}`, qty: 1 }] })])
  })
  try {
    const before = await snapshot()
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'pre-12', 2)), CHANGED)
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('pre-apply keys that only start alike are different keys', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => {
    await rcv(db, U.site2Only, partial(t, 'pre_1%', 2))
    await rcv(db, U.site2Only, partial(t, 'pre_1%:z', 1))
    await rcv(db, U.site2Only, partial(t, 'preX1more', 1))
  })
  try {
    const before = await snapshot()
    for (const [key, qty] of [['pre_1%', 2], ['pre_1%:z', 1], ['preX1more', 1]]) {
      assert.equal((await rcv(db, U.site2Only, partial(t, key, qty))).replayed, true, key)
    }
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('a key another kind of stock posting used is a used key for receive and return', async () => {
  const { db, f, dispatch, ledger, qtyAt } = await setup()
  try {
    const t = await dispatch()
    // the ledger posting itself, and postings that carry the key as a part of theirs
    for (const key of ['gen-1', 'put:gen-2:in', 'x:gen-3', 'gen-4:7']) {
      await rpc(db, U.keeper, 'inv_post_movement', [j({ idempotency_key: key, stock_id: f.stock_id, movement_type: 'receipt', qty_change: 1, unit_cost: 4 })])
    }
    const n = (await ledger(t.id)).length
    for (const key of ['gen-1', 'gen-2', 'gen-3', 'gen-4']) {
      await assert.rejects(rcv(db, U.site2Only, partial(t, key, 2)), CHANGED, key)
      await assert.rejects(ret(db, back(t, key)), CHANGED_RETURN, key)
      await assert.rejects(ret(db, back(t, key, [[0, 2]], { reason: '' })), CHANGED_RETURN, key)
      assert.equal(await requests(db, key), 0)
    }
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[0, 0], [0, 0]])
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 6)
    // keys that only look alike are unused
    for (const [i, key] of ['gen-', 'gen-1x', 'gen', 'en-3'].entries()) {
      assert.equal((await rcv(db, U.site2Only, partial(t, key, 1))).replayed, undefined, key)
      assert.deepEqual((await lineCounts(db, t.id))[0], [i + 1, 0])
    }
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

// A used old key answers 23505, whatever is wrong with what is sent under it.
const unreadable = (line, other, qty) => [
  [{ line_id: line, [qty]: 'bad' }], [{ line_id: 'not-a-line', [qty]: 2 }], [{ line_id: line, [qty]: '1e999999' }],
  [{ line_id: line, [qty]: 2 }, { line_id: line, [qty]: 2 }], // repeated
  [{ line_id: line, [qty]: 2 }, { line_id: line.toUpperCase(), [qty]: 2 }],
  [{ line_id: 'x', [qty]: 2 }, { line_id: 'x', [qty]: 2 }],
  [{ line_id: other, [qty]: 1 }, { line_id: other, [qty]: 1 }], [{ line_id: '', [qty]: 2 }], [{ [qty]: 2 }], [7], 'x']

test('pre-apply receipt key: repeated or unreadable lines are refused as a reused key, never a cast error', async () => {
  const first = t => [{ line_id: t.lines[0].id, received_qty: 2 }, { line_id: t.lines[1].id, received_qty: 1 }]
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) =>
    rcv(db, U.site2Only, { idempotency_key: 'bad-1', transfer_id: t.id, lines: first(t) }))
  try {
    const before = await snapshot()
    for (const [i, lines] of unreadable(t.lines[0].id, t.lines[1].id, 'received_qty').entries()) {
      await assert.rejects(rcv(db, U.site2Only, { idempotency_key: 'bad-1', transfer_id: t.id, lines }), CHANGED, `case ${i}`)
    }
    assert.deepEqual(await snapshot(), before)
    assert.equal(await requests(db, 'bad-1'), 0)
    assert.equal((await rcv(db, U.site2Only, { idempotency_key: 'bad-1', transfer_id: t.id, lines: first(t) })).replayed, true)
    // with an unused key the same content keeps its ordinary refusal
    await assert.rejects(rcv(db, U.site2Only, { idempotency_key: 'bad-new', transfer_id: t.id,
      lines: [{ line_id: t.lines[0].id, received_qty: 'bad' }] }), code('22P02'))
  } finally { await db.close() }
})

test('pre-apply return key: repeated or unreadable lines are refused as a reused key, never a cast error', async () => {
  const sent = t => back(t, 'bad-2', [[0, 2], [1, 1]])
  const { db, t, snapshot } = await returnedBefore(async ({ db }, t) => ret(db, sent(t)))
  try {
    const before = await snapshot()
    for (const [i, lines] of unreadable(t.lines[0].id, t.lines[1].id, 'qty').entries()) {
      await assert.rejects(ret(db, { ...sent(t), lines }), CHANGED_RETURN, `case ${i}`)
    }
    assert.deepEqual(await snapshot(), before)
    assert.equal(await requests(db, 'bad-2'), 0)
    assert.equal((await ret(db, sent(t))).replayed, true)
  } finally { await db.close() }
})

// Returns made before 20261122110000 stored no request either.
async function returnedBefore (send, { replay = true } = {}) {
  const s = await setup({ fixed: false })
  const t = await s.dispatch()
  await send(s, t)
  await s.db.exec(UP)
  if (replay) await s.db.exec(REPLAY_UP)
  const snapshot = async () => ({ lines: await lineCounts(s.db, t.id), ledger: (await s.ledger(t.id)).length,
    transit: [await s.qtyAt(t.lines[0].transit_stock_id), await s.qtyAt(t.lines[1].transit_stock_id)],
    transfer: await s.transfer(t.id) })
  return { ...s, t, snapshot }
}
const back = (t, key, lines = [[0, 2]], more = {}) => ({ idempotency_key: key, transfer_id: t.id, reason: 'back',
  lines: lines.map(([line, qty]) => ({ line_id: t.lines[line].id, qty })), ...more })
const CHANGED_RETURN = e => e?.code === '23505' && /already sent with different lines or quantities\. Nothing was returned/.test(e.message)

test('BEFORE the fix: an old return retried is counted twice, and its key takes another line (reproduction)', async () => {
  const { db, t, snapshot } = await returnedBefore(async ({ db }, t) => ret(db, back(t, 'oldr-0')), { replay: false })
  try {
    await ret(db, back(t, 'oldr-0'))
    assert.deepEqual((await snapshot()).lines[0], [0, 4])
    assert.deepEqual((await overRows(db)).map(o => Number(o.returned_over)), [2])
  } finally { await db.close() }
  const b = await returnedBefore(async ({ db }, t) => ret(db, back(t, 'oldr-0b')), { replay: false })
  try {
    await ret(b.db, back(b.t, 'oldr-0b', [[1, 1]]))
    assert.deepEqual((await b.snapshot()).lines, [[0, 2], [0, 1]])
  } finally { await b.db.close() }
})

test('pre-apply return: the exact retry replays, nothing moved or counted again', async () => {
  const { db, t, snapshot } = await returnedBefore(async ({ db }, t) => ret(db, back(t, 'oldr-1', [[0, 2], [1, 1]])))
  try {
    const before = await snapshot()
    for (const p of [back(t, 'oldr-1', [[0, 2], [1, 1]]), back(t, 'oldr-1', [[1, 1], [0, 2]], { reason: 'again' })]) {
      const r = await ret(db, p)
      assert.deepEqual([r.replayed, r.status, r.transfer_id], [true, 'partially_received', t.id])
    }
    assert.deepEqual(await snapshot(), before)
    assert.equal(await requests(db, 'oldr-1'), 0)
    // the rest goes back with its own key, then the old retry still replays on the closed transfer
    assert.equal((await ret(db, { idempotency_key: 'oldr-1-rest', transfer_id: t.id, reason: 'rest' })).status, 'cancelled')
    const r = await ret(db, back(t, 'oldr-1', [[0, 2], [1, 1]]))
    assert.deepEqual([r.replayed, r.status], [true, 'cancelled'])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('pre-apply return key: any other content is refused, nothing posted or stored', async () => {
  const sent = t => back(t, 'oldr-2', [[0, 2]])
  const { db, t, dispatch, snapshot } = await returnedBefore(async ({ db }, t) => ret(db, sent(t)))
  try {
    const u = await dispatch(2, 1)
    const before = await snapshot()
    const others = [back(t, 'oldr-2', [[0, 1]]), back(t, 'oldr-2', [[0, 3]]), back(t, 'oldr-2', [[1, 1]]),
      back(t, 'oldr-2', [[0, 2], [1, 1]]), back(t, 'oldr-2', []), { ...sent(t), lines: undefined },
      { ...sent(t), lines: [{ line_id: t.lines[0].id, qty: 2, condition: 'damaged' }] }, back(u, 'oldr-2', [[0, 2]]),
      // without a reason even the same lines are not the request that was posted
      { ...sent(t), reason: '' }, { ...sent(t), reason: '  ' }, { ...sent(t), reason: undefined },
      { ...sent(t), reason: undefined, lines: undefined }, back(u, 'oldr-2', [[0, 1]], { reason: '' })]
    for (const [i, p] of others.entries()) await assert.rejects(ret(db, p), CHANGED_RETURN, `case ${i}`)
    // the same key as a receipt is another request too
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'oldr-2', 2)), CHANGED)
    assert.deepEqual(await snapshot(), before)
    assert.deepEqual(await lineCounts(db, u.id), [[0, 0], [0, 0]])
    assert.equal(await requests(db, 'oldr-2'), 0)
    assert.equal((await ret(db, sent(t))).replayed, true)
  } finally { await db.close() }
})

test('pre-apply return key with extra postings on the same transfer, another transfer or a receipt is refused', async () => {
  const cases = {
    'two returns, same transfer': async (db, t) => {
      await ret(db, back(t, 'oldr-3', [[1, 1]])); return [back(t, 'oldr-3', [[1, 1]]), back(t, 'oldr-3', [[0, 2], [1, 1]])]
    },
    'a return on another transfer': async (db, t, u) => {
      await ret(db, back(u, 'oldr-3', [[0, 1]])); return [back(u, 'oldr-3', [[0, 1]])]
    },
    'a receipt, same transfer': async (db, t) => {
      await rcv(db, U.site2Only, { idempotency_key: 'oldr-3', transfer_id: t.id,
        lines: [{ line_id: t.lines[1].id, received_qty: 1 }] }); return []
    },
    'a receipt on another transfer': async (db, t, u) => { await rcv(db, U.site2Only, partial(u, 'oldr-3', 1)); return [] },
  }
  for (const [name, add] of Object.entries(cases)) {
    let u; let extra
    const { db, t, snapshot } = await returnedBefore(async ({ db, dispatch }, t) => {
      u = await dispatch(2, 1)
      await ret(db, back(t, 'oldr-3'))
      extra = await add(db, t, u)
    })
    try {
      const before = await snapshot()
      const other = await lineCounts(db, u.id)
      for (const p of [back(t, 'oldr-3'), ...extra]) await assert.rejects(ret(db, p), CHANGED_RETURN, name)
      assert.deepEqual(await snapshot(), before, name)
      assert.deepEqual(await lineCounts(db, u.id), other, name)
      assert.equal(await requests(db, 'oldr-3'), 0)
    } finally { await db.close() }
  }
})

test('pre-apply receipt: recognised after a later return closed the transfer, and only for the same company and permission', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'pre-7', 2)))
  try {
    await ret(db, { idempotency_key: 'pre-7-ret', transfer_id: t.id, reason: 'rest back' })
    const before = await snapshot()
    await assert.rejects(rcv(db, U.viewer, partial(t, 'pre-7', 2)), code('42501'))
    await assert.rejects(rcv(db, U.adminB, partial(t, 'pre-7', 2)), code('P0002'))
    const r = await rcv(db, U.site2Only, partial(t, 'pre-7', 2))
    assert.deepEqual([r.replayed, r.status], [true, 'completed'])
    assert.deepEqual(await snapshot(), before)
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('a receipt already counted twice before the apply is not counted a third time, and the check lists it', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => {
    await rcv(db, U.site2Only, partial(t, 'pre-8', 2))
    await rcv(db, U.site2Only, partial(t, 'pre-8', 2))
  })
  try {
    assert.equal((await rcv(db, U.site2Only, partial(t, 'pre-8', 2))).replayed, true)
    assert.deepEqual((await snapshot()).lines[0], [4, 0])
    assert.deepEqual((await overRows(db)).map(o => Number(o.received_over)), [2])
    // the guard does not lock an over-counted line: a genuine receipt still goes in
    await rcv(db, U.site2Only, partial(t, 'pre-8-next', 2))
    assert.deepEqual((await snapshot()).lines[0], [6, 0])
    assert.deepEqual((await overRows(db)).map(o => Number(o.received_over)), [2])
  } finally { await db.close() }
})

test('a receipt naming the same line twice is refused whole: nothing posted, counted or stored', async () => {
  const { db, dispatch, qtyAt, transfer, ledger, totals } = await setup()
  try {
    const t = await dispatch()
    const before = await totals(FILTER)
    const n = (await ledger(t.id)).length
    const a = { line_id: t.lines[0].id, received_qty: 2 }
    const b = { line_id: t.lines[1].id, received_qty: 1 }
    const DUP = e => e?.code === '22023' && /listed more than once\. Nothing was received/.test(e.message)
    const cases = [
      [a, a], // the same quantity: counted 4 and moved 2 without the check
      [b, a, a], // a valid other line does not get through either
      [a, { ...a, received_qty: 1 }], // another quantity
      [a, { ...a, line_id: a.line_id.toUpperCase() }], // another spelling of the id
      [a, { ...a, line_id: a.line_id.replaceAll('-', '') }],
    ]
    for (const [i, lines] of cases.entries()) {
      await assert.rejects(rcv(db, U.site2Only, { idempotency_key: `dup-${i}`, transfer_id: t.id, lines }), DUP, `case ${i}`)
      assert.equal(await requests(db, `dup-${i}`), 0)
    }
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[0, 0], [0, 0]])
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 6)
    assert.equal((await transfer(t.id)).status, 'in_transit')
    assert.deepEqual(await totals(FILTER), before)
    // two different lines in one receipt still work, also with a key that was just refused
    const ok = await rcv(db, U.site2Only, { idempotency_key: 'dup-0', transfer_id: t.id, lines: [a, b] })
    assert.equal(ok.status, 'partially_received')
    assert.deepEqual(await lineCounts(db, t.id), [[2, 0], [1, 0]])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('BEFORE the fix: a line named twice counts twice while stock moves once (reproduction)', async () => {
  const { db, dispatch, qtyAt } = await setup({ replay: false })
  try {
    const t = await dispatch()
    const a = { line_id: t.lines[0].id, received_qty: 2 }
    await rcv(db, U.site2Only, { idempotency_key: 'dup-old', transfer_id: t.id, lines: [a, a] })
    assert.deepEqual((await lineCounts(db, t.id))[0], [4, 0])
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 4) // 6 dispatched, only 2 moved
    assert.deepEqual((await overRows(db)).map(o => Number(o.received_over)), [2])
  } finally { await db.close() }
})

const returnBody = db => one(db, `select pg_get_functiondef('public._inv_transfer_return_remaining(jsonb)'::regprocedure) d`)
  .then(r => r.d)
const DUP_RETURN = e => e?.code === '22023' && /listed more than once\. Nothing was returned/.test(e.message)

test('a return naming the same line twice is refused whole: nothing posted, released, counted or stored', async () => {
  const { db, f, dispatch, qtyAt, transfer, ledger, totals } = await setup()
  try {
    const t = await dispatch()
    // a reservation on the in-transit balance must survive the refusal
    await rpc(db, U.keeper, 'inv_reserve', [j({ idempotency_key: 'dupr-res', stock_id: t.lines[0].transit_stock_id, qty: 5 })])
    const before = await totals(FILTER)
    const n = (await ledger(t.id)).length
    const a = { line_id: t.lines[0].id, qty: 2 }
    const b = { line_id: t.lines[1].id, qty: 1 }
    const cases = [
      [a, a], // the same quantity: counted 4 and moved 2 without the check
      [b, a, a], // a valid other line does not get through either
      [a, { ...a, qty: 1 }],
      [a, { ...a, line_id: a.line_id.toUpperCase() }],
      [a, { ...a, line_id: a.line_id.replaceAll('-', '') }],
    ]
    for (const [i, lines] of cases.entries()) {
      await assert.rejects(ret(db, { idempotency_key: `dupr-${i}`, transfer_id: t.id, reason: 'x', lines }), DUP_RETURN, `case ${i}`)
      assert.equal(await requests(db, `dupr-${i}`), 0)
    }
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[0, 0], [0, 0]])
    assert.deepEqual(await qtyAt(t.lines[0].transit_stock_id), { qty: 6, res: 5 })
    assert.deepEqual(await transfer(t.id), { status: 'in_transit', cancel_reason: null })
    assert.deepEqual(await totals(FILTER), before)
    // two different lines still work with a key that was just refused, and replay once
    const good = { idempotency_key: 'dupr-0', transfer_id: t.id, reason: 'x', lines: [a, b] }
    assert.equal((await ret(db, good)).status, 'partially_received')
    assert.equal((await ret(db, good)).replayed, true)
    assert.deepEqual(await lineCounts(db, t.id), [[0, 2], [0, 1]])
    // "return everything left" (no lines) is unchanged
    assert.equal((await ret(db, { idempotency_key: 'dupr-rest', transfer_id: t.id, reason: 'rest' })).status, 'cancelled')
    assert.equal((await qtyAt(f.stock_id)).qty, 10)
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('BEFORE the fix: a return naming a line twice counts twice while stock moves once (reproduction)', async () => {
  const { db, dispatch, qtyAt } = await setup({ replay: false })
  try {
    const t = await dispatch()
    const a = { line_id: t.lines[0].id, qty: 2 }
    await ret(db, { idempotency_key: 'dupr-old', transfer_id: t.id, reason: 'x', lines: [a, a] })
    assert.deepEqual((await lineCounts(db, t.id))[0], [0, 4])
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 4)
    assert.deepEqual((await overRows(db)).map(o => Number(o.returned_over)), [2])
  } finally { await db.close() }
})

test('the return block fits the body as 20261124091000 patched it, and rollback leaves that patch', async () => {
  const { db, dispatch } = await setup({ replay: false })
  try {
    // the A4 block of the applied scope migration, executed as written
    const wp5 = PENDING('20261124091000_wms_wp5_transfer_scope_issue_slip.sql')
    const a4 = wp5.slice(wp5.indexOf('-- A4. Return remaining'))
    await db.exec(a4.slice(a4.indexOf('do $mig$'), a4.indexOf('end $mig$;') + 'end $mig$;'.length))
    // stored with Windows line endings, as live bodies can be
    await db.exec((await returnBody(db)).replaceAll('\r\n', '\n').replaceAll('\n', '\r\n'))
    const before = await returnBody(db)
    assert.match(before, /The source site is outside your scope/)
    assert.match(before, /\r\n/)
    await db.exec(REPLAY_UP)
    const after = await returnBody(db)
    assert.match(after, /The source site is outside your scope/)
    assert.match(after, /v_res\.id::text\), false, true\);/)
    assert.equal(after.split('20261130180000 begin').length, 2)
    assert.equal(after.split('20261130180000 scope begin').length, 2)
    await db.exec(REPLAY_UP) // re-run: not inserted twice
    assert.equal(await returnBody(db), after)
    const t = await dispatch()
    const a = { line_id: t.lines[0].id, qty: 2 }
    await assert.rejects(ret(db, { idempotency_key: 'wp5-1', transfer_id: t.id, reason: 'x', lines: [a, a] }), DUP_RETURN)
    await db.exec(REPLAY_DOWN)
    assert.equal(await returnBody(db), before)
    await db.exec(REPLAY_DOWN) // running the rollback again changes nothing
    assert.equal(await returnBody(db), before)
  } finally { await db.close() }
})

// A call that started on the OLD functions before the apply and reaches the transfer
// after its retry runs exactly this: the old wrapper body, straight into the mover.
const oldCalls = db => db.exec(`
  create function public.t_old_move(p_payload jsonb, p_mode text) returns jsonb
  language plpgsql security definer set search_path = public, pg_temp as $f$
  begin return public._inv_transfer_move(p_payload, p_mode); end $f$;
  grant execute on function public.t_old_move(jsonb, text) to authenticated;`)
const late = (db, user, payload, mode = 'receive') => rpc(db, user, 't_old_move', [j(payload), mode])
const COUNTED = e => e?.code === '23505' && /already counted\. Nothing changed/.test(e.message)
const dropGuard = db => db.exec('drop trigger inv_transfer_line_posted_guard on public.stock_transfer_lines')

test('an old call still running at the apply cannot count its retry twice', async () => {
  const { db, dispatch, qtyAt, transfer, ledger, totals } = await setup()
  try {
    await oldCalls(db)
    const t = await dispatch()
    const p = { idempotency_key: 'race-1', transfer_id: t.id,
      lines: [{ line_id: t.lines[0].id, received_qty: 2 }, { line_id: t.lines[1].id, received_qty: 1 }] }
    await rcv(db, U.site2Only, p) // the retry wins the race
    const state = async () => ({ lines: await lineCounts(db, t.id), ledger: (await ledger(t.id)).length,
      transit: await qtyAt(t.lines[0].transit_stock_id), transfer: await transfer(t.id), totals: await totals(FILTER) })
    const after = await state()
    await assert.rejects(late(db, U.site2Only, p), COUNTED)
    assert.deepEqual(await state(), after)
    assert.deepEqual(after.lines, [[2, 0], [1, 0]])
    assert.deepEqual(await overRows(db), [])
    // an old call that posts its own stock (nobody raced it) is still accepted
    await late(db, U.site2Only, partial(t, 'race-2', 2))
    assert.deepEqual((await lineCounts(db, t.id))[0], [4, 0])
    // the same for a return that posts, then arrives a second time
    const back = { idempotency_key: 'race-3', transfer_id: t.id, reason: 'x', lines: [{ line_id: t.lines[0].id, qty: 1 }] }
    await late(db, U.keeper, back, 'return')
    await assert.rejects(late(db, U.keeper, back, 'return'), COUNTED)
    assert.deepEqual((await lineCounts(db, t.id))[0], [4, 1])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('without the guard that late old call counts twice (reproduction)', async () => {
  const { db, dispatch, qtyAt } = await setup()
  try {
    await oldCalls(db); await dropGuard(db)
    const t = await dispatch()
    const p = partial(t, 'race-4', 2)
    await rcv(db, U.site2Only, p)
    await late(db, U.site2Only, p)
    assert.deepEqual((await lineCounts(db, t.id))[0], [4, 0])
    assert.equal((await qtyAt(t.lines[0].transit_stock_id)).qty, 4) // 6 dispatched, only 2 moved
    assert.deepEqual((await overRows(db)).map(o => Number(o.received_over)), [2])
  } finally { await db.close() }
})

test('guard: one posting is counted once, also by a late old call that names a line twice', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    await oldCalls(db)
    const t = await dispatch()
    const a = { line_id: t.lines[0].id, received_qty: 2 }
    const n = (await ledger(t.id)).length
    await assert.rejects(late(db, U.site2Only, { idempotency_key: 'twice-1', transfer_id: t.id, lines: [a, a] }), COUNTED)
    assert.deepEqual((await lineCounts(db, t.id))[0], [0, 0])
    assert.equal((await ledger(t.id)).length, n)
    // inside one transaction the same posting cannot raise the count a second time
    await db.query("select set_config('test.uid', $1, false)", [U.keeper])
    await db.exec('begin')
    await db.query("select public._inv_transfer_move($1, 'receive')", [j({ idempotency_key: 'twice-2', transfer_id: t.id, lines: [a] })])
    await assert.rejects(db.query('update stock_transfer_lines set qty_received = qty_received + 2 where id = $1', [a.line_id]), COUNTED)
    await db.exec('rollback')
    // two separate postings in one transaction are both counted
    await db.exec('begin')
    for (const key of ['twice-3', 'twice-4']) {
      await db.query("select public._inv_transfer_move($1, 'receive')", [j({ idempotency_key: key, transfer_id: t.id, lines: [a] })])
    }
    await db.exec('commit')
    assert.deepEqual((await lineCounts(db, t.id))[0], [4, 0])
    // and the next transaction starts from zero again
    await rcv(db, U.site2Only, { idempotency_key: 'twice-5', transfer_id: t.id, lines: [a] })
    assert.deepEqual((await lineCounts(db, t.id))[0], [6, 0])
    assert.deepEqual(await overRows(db), [])
  } finally { await db.close() }
})

test('guard: a count cannot be raised without stock posted for that line; lowering it is allowed', async () => {
  const { db, dispatch } = await setup()
  try {
    const t = await dispatch()
    await rcv(db, U.site2Only, partial(t, 'guard-1', 2))
    const set = (col, n) => db.query(`update stock_transfer_lines set ${col} = $2 where id = $1`, [t.lines[0].id, n])
    await assert.rejects(set('qty_received', 3), COUNTED)
    await assert.rejects(set('qty_returned', 1), COUNTED)
    await set('qty_received', 1) // an approved repair of an over-count
    assert.deepEqual((await lineCounts(db, t.id))[0], [1, 0])
  } finally { await db.close() }
})

// Access as it stands at the retry, not as it stood at the first send.
const access = (db, user, col, value) => db.query(`update profiles set ${col} = $2 where id = $1`, [user, value])
const NO_DEST = e => e?.code === '42501' && /destination is outside your scope/.test(e.message)
const NO_SOURCE = e => e?.code === '42501' && /source site is outside your scope/.test(e.message)

test('a replayed receipt needs the destination scope now: revoked, never held, or another country', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    const p = partial(t, 'scope-1', 2)
    await rcv(db, U.site2Only, p)
    const n = (await ledger(t.id)).length
    const unchanged = async () => {
      assert.deepEqual((await lineCounts(db, t.id))[0], [2, 0])
      assert.equal((await ledger(t.id)).length, n)
      assert.equal(await requests(db, 'scope-1'), 1)
    }
    await access(db, U.site2Only, 'sites', '{S1}') // moved to another site
    await assert.rejects(rcv(db, U.site2Only, p), NO_DEST)
    await access(db, U.site2Only, 'sites', '{}') // no site at all
    await assert.rejects(rcv(db, U.site2Only, p), NO_DEST)
    await access(db, U.site2Only, 'sites', '{S2}'); await access(db, U.site2Only, 'country', '{UAE}')
    await assert.rejects(rcv(db, U.site2Only, p), NO_DEST)
    // another person who never had access, with the identical key and payload
    await assert.rejects(rcv(db, U.uaeOnly, p), NO_DEST)
    await access(db, U.counter, 'sites', '{S1}')
    await assert.rejects(rcv(db, U.counter, p), NO_DEST)
    // permission taken away
    await access(db, U.site2Only, 'country', '{KSA}'); await access(db, U.site2Only, 'locked', true)
    await assert.rejects(rcv(db, U.site2Only, p), code('42501'))
    await access(db, U.site2Only, 'locked', false)
    await db.query(`delete from test_caps where user_id = $1 and cap = 'receive'`, [U.site2Only])
    await assert.rejects(rcv(db, U.site2Only, p), code('42501'))
    await unchanged()
    // access back: the same retry answers again
    await db.query(`insert into test_caps values ($1, 'receive')`, [U.site2Only])
    assert.equal((await rcv(db, U.site2Only, p)).replayed, true)
    await unchanged()
  } finally { await db.close() }
})

test('a pre-apply receipt is answered only inside the destination scope, with no status or content leak', async () => {
  const { db, t, snapshot } = await postedBefore(async ({ db }, t) => rcv(db, U.site2Only, partial(t, 'scope-2', 2)))
  try {
    const before = await snapshot()
    await access(db, U.site2Only, 'sites', '{S1}')
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'scope-2', 2)), NO_DEST)
    // changed content must not tell an outsider that the key was used
    await assert.rejects(rcv(db, U.site2Only, partial(t, 'scope-2', 1)), NO_DEST)
    await assert.rejects(rcv(db, U.uaeOnly, partial(t, 'scope-2', 2)), NO_DEST)
    assert.equal(await requests(db, 'scope-2'), 0)
    assert.deepEqual(await snapshot(), before)
    await access(db, U.site2Only, 'sites', '{S2}')
    assert.equal((await rcv(db, U.site2Only, partial(t, 'scope-2', 2))).replayed, true)
    assert.deepEqual(await snapshot(), before)
  } finally { await db.close() }
})

test('a replayed return needs the source scope now: revoked, never held, or another country', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    const p = { idempotency_key: 'scope-3', transfer_id: t.id, reason: 'x', lines: [{ line_id: t.lines[0].id, qty: 2 }] }
    await ret(db, p)
    const n = (await ledger(t.id)).length
    await access(db, U.keeper, 'sites', '{S2}') // destination only
    await assert.rejects(ret(db, p), NO_SOURCE)
    await access(db, U.keeper, 'sites', '{S1,S2}'); await access(db, U.keeper, 'country', '{UAE}')
    await assert.rejects(ret(db, p), NO_SOURCE)
    await access(db, U.keeper, 'country', '{KSA}')
    await db.query(`insert into test_caps values ($1, 'transfer')`, [U.site2Only])
    await assert.rejects(rpc(db, U.site2Only, 'inv_transfer_return_remaining', [j(p)]), NO_SOURCE)
    // a new return from outside the source site stays refused (by the live function's own checks)
    await assert.rejects(rpc(db, U.site2Only, 'inv_transfer_return_remaining',
      [j({ ...p, idempotency_key: 'scope-4' })]), code('42501'))
    await db.query(`delete from test_caps where user_id = $1 and cap = 'transfer'`, [U.keeper])
    await assert.rejects(ret(db, p), code('42501'))
    assert.deepEqual((await lineCounts(db, t.id))[0], [0, 2])
    assert.equal((await ledger(t.id)).length, n)
    assert.equal(await requests(db, 'scope-4'), 0)
    await db.query(`insert into test_caps values ($1, 'transfer')`, [U.keeper])
    assert.equal((await ret(db, p)).replayed, true)
  } finally { await db.close() }
})

// Whatever the request holds, someone outside the scope gets one answer: nothing
// tells a used key from an unused one.
test('outside the destination, a receipt with a used, changed, repeated or unused key gets the same refusal', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    await rcv(db, U.site2Only, partial(t, 'blind-1', 2))
    await ret(db, { idempotency_key: 'blind-other', transfer_id: t.id, reason: 'x', lines: [{ line_id: t.lines[1].id, qty: 1 }] })
    const n = (await ledger(t.id)).length
    const a = { line_id: t.lines[0].id, received_qty: 1 }
    const probes = key => [partial(t, key, 2), partial(t, key, 1), { idempotency_key: key, transfer_id: t.id, lines: [a, a] },
      { idempotency_key: key, transfer_id: t.id, lines: [] }, { idempotency_key: key, transfer_id: t.id },
      { transfer_id: t.id, lines: [a] }, { idempotency_key: '  ', transfer_id: t.id, lines: [a] },
      { idempotency_key: key, transfer_id: t.id, lines: 'x' }]
    await access(db, U.site2Only, 'sites', '{S1}')
    // the same receipt key, a key another function stored, and a key nobody used
    for (const key of ['blind-1', 'blind-other', 'blind-unused']) {
      for (const [i, payload] of probes(key).entries()) {
        await assert.rejects(rcv(db, U.site2Only, payload), NO_DEST, `${key} ${i}`)
        await assert.rejects(rcv(db, U.uaeOnly, payload), NO_DEST, `${key} ${i} uae`)
        // another company and a transfer that does not exist: not found, used key or not
        await assert.rejects(rcv(db, U.adminB, payload), code('P0002'), `${key} ${i} other company`)
        await assert.rejects(rcv(db, U.site2Only, { ...payload, transfer_id: id(999) }), code('P0002'), `${key} ${i} no transfer`)
      }
    }
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[2, 0], [0, 1]])
    assert.equal(await requests(db, 'blind-unused'), 0)
  } finally { await db.close() }
})

test('outside the source, a return with a used, changed, repeated or unused key gets the same refusal', async () => {
  const { db, dispatch, ledger } = await setup()
  try {
    const t = await dispatch()
    const a = { line_id: t.lines[0].id, qty: 2 }
    const sent = { idempotency_key: 'blind-2', transfer_id: t.id, reason: 'x', lines: [a] }
    await ret(db, sent)
    await rcv(db, U.site2Only, partial(t, 'blind-3', 1))
    const n = (await ledger(t.id)).length
    await access(db, U.keeper, 'sites', '{S2}')
    for (const key of ['blind-2', 'blind-3', 'blind-unused']) {
      for (const [i, payload] of [sent, { ...sent, reason: 'y' }, { ...sent, lines: [a, a] }, { ...sent, lines: undefined }]
        .map(x => ({ ...x, idempotency_key: key })).entries()) {
        await assert.rejects(ret(db, payload), NO_SOURCE, `${key} ${i}`)
        await assert.rejects(ret(db, { ...payload, transfer_id: id(999) }), code('P0002'), `${key} ${i} no transfer`)
      }
    }
    // badly formed requests get the same refusal: scope comes before reason and key checks
    const bad = [{ reason: '' }, { reason: '   ' }, { reason: undefined }, { idempotency_key: '' }, { idempotency_key: '  ' },
      { idempotency_key: undefined }, { reason: undefined, idempotency_key: undefined }, { lines: 'x' },
      { lines: [{ line_id: t.lines[0].id, qty: -1 }] }]
    for (const [i, change] of bad.entries()) {
      await assert.rejects(ret(db, { ...sent, ...change }), NO_SOURCE, `bad ${i}`)
      await assert.rejects(ret(db, { ...sent, ...change, transfer_id: id(999) }), code('P0002'), `bad ${i} no transfer`)
    }
    assert.equal((await ledger(t.id)).length, n)
    assert.deepEqual(await lineCounts(db, t.id), [[1, 2], [0, 0]])
    assert.equal(await requests(db, 'blind-unused'), 0)
    // inside the scope the format and key rules are unchanged
    await access(db, U.keeper, 'sites', '{S1,S2}')
    // a used key stays a used key without a reason; only an unused one is asked for the reason
    const NO_REASON = e => e?.code === '22023' && /Give a reason/.test(e.message)
    for (const reason of [' ', '', undefined]) {
      await assert.rejects(ret(db, { ...sent, reason }), code('23505')) // stored return
      await assert.rejects(ret(db, { ...sent, reason, idempotency_key: 'blind-3' }), code('23505')) // stored receipt
      await assert.rejects(ret(db, { ...sent, reason, idempotency_key: 'blind-unused' }), NO_REASON)
    }
    assert.equal(await requests(db, 'blind-unused'), 0)
    await assert.rejects(ret(db, { ...sent, idempotency_key: '' }), e => e?.code === '22023' && /idempotency_key is required/.test(e.message))
    await assert.rejects(ret(db, { ...sent, reason: 'y' }), code('23505'))
    assert.equal((await ret(db, sent)).replayed, true)
  } finally { await db.close() }
})

test('replay migration: closed surface, safe to re-run, preconditions abort, rollback restores the body', async () => {
  const { db } = await setup({ replay: false })
  const body = () => one(db, `select regexp_replace(prosrc, '\\s+', '', 'g') s, prosecdef, proconfig,
      has_function_privilege('authenticated', oid, 'EXECUTE') a, has_function_privilege('anon', oid, 'EXECUTE') n
    from pg_proc where oid = 'public._inv_transfer_receive(jsonb)'::regprocedure`)
  const guard = () => one(db, `select
      (select count(*)::int from pg_trigger where tgrelid = 'public.stock_transfer_lines'::regclass
        and tgname = 'inv_transfer_line_posted_guard' and tgenabled = 'O') triggers,
      to_regprocedure('public._inv_transfer_line_posted_guard()') is not null fn`)
  try {
    const before = await body()
    assert.equal(before.s.includes('_inv_req_begin'), false)
    assert.deepEqual(await guard(), { triggers: 0, fn: false })
    await db.exec(REPLAY_UP)
    await db.exec(REPLAY_UP)
    assert.deepEqual(await guard(), { triggers: 1, fn: true })
    const g = await one(db, `select prosecdef, proconfig, has_function_privilege('authenticated', oid, 'EXECUTE') a,
      has_function_privilege('anon', oid, 'EXECUTE') n from pg_proc where oid = 'public._inv_transfer_line_posted_guard()'::regprocedure`)
    assert.equal(g.prosecdef, true); assert.match(String(g.proconfig), /search_path=public, pg_temp/)
    assert.deepEqual([g.a, g.n], [false, false])
    const after = await body()
    assert.equal(after.s.includes('_inv_req_begin'), true)
    assert.equal(after.prosecdef, true); assert.match(String(after.proconfig), /search_path=public, pg_temp/)
    assert.deepEqual([after.a, after.n], [false, false])
    const pub = await one(db, `select has_function_privilege('authenticated', 'public.inv_transfer_receive(jsonb)', 'EXECUTE') a,
      has_function_privilege('anon', 'public.inv_transfer_receive(jsonb)', 'EXECUTE') n`)
    assert.deepEqual([pub.a, pub.n], [true, false])
    const helper = await one(db, `select prosecdef, proconfig, has_function_privilege('authenticated', oid, 'EXECUTE') a,
      has_function_privilege('anon', oid, 'EXECUTE') n from pg_proc where oid = 'public._inv_transfer_prior(jsonb,text)'::regprocedure`)
    assert.equal(helper.prosecdef, true); assert.match(String(helper.proconfig), /search_path=public, pg_temp/)
    assert.deepEqual([helper.a, helper.n], [false, false])
    const gate = await one(db, `select prosecdef, proconfig, has_function_privilege('authenticated', oid, 'EXECUTE') a,
      has_function_privilege('anon', oid, 'EXECUTE') n from pg_proc where oid = 'public._inv_transfer_gate(jsonb,text)'::regprocedure`)
    assert.equal(gate.prosecdef, true); assert.match(String(gate.proconfig), /search_path=public, pg_temp/)
    assert.deepEqual([gate.a, gate.n], [false, false])
    const wrappers = () => q(db, `select proname, regexp_replace(prosrc, '\\s+', '', 'g') s, prosecdef, proconfig,
        l.lanname, has_function_privilege('authenticated', p.oid, 'EXECUTE') a, has_function_privilege('anon', p.oid, 'EXECUTE') n
      from pg_proc p join pg_language l on l.oid = p.prolang
     where proname in ('inv_transfer_receive','inv_transfer_return_remaining') order by 1`)
    for (const w of await wrappers()) {
      assert.deepEqual([w.lanname, w.prosecdef, w.a, w.n], ['plpgsql', true, true, false], w.proname)
      assert.match(String(w.proconfig), /search_path=public, pg_temp/)
      assert.equal(w.s.split('_inv_transfer_gate').length, 3, w.proname)
    }
    const patched = await returnBody(db)
    assert.equal(patched.includes('20261130180000 begin'), true)
    assert.equal(patched.includes('20261130180000 scope begin'), true)
    await db.exec(REPLAY_DOWN)
    assert.deepEqual(await guard(), { triggers: 0, fn: false })
    assert.equal((await one(db, "select to_regprocedure('public._inv_transfer_prior(jsonb,text)') is null gone")).gone, true)
    assert.equal((await one(db, "select to_regprocedure('public._inv_transfer_gate(jsonb,text)') is null gone")).gone, true)
    for (const w of await wrappers()) {
      assert.deepEqual([w.lanname, w.s, w.a, w.n], ['sql', `selectpublic._${w.proname}(p_payload)`, true, false], w.proname)
    }
    // an unexpected public wrapper is left alone
    await db.exec(`create or replace function public.inv_transfer_receive(p_payload jsonb) returns jsonb
      language sql security definer set search_path = public, pg_temp as $f$ select '{"other":2}'::jsonb $f$`)
    await assert.rejects(db.exec(REPLAY_UP), /not the expected wrapper/)
    await db.exec('rollback')
    await db.exec(REPLAY_DOWN)
    const restored = await body()
    assert.equal(restored.s, before.s); assert.deepEqual([restored.a, restored.n], [false, false])
    const plain = await returnBody(db)
    assert.equal(plain.includes('20261130180000'), false)
    const priv = await one(db, `select has_function_privilege('authenticated', 'public._inv_transfer_return_remaining(jsonb)', 'EXECUTE') a,
      has_function_privilege('anon', 'public._inv_transfer_return_remaining(jsonb)', 'EXECUTE') n`)
    assert.deepEqual([priv.a, priv.n], [false, false])
    // a return function without the replay line aborts the whole file, receive included
    await db.exec(plain.replace('  if v_req is not null then return v_req; end if;', '  if v_req is not null then return v_req;  end if;'))
    await assert.rejects(db.exec(REPLAY_UP), /return replay line found 0 times/)
    await db.exec('rollback')
    assert.equal((await body()).s, before.s)
    assert.deepEqual(await guard(), { triggers: 0, fn: false })
    await db.exec(plain)
    // and so does a return function without the reason line
    const moved = plain.replace("raise exception 'Give a reason.'", "raise exception  'Give a reason.'")
    assert.notEqual(moved, plain)
    await db.exec(moved)
    await assert.rejects(db.exec(REPLAY_UP), /return reason line found 0 times/)
    await db.exec('rollback')
    assert.equal((await body()).s, before.s)
    await db.exec(plain)
    // an unexpected live body is left alone
    await db.exec(`create or replace function public._inv_transfer_receive(p_payload jsonb) returns jsonb
      language plpgsql security definer set search_path = public, pg_temp as $f$ begin return '{"other":1}'::jsonb; end $f$`)
    await assert.rejects(db.exec(REPLAY_UP), /not the expected body/)
    await db.exec('rollback')
    assert.equal((await body()).s.includes('other'), true)
    // and so is a database without 20261122110000
    await db.exec(REPLAY_DOWN)
    await db.exec(DOWN)
    await assert.rejects(db.exec(REPLAY_UP), /20261122110000 is not applied/)
    await db.exec('rollback')
    assert.equal((await body()).s, before.s)
  } finally { await db.close() }
})
