/**
 * costPerM3 - service layer for the Cost per M3 module.
 *
 * Cost per cubic metre = (Internal ERP expenses + SCO cost + SANY workshop
 * invoices) / approved production M3, per region, per country in its own
 * currency (never blended). Internal cost reuses parts_consumption (ERP intake);
 * SCO and SANY are their own ledgers; production is the approved-M3 series.
 *
 * Every read degrades to an empty-but-shaped value on a missing relation / RPC
 * error so a not-yet-migrated org shows an honest empty state, never a throw.
 */
import { supabase, fetchAllPages, isMissingRelation, isNotProvisioned, ServiceError, toServiceError } from './_client'
import { toUserMessage } from '../safeError'
import { mapWithConcurrency } from '../concurrency'
import { importStoragePath } from './imports'

/**
 * Insert many rows fast and reliably: batches of CHUNK, a small concurrency pool,
 * per-batch error capture (a bad batch never aborts the whole upload). Handles the
 * 65k-rows-per-month production files. Returns { inserted, failed, errors } and
 * reports progress. A batch that errors is NOT retried row-by-row here (kept simple);
 * its rows count as failed and the first few messages are surfaced.
 */
async function chunkedInsert(table, rows, onProgress) {
  const CHUNK = 500
  const POOL = 5
  const batches = []
  for (let i = 0; i < rows.length; i += CHUNK) batches.push(rows.slice(i, i + CHUNK))
  let inserted = 0
  let failed = 0
  let done = 0
  const errors = []
  let cursor = 0
  async function worker() {
    while (cursor < batches.length) {
      const batch = batches[cursor++]
      try {
        const { data, error } = await supabase.from(table).insert(batch).select('id')
        if (error) {
          failed += batch.length
          if (errors.length < 5) errors.push(toUserMessage(error))
        } else {
          inserted += (data || []).length
        }
      } catch (e) {
        failed += batch.length
        if (errors.length < 5) errors.push(toUserMessage(e))
      }
      done += batch.length
      if (onProgress) onProgress({ done, total: rows.length, inserted, failed })
    }
  }
  await Promise.all(Array.from({ length: Math.min(POOL, batches.length) }, worker))
  return { inserted, failed, errors }
}

const SCO_COLS = 'id, country, region, site, period_date, cost_center, description, amount, currency, ref_no, source, notes, created_at'
const SANY_COLS = 'id, country, region, site, asset_code, asset_no, invoice_no, invoice_date, period_date, description, amount, currency, status, doc_type, gross_amount, net_amount, fx_rate, deductions, fleet_remarks, maintenance_remarks, source, notes, created_at'

/** Empty, correctly-shaped Cost/M3 result. */
/**
 * Honest read outcome. A ledger that is not provisioned yet degrades to [];
 * anything else (permission, network, timeout) THROWS a sanitised ServiceError,
 * because an empty ledger reads as "no cost" / "no production" - the exact claim
 * a failed read must never make. Every caller of these reads already catches.
 */
function readFailed(error, fallback) {
  if (isNotProvisioned(error)) return []
  throw new ServiceError(toUserMessage(error, fallback), error?.code, error)
}

function emptyCostPerM3() {
  return { ok: false, country: null, currency: null, from: null, to: null, regions: [], total: null }
}

/**
 * Cost per M3 for a country + period. Returns { ok, currency, regions[], total }.
 * @param {{country?:string, from?:string, to?:string}} [opts]
 */
export async function getCostPerM3({ country, from, to } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_cost_per_m3', {
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null,
      p_to: to || null,
    })
    if (error || !data || data.ok === false) return { ...emptyCostPerM3(), ...(data || {}) }
    return {
      ok: true,
      country: data.country ?? country ?? null,
      currency: data.currency ?? country ?? '',
      from: data.from ?? from ?? null,
      to: data.to ?? to ?? null,
      regions: Array.isArray(data.regions) ? data.regions : [],
      total: data.total ?? null,
    }
  } catch {
    return emptyCostPerM3()
  }
}

/**
 * Monthly Cost/M3 trend (date-wise) for a country. Returns { ok, currency,
 * months:[{month, internal_cost, tyre_cost, sco_cost, sany_cost, production_m3,
 * grand_total, cost_per_m3}] }. Default = last 12 months. Degrades to empty.
 * @param {{country?:string, from?:string, to?:string}} [opts]
 */
export async function getCostPerM3Trend({ country, from, to } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_cost_per_m3_trend', {
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null,
      p_to: to || null,
    })
    if (error || !data || data.ok === false) {
      return { ok: false, currency: country || '', months: [] }
    }
    return {
      ok: true,
      currency: data.currency ?? country ?? '',
      months: Array.isArray(data.months) ? data.months : [],
    }
  } catch {
    return { ok: false, currency: country || '', months: [] }
  }
}

// ---- SCO cost ledger -------------------------------------------------------

/** List SCO cost rows for a country + period (period_date within [from,to]). */
export async function listScoCosts({ country, from, to, limit = 500 } = {}) {
  try {
    let q = supabase.from('sco_costs').select(SCO_COLS).order('period_date', { ascending: false }).order('id')
    if (country && country !== 'All') q = q.eq('country', country)
    if (from) q = q.gte('period_date', from)
    if (to) q = q.lte('period_date', to)
    const { data, error } = await q.limit(limit)
    if (error) return readFailed(error, 'Could not load the SCO costs.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the SCO costs.')
  }
}

/** Insert one SCO cost row (organisation/currency/created_by defaulted server-side). */
export async function createScoCost(row) {
  const { data, error } = await supabase.from('sco_costs').insert([sanitizeSco(row)]).select(SCO_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

/** Valid YYYY-MM-DD day string (the shape the mappers emit for a parsed date). */
const isDay = (d) => typeof d === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(d)

/**
 * Shared ledger-import filter: keep rows carrying a country, a PARSED date and
 * a recognised amount; count each drop by its reason so the UI can say exactly
 * why an upload landed short instead of a bare "0 imported". A raw (unparsed)
 * date is never sent to the DB - one junk cell in a date column aborts the
 * whole 500-row insert chunk, which read as "uploaded but nothing shows".
 */
function splitLedgerRows(rows, sanitize) {
  const reasons = { no_country: 0, no_date: 0, no_amount: 0 }
  const clean = []
  for (const raw of (Array.isArray(rows) ? rows : [])) {
    const r = sanitize(raw)
    if (!r.country) { reasons.no_country += 1; continue }
    if (!isDay(String(r.period_date || ''))) { reasons.no_date += 1; continue }
    if (numOrNull(raw.amount) == null) { reasons.no_amount += 1; continue }
    clean.push(r)
  }
  return { clean, reasons }
}

/** Bulk insert SCO cost rows (import). Chunked/fast. Returns {read,inserted,skipped,skip_reasons,failed,errors}. */
export async function importScoCosts(rows = [], onProgress) {
  const read = Array.isArray(rows) ? rows.length : 0
  const { clean, reasons } = splitLedgerRows(rows, sanitizeSco)
  const skipped = read - clean.length
  if (!clean.length) return { read, inserted: 0, skipped, skip_reasons: reasons, failed: 0, errors: [] }
  const res = await chunkedInsert('sco_costs', clean, onProgress)
  return { read, skipped, skip_reasons: reasons, ...res }
}

export async function updateScoCost(id, patch) {
  const { data, error } = await supabase.from('sco_costs').update(sanitizeSco(patch, true)).eq('id', id).select(SCO_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function deleteScoCost(id) {
  const { error } = await supabase.from('sco_costs').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

// ---- SANY workshop invoices ------------------------------------------------

export async function listSanyInvoices({ country, from, to, limit = 500 } = {}) {
  try {
    let q = supabase.from('sany_invoices').select(SANY_COLS).order('period_date', { ascending: false }).order('id')
    if (country && country !== 'All') q = q.eq('country', country)
    if (from) q = q.gte('period_date', from)
    if (to) q = q.lte('period_date', to)
    const { data, error } = await q.limit(limit)
    if (error) return readFailed(error, 'Could not load the SANY invoices.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the SANY invoices.')
  }
}

export async function createSanyInvoice(row) {
  const { data, error } = await supabase.from('sany_invoices').insert([sanitizeSany(row)]).select(SANY_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function importSanyInvoices(rows = [], onProgress) {
  const read = Array.isArray(rows) ? rows.length : 0
  const { clean, reasons } = splitLedgerRows(rows, sanitizeSany)
  const skipped = read - clean.length
  if (!clean.length) return { read, inserted: 0, skipped, skip_reasons: reasons, failed: 0, errors: [] }
  const res = await chunkedInsert('sany_invoices', clean, onProgress)
  return { read, skipped, skip_reasons: reasons, ...res }
}

export async function updateSanyInvoice(id, patch) {
  const { data, error } = await supabase.from('sany_invoices').update(sanitizeSany(patch, true)).eq('id', id).select(SANY_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function deleteSanyInvoice(id) {
  const { error } = await supabase.from('sany_invoices').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

const SANY_LINE_COLS = 'id, invoice_id, line_no, machinery, model, charge_standard, contract_year, activation_date, service_period, units, usage_detail, amount_usd, created_at'

/**
 * The machines behind ONE SANY invoice, in the order the document lists them.
 *
 * A SANY proforma is a table of machines; the ledger row is only its total.
 * Degrades to [] on a MISSING RELATION (a not-yet-migrated org), like every
 * other read in this file. Any other failure is thrown, deliberately: "no
 * machine detail has been loaded" and "we could not read it" are opposite
 * statements, and swallowing the second would let a read that failed render
 * as an invoice with no machines.
 */
export async function listSanyInvoiceLines(invoiceId) {
  if (!invoiceId) return []
  const { data, error } = await supabase
    .from('sany_invoice_lines')
    .select(SANY_LINE_COLS)
    .eq('invoice_id', invoiceId)
    .order('line_no')
    .order('id')
  if (error) {
    if (isMissingRelation(error)) return []
    throw toServiceError(error)
  }
  return Array.isArray(data) ? data : []
}

// ---- Production (approved M3) ----------------------------------------------

const PROD_COLS = 'id, country, site, station, asset_no, pump_no, period_date, m3, approved_m3, supplied_m3, rejected, reason, remarks, dn_number, order_number, mix_code, mix_description, customer_name, project_name, source, notes, created_at'

/**
 * Production rows for the ledger page.
 *
 * WAS `.limit(1000)`. production_logs holds 297,354 rows, so the ledger summary
 * was computed from 0.3% of the table and the button still read "Show all rows
 * (1,000)". Worse, `.limit(20000)` would NOT have fixed it: PostgREST caps every
 * response at 1,000 whatever the limit says - only `.range()` paging gets past
 * it (the standing rule in PROJECT_MEMORY, and the exact trap this hit).
 *
 * Now paged, ordered on (period_date, id) so a page boundary can neither drop
 * nor repeat a row, and bounded at 20,000 to match api/production.js. The page
 * fetches the TRUE count separately and states the gap when one remains.
 */
export async function listProduction({ country, from, to, limit = 20000 } = {}) {
  try {
    const res = await fetchAllPages((pFrom, pTo) => {
      let q = supabase.from('production_logs')
        .select(PROD_COLS)
        .order('period_date', { ascending: false }).order('id')
      if (country && country !== 'All') q = q.eq('country', country)
      if (from) q = q.gte('period_date', from)
      if (to) q = q.lte('period_date', to)
      return q.range(pFrom, pTo)
    }, { max: limit })
    // The error used to be ignored, so a failed read rendered as "no production".
    if (res?.error) return readFailed(res.error, 'Could not load the production log.')
    const rows = res?.data ?? res
    return Array.isArray(rows) ? rows : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the production log.')
  }
}

/**
 * Rejected production loads only (server-filtered, bounded) so the rejections
 * report can show row-level Reason + Remarks without pulling the whole table.
 */
export async function listRejectedProduction({ country, from, to, reason, limit = 5000 } = {}) {
  try {
    // Paged. The old `.limit(limit)` defaulted to exactly 1000 - the server's
    // own cap - over a ~297,000-row table, so the rejections report could never
    // show more than one page and there was no way to tell a full page from a
    // truncated one. `id` is already the tiebreak on the order.
    const { data, error } = await fetchAllPages((pgFrom, pgTo) => {
      let q = supabase.from('production_logs')
        .select(PROD_COLS)
        .eq('rejected', true)
        .order('period_date', { ascending: false }).order('id')
      if (country && country !== 'All') q = q.eq('country', country)
      if (from) q = q.gte('period_date', from)
      if (to) q = q.lte('period_date', to)
      // The picker offers '(none)' for a load with no reason recorded, which is
      // a real answer and not the same as "any reason".
      if (reason === NO_REASON) q = q.or('reason.is.null,reason.eq.')
      else if (reason) q = q.eq('reason', reason)
      return q.range(pgFrom, pgTo)
    }, { max: limit })
    if (error) return readFailed(error, 'Could not load the rejected loads.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the rejected loads.')
  }
}

/**
 * The batching stations that produced anything in a country, biggest first,
 * with where each currently resolves to and whether it is mapped yet.
 * A station is a PLANT, not a place - 25 KSA station codes sit in the site
 * column, so per-site production reads as numbers nobody can place and cannot
 * be compared with parts spend, which uses real site names.
 * Degrades to [].
 */
export async function getProductionStations({ country } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_production_stations', {
      p_country: country && country !== 'All' ? country : null,
    })
    if (error) return readFailed(error, 'Could not load the batching stations.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the batching stations.')
  }
}

/** Map a station code to a real site. Elevated only, enforced by RLS. */
export async function setProductionStation({ country, station, site, note }) {
  const { data, error } = await supabase
    .from('production_station_map')
    .upsert(
      { country: country && country !== 'All' ? country : null, station, site, note: note || null },
      { onConflict: 'organisation_id,country,station' },
    )
    .select()
  if (error) throw toServiceError(error)
  return data
}

export async function removeProductionStation(id) {
  const { error } = await supabase.from('production_station_map').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

export async function listProductionStationMap({ country } = {}) {
  try {
    let q = supabase.from('production_station_map').select('*').order('station')
    if (country && country !== 'All') q = q.eq('country', country)
    const { data, error } = await q
    if (error) return readFailed(error, 'Could not load the station map.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the station map.')
  }
}

/**
 * Re-resolve rows already stored through the map. The trigger only fires on
 * write, so without this a new mapping would apply to future uploads only and
 * every row already loaded would keep showing a plant number.
 * Dry run by default; returns { ok, dry_run, rows }.
 */
export async function applyProductionStationMap({ country, dryRun = true } = {}) {
  try {
    const { data, error } = await supabase.rpc('apply_production_station_map', {
      p_country: country && country !== 'All' ? country : null,
      p_dry_run: dryRun,
    })
    if (error) return { ok: false, rows: 0 }
    return data ?? { ok: false, rows: 0 }
  } catch { return { ok: false, rows: 0 } }
}

// ---- Station mapping: propose, accept, and the keywords behind it ----------

/**
 * Ask the server where each batching plant stands, read from the project names
 * behind its own loads. Returns the raw payload; shapeProposals in
 * lib/stationMapping.js turns it into something a screen can render.
 *
 * A missing relation degrades to a shaped "we could not look" so an org without
 * the migration sees an honest notice. Any OTHER failure throws, deliberately:
 * "no plant needs mapping" and "the proposal could not be read" are opposite
 * statements, and swallowing the second would render a broken read as a clean
 * bill of health.
 */
export async function proposeStationSites({ country } = {}) {
  try {
    const { data, error } = await supabase.rpc('propose_production_station_sites', {
      p_country: country && country !== 'All' ? country : null,
    })
    if (error) {
      if (isMissingRelation(error)) return { ok: false, reason: 'unavailable', stations: [] }
      throw toServiceError(error)
    }
    return data ?? { ok: false, reason: 'unavailable', stations: [] }
  } catch (e) {
    if (isMissingRelation(e)) return { ok: false, reason: 'unavailable', stations: [] }
    throw toServiceError(e)
  }
}

/**
 * Write the accepted mappings and re-resolve the loads already stored.
 *
 * `stations` is exactly what the person accepted - `site` may be null when only
 * the region cleared the bar. Never swallowed: a write that quietly did nothing
 * is the worst outcome here, because the screen would report a mapping that does
 * not exist. A dry run returns `would_move` so the volume can be shown BEFORE
 * anything is written.
 */
export async function applyStationProposals({ country, stations = [], dryRun = true } = {}) {
  const { data, error } = await supabase.rpc('apply_station_proposals', {
    p_country: country && country !== 'All' ? country : null,
    p_stations: stations,
    p_dry_run: dryRun,
  })
  if (error) throw toServiceError(error)
  return data ?? { ok: false, reason: 'unavailable' }
}

const KEYWORD_COLS = 'id, country, site, region, keyword, weight, source, note, active, created_at'

/**
 * The words that map a project name to a place. This is what makes the mapping
 * self-improving: add a keyword, propose again, and a new plant or project is
 * placed without a developer. Degrades to [] only on a missing relation.
 */
export async function listSiteKeywords({ country, limit = 1000 } = {}) {
  try {
    let q = supabase.from('site_match_keywords').select(KEYWORD_COLS).order('keyword')
    if (country && country !== 'All') q = q.eq('country', country)
    const { data, error } = await q.limit(limit)
    if (error) {
      if (isMissingRelation(error)) return []
      throw toServiceError(error)
    }
    return Array.isArray(data) ? data : []
  } catch (e) {
    if (isMissingRelation(e)) return []
    throw toServiceError(e)
  }
}

/**
 * Add or edit one keyword. Exactly one of site / region is kept - a keyword
 * either names a plant or names an area, and the database enforces the same
 * rule, so sending both would be rejected server-side anyway.
 * organisation_id is NEVER sent; it is defaulted server-side.
 */
export async function upsertSiteKeyword(row = {}) {
  const payload = sanitizeKeyword(row)
  if (row.id) {
    const { data, error } = await supabase.from('site_match_keywords')
      .update(payload).eq('id', row.id).select(KEYWORD_COLS).single()
    if (error) throw toServiceError(error)
    return data
  }
  const { data, error } = await supabase.from('site_match_keywords')
    .insert([payload]).select(KEYWORD_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function deleteSiteKeyword(id) {
  const { error } = await supabase.from('site_match_keywords').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

function sanitizeKeyword(r = {}) {
  const site = txt(r.site)
  const region = txt(r.region)
  return {
    country: txt(r.country),
    // The site wins when both arrive: it is the more specific claim, and the
    // check constraint refuses a row carrying both.
    site: site || null,
    region: site ? null : region,
    keyword: txt(r.keyword),
    weight: numOrNull(r.weight) ?? 1,
    source: txt(r.source) || 'manual',
    note: txt(r.note),
    active: r.active === undefined ? true : r.active !== false,
  }
}

/**
 * The value the picker uses for a load with NO reason recorded. It is a real
 * answer - 210,051 KSA loads carry no reason - and folding it into "all" would
 * hide the largest group in the data.
 */
export const NO_REASON = '(none)'

/**
 * The rejection reasons that actually occur in a country + period, biggest
 * first, with their size (V520 get_production_reasons). Read from the data so
 * the picker cannot drift from what is stored, which a hardcoded list would.
 * Degrades to [] - an empty picker, never a wrong one.
 * @param {{ country?: string, from?: string, to?: string }} [opts]
 * @returns {Promise<Array<{reason:string, loads:number, rejected_loads:number, m3:number}>>}
 */
export async function getProductionReasons({ country, from, to } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_production_reasons', {
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null, p_to: to || null,
    })
    if (error) return readFailed(error, 'Could not load the rejection reasons.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the rejection reasons.')
  }
}

/**
 * Exact server-side row counts for the three Cost/M3 ledgers in a country +
 * period (head-only count queries - never a capped .length). A count that
 * cannot be read returns null so the UI says N/A, never a silent zero.
 */
export async function countCostM3Rows({ country, from, to } = {}) {
  const one = async (table) => {
    try {
      let q = supabase.from(table).select('id', { count: 'exact', head: true })
      if (country && country !== 'All') q = q.eq('country', country)
      if (from) q = q.gte('period_date', from)
      if (to) q = q.lte('period_date', to)
      const { count, error } = await q
      if (error) return null
      return count ?? 0
    } catch { return null }
  }
  const [sco, sany, production] = await Promise.all([
    one('sco_costs'), one('sany_invoices'), one('production_logs'),
  ])
  return { sco, sany, production }
}

/**
 * Monthly production summary (V482 get_production_monthly): one row per month
 * with loads, supplied/approved/not-approved m3, rejected loads + m3, and the
 * rejection reasons carrying sample remarks. Server-aggregated (the table holds
 * hundreds of thousands of load rows). Newest month first. Degrades to [].
 * @param {{ country?: string, from?: string, to?: string }} [opts]
 * @returns {Promise<Array<object>>}
 */
/**
 * Monthly summary for the SCO / SANY ledgers (V483 get_costm3_ledger_monthly).
 * kind: 'sco' | 'sany'. Newest month first; degrades to [].
 */
export async function getLedgerMonthly(kind, { country, from, to } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_costm3_ledger_monthly', {
      p_kind: kind,
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null, p_to: to || null,
    })
    if (error) return readFailed(error, 'Could not load the monthly summary.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the monthly summary.')
  }
}

export async function getProductionMonthly({ country, from, to, reason } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_production_monthly', {
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null, p_to: to || null,
      p_reason: reason || null,
    })
    if (error) return readFailed(error, 'Could not load the monthly production summary.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the monthly production summary.')
  }
}

/**
 * Production rejections (concrete sent but not approved) by site + reason for a
 * country + period. Returns { ok, total:{supplied_m3, approved_m3, not_approved_m3,
 * rejected_loads}, by_site[], by_reason[] }. Degrades to an empty shape.
 */
export async function getProductionRejections({ country, from, to, reason } = {}) {
  try {
    const { data, error } = await supabase.rpc('get_production_rejections', {
      p_country: country && country !== 'All' ? country : null,
      p_from: from || null, p_to: to || null,
      p_reason: reason || null,
    })
    if (error || !data || data.ok === false) {
      return { ok: false, total: null, by_site: [], by_reason: [] }
    }
    return {
      ok: true,
      total: data.total ?? null,
      by_site: Array.isArray(data.by_site) ? data.by_site : [],
      by_reason: Array.isArray(data.by_reason) ? data.by_reason : [],
    }
  } catch {
    return { ok: false, total: null, by_site: [], by_reason: [] }
  }
}

export async function createProduction(row) {
  const { data, error } = await supabase.from('production_logs').insert([sanitizeProd(row)])
    .select(PROD_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function importProduction(rows = [], onProgress) {
  const read = Array.isArray(rows) ? rows.length : 0
  const clean = (Array.isArray(rows) ? rows : []).map((r) => sanitizeProd(r)).filter((r) => r.country && r.period_date)
  const skipped = read - clean.length
  if (!clean.length) return { read, inserted: 0, skipped, failed: 0, errors: [] }
  const res = await chunkedInsert('production_logs', clean, onProgress)
  return { read, skipped, ...res }
}

export async function updateProduction(id, patch) {
  const { data, error } = await supabase.from('production_logs').update(sanitizeProd(patch, true)).eq('id', id)
    .select('id, country, site, asset_no, period_date, m3, approved_m3, source, notes, created_at').single()
  if (error) throw toServiceError(error)
  return data
}

export async function deleteProduction(id) {
  const { error } = await supabase.from('production_logs').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

// ---- Sites (region map) ----------------------------------------------------

/** Site UPDATEs in flight at once during a sites import. */
const SITE_UPDATE_CONCURRENCY = 4
const SITE_COLS = 'id, country, name, site_code, region, city, site_type, active, notes, created_at'

export async function listSites({ country, limit = 2000 } = {}) {
  try {
    let q = supabase.from('sites').select(SITE_COLS).order('country').order('name')
    if (country && country !== 'All') q = q.eq('country', country)
    const { data, error } = await q.limit(limit)
    if (error) return readFailed(error, 'Could not load the sites.')
    return Array.isArray(data) ? data : []
  } catch (err) {
    if (err instanceof ServiceError) throw err
    return readFailed(err, 'Could not load the sites.')
  }
}

export async function createSite(row) {
  const { data, error } = await supabase.from('sites').insert([sanitizeSite(row)]).select(SITE_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function updateSite(id, patch) {
  const { data, error } = await supabase.from('sites').update(sanitizeSite(patch, true)).eq('id', id).select(SITE_COLS).single()
  if (error) throw toServiceError(error)
  return data
}

export async function deleteSite(id) {
  const { error } = await supabase.from('sites').delete().eq('id', id)
  if (error) throw toServiceError(error)
}

/**
 * Import sites: INSERT new sites, UPDATE region/fields on existing ones (matched by
 * country + name, case-insensitive - the sites unique key). Small dataset, so the
 * existing set is fetched once and diffed in JS. Returns {read,inserted,updated,skipped,failed,errors}.
 */
export async function importSites(rows = []) {
  const read = Array.isArray(rows) ? rows.length : 0
  const clean = (Array.isArray(rows) ? rows : []).map((r) => sanitizeSite(r)).filter((r) => r.country && r.name)
  const skipped = read - clean.length
  if (!clean.length) return { read, inserted: 0, updated: 0, skipped, failed: 0, errors: [] }
  const key = (c, n) => `${String(c).trim().toLowerCase()}|${String(n).trim().toLowerCase()}`
  const existing = {}
  for (const s of await listSites({})) existing[key(s.country, s.name)] = s.id
  let inserted = 0; let updated = 0; let failed = 0
  const errors = []
  const toInsert = []
  const toUpdate = []
  for (const r of clean) {
    const id = existing[key(r.country, r.name)]
    if (id) toUpdate.push({ id, r })
    else toInsert.push(r)
  }
  // Each UPDATE targets its own site row by id, so they are independent: up to
  // SITE_UPDATE_CONCURRENCY run together (each is a full round trip to the
  // database region). Outcomes are folded in file order so the counts and the
  // first five error messages are the same as the one-at-a-time loop.
  const outcomes = await mapWithConcurrency(toUpdate, SITE_UPDATE_CONCURRENCY, async ({ id, r }) => {
    try {
      const patch = { region: r.region, city: r.city, site_code: r.site_code, site_type: r.site_type, active: r.active, notes: r.notes }
      const { error } = await supabase.from('sites').update(patch).eq('id', id)
      return error ? { error } : { ok: true }
    } catch (e) { return { error: e } }
  })
  for (const o of outcomes) {
    if (o.ok) updated += 1
    else { failed += 1; if (errors.length < 5) errors.push(toUserMessage(o.error)) }
  }
  if (toInsert.length) {
    const res = await chunkedInsert('sites', toInsert)
    inserted += res.inserted; failed += res.failed; errors.push(...res.errors.slice(0, Math.max(0, 5 - errors.length)))
  }
  return { read, inserted, updated, skipped, failed, errors }
}

function sanitizeSite(r = {}, isPatch = false) {
  const out = {}
  const set = (k, v) => { if (!isPatch || v !== undefined) out[k] = v }
  set('country', txt(r.country))
  set('name', txt(r.name))
  set('site_code', txt(r.site_code))
  set('region', txt(r.region))
  set('city', txt(r.city))
  set('site_type', txt(r.site_type))
  if (r.active !== undefined) out.active = !/^(no|false|0|n)$/i.test(String(r.active ?? '').trim())
  else if (!isPatch) out.active = true
  set('notes', txt(r.notes))
  return out
}

// ---- Import-history logging (so the console sees these uploads) -------------

/**
 * Best-effort log of a Cost/M3 or Sites upload into the console Import History
 * (import_files + import_batches), so failures are visible centrally like ERP
 * imports. Never throws.
 * @param {{filename:string, sizeBytes?:number, module:string, country?:string, result:object, at:string}} p
 */
export async function logIntakeToHistory({ filename, sizeBytes, module, country, result = {}, at }) {
  try {
    const failed = Number(result.failed) > 0
    const name = filename || `${module}.xlsx`
    // storage_path is NOT NULL and must start with the caller's org (identity
    // trigger). Cost/M3 keeps no file bytes, so this is a metadata-only path in
    // the import pipeline's own shape, under a cost_m3 segment.
    const storagePath = await importStoragePath({ country, module: `cost_m3_${module}`, filename: name })
    const { data: f, error: fileError } = await supabase.from('import_files').insert({
      storage_path: storagePath,
      original_filename: name,
      size_bytes: sizeBytes || null,
      country: country || null,
      source_system: 'cost_m3',
      validation_status: failed ? 'error' : 'ok',
    }).select('id').single()
    if (fileError || !f?.id) return
    await supabase.from('import_batches').insert({
      country: country || null,
      module,
      file_id: f?.id || null,
      source_system: 'cost_m3',
      total_rows: Number(result.read) || 0,
      imported_rows: (Number(result.inserted) || 0) + (Number(result.updated) || 0),
      skipped_rows: Number(result.skipped) || 0,
      error_rows: Number(result.failed) || 0,
      import_status: failed ? 'failed' : 'committed',
      completed_at: at || null,
    })
  } catch { /* logging is best-effort */ }
}

// ---- sanitizers (whitelist; coerce amounts; never send generated cols) ------

const numOrNull = (v) => {
  if (v === '' || v == null) return null
  const n = Number(String(v).replace(/,/g, ''))
  return Number.isFinite(n) ? n : null
}
const txt = (v) => (v == null ? null : String(v).trim() || null)

function sanitizeSco(r = {}, isPatch = false) {
  const out = {}
  const set = (k, v) => { if (!isPatch || v !== undefined) out[k] = v }
  set('country', txt(r.country))
  set('region', txt(r.region))
  set('site', txt(r.site))
  set('period_date', r.period_date || undefined)
  set('cost_center', txt(r.cost_center))
  set('description', txt(r.description))
  if (r.amount !== undefined) out.amount = numOrNull(r.amount) ?? 0
  else if (!isPatch) out.amount = 0
  set('currency', txt(r.currency))
  set('ref_no', txt(r.ref_no))
  set('notes', txt(r.notes))
  if (!isPatch) out.source = r.source || 'manual'
  return out
}

function sanitizeSany(r = {}, isPatch = false) {
  const out = {}
  const set = (k, v) => { if (!isPatch || v !== undefined) out[k] = v }
  set('country', txt(r.country))
  set('region', txt(r.region))
  set('site', txt(r.site))
  set('asset_code', txt(r.asset_code))
  set('asset_no', txt(r.asset_no))
  set('invoice_no', txt(r.invoice_no))
  set('invoice_date', r.invoice_date || undefined)
  set('period_date', r.period_date || undefined)
  set('description', txt(r.description))
  if (r.amount !== undefined) out.amount = numOrNull(r.amount) ?? 0
  else if (!isPatch) out.amount = 0
  set('currency', txt(r.currency))
  set('status', txt(r.status))
  set('doc_type', r.doc_type === 'detail' ? 'detail' : (r.doc_type === 'summary' ? 'summary' : undefined))
  set('fleet_remarks', txt(r.fleet_remarks))
  set('maintenance_remarks', txt(r.maintenance_remarks))
  set('notes', txt(r.notes))
  if (!isPatch) out.source = r.source || 'manual'
  return out
}

function sanitizeProd(r = {}, isPatch = false) {
  const out = {}
  const set = (k, v) => { if (!isPatch || v !== undefined) out[k] = v }
  set('country', txt(r.country))
  set('site', txt(r.site))
  set('asset_no', txt(r.asset_no))
  set('pump_no', txt(r.pump_no))
  set('period_date', r.period_date || undefined)
  if (r.m3 !== undefined) out.m3 = numOrNull(r.m3)
  if (r.approved_m3 !== undefined) out.approved_m3 = numOrNull(r.approved_m3)
  if (r.supplied_m3 !== undefined) out.supplied_m3 = numOrNull(r.supplied_m3)
  if (r.rejected !== undefined) out.rejected = r.rejected === true || r.rejected === 'true'
  set('reason', txt(r.reason))
  set('remarks', txt(r.remarks))
  set('dn_number', txt(r.dn_number))
  set('order_number', txt(r.order_number))
  set('mix_code', txt(r.mix_code))
  set('mix_description', txt(r.mix_description))
  set('customer_name', txt(r.customer_name))
  set('project_name', txt(r.project_name))
  set('notes', txt(r.notes))
  if (!isPatch) out.source = r.source || 'manual'
  return out
}
