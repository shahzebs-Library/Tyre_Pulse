/**
 * IntakeSheetGrid - the shared "sheet" for adding vehicles to the workshop.
 *
 * The person types ONLY the asset code (or pastes a column of codes from
 * Excel / Google Sheets). Everything else comes from the system:
 *   - plate, vehicle type and make from the fleet register (read only; a gap in
 *     the register is shown in the cell, never typed around),
 *   - the site from the vehicle's register site, changeable only to another
 *     site of the site register (marked as changed),
 *   - complaint, job card, work type and priority from the vehicle's newest
 *     open item: a repair request from the phone, an open defect, or an open
 *     work order. A chip says which one; with several open items the person
 *     picks one. With none, those fields are typed,
 *   - production out defaults to now.
 * A vehicle that is not in the fleet register cannot be sent. Nothing is sent
 * until "Send to supervisor"; drafts are kept on this device per country. The
 * server checks every row again and skips rows that did not change.
 */
import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Loader2, Plus, Send, Trash2, AlertTriangle, CheckCircle2, ClipboardPaste, Download, Link2 } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'
import { toUserMessage } from '../../lib/safeError'
import {
  SHEET_COLUMNS, blankRow, parsePastedTable, validateRow, isSendable, toPayload, assetKey,
  applyAutoFill, lockedByItem, siteKey, ITEM_KEYS,
} from '../../lib/workshopStatus/intake'
import { lookupFleet, lookupOpenItems, upsertIntakeRows, listRegisterSites, listFleetGaps } from '../../lib/api/workshopIntake'

const draftKey = (country) => `tp.workshopIntake.draft.${country || 'none'}`

function loadDraft(country) {
  try {
    const raw = window.localStorage.getItem(draftKey(country))
    const rows = raw ? JSON.parse(raw) : null
    return Array.isArray(rows) && rows.length ? rows.map((r) => ({ ...blankRow(), ...r })) : [blankRow()]
  } catch {
    return [blankRow()]
  }
}

export default function IntakeSheetGrid({ country, listed, onSent }) {
  const { t } = useLanguage()
  const g = useCallback((k, v) => t(`workshopStatusIntake.sheet.${k}`, v), [t])
  const [rows, setRows] = useState(() => loadDraft(country))
  const [fleet, setFleet] = useState(() => new Map())
  const [items, setItems] = useState(() => new Map())
  const [unavailable, setUnavailable] = useState([])
  const [fleetState, setFleetState] = useState('idle') // idle | loading | error
  const [sites, setSites] = useState([])
  const [sitesState, setSitesState] = useState('loading')
  const [sending, setSending] = useState(false)
  const [exporting, setExporting] = useState(false)
  const [result, setResult] = useState(null)
  const [error, setError] = useState('')
  const [note, setNote] = useState('')
  const tableRef = useRef(null)

  useEffect(() => {
    setRows(loadDraft(country)); setResult(null); setError(''); setFleet(new Map()); setItems(new Map())
  }, [country])

  // The site register of this country (the only sites a row may name).
  useEffect(() => {
    if (!country) return undefined
    let live = true
    setSitesState('loading')
    listRegisterSites({ country })
      .then((list) => { if (live) { setSites(list); setSitesState('ready') } })
      .catch(() => { if (live) setSitesState('error') })
    return () => { live = false }
  }, [country])
  const siteSet = useMemo(() => (sitesState === 'ready' ? new Set(sites.map((s) => siteKey(s.name))) : null), [sites, sitesState])

  // Keep exactly one empty row at the bottom, and save the draft on this device.
  useEffect(() => {
    const last = rows[rows.length - 1]
    if (!last || last.asset_no) { setRows((r) => [...r, blankRow()]); return }
    try { window.localStorage.setItem(draftKey(country), JSON.stringify(rows.filter((r) => r.asset_no))) } catch { /* private mode */ }
  }, [rows, country])

  // Look up the asset codes typed so far (debounced): register + open items.
  const assets = useMemo(() => rows.map((r) => assetKey(r.asset_no)).filter(Boolean).join(','), [rows])
  useEffect(() => {
    if (!country || !assets) return undefined
    const missing = [...new Set(assets.split(','))].filter((a) => !fleet.has(a))
    if (!missing.length) return undefined
    const id = setTimeout(async () => {
      setFleetState('loading')
      try {
        const found = await lookupFleet({ country, assets: missing })
        const known = missing.filter((a) => found.get(a))
        const open = await lookupOpenItems({ country, assets: known })
          .catch(() => ({ items: new Map(), unavailable: ['repair_request', 'corrective_action', 'work_order'] }))
        setFleet((prev) => {
          const next = new Map(prev)
          for (const a of missing) next.set(a, found.get(a) || null)
          return next
        })
        setItems((prev) => {
          const next = new Map(prev)
          for (const a of known) next.set(a, open.items.get(a) || [])
          return next
        })
        setUnavailable(open.unavailable || [])
        setFleetState('idle')
      } catch {
        setFleetState('error')
      }
    }, 400)
    return () => clearTimeout(id)
  }, [assets, country, fleet])

  // Fill each row of a found vehicle once (never overwrite a choice made since).
  useEffect(() => {
    const need = rows.some((r) => { const k = assetKey(r.asset_no); return k && fleet.get(k) && items.has(k) && r.filledFor !== k })
    if (!need) return
    const now = new Date()
    setRows((list) => list.map((r) => {
      const k = assetKey(r.asset_no)
      const f = k ? fleet.get(k) : null
      if (!f || !items.has(k) || r.filledFor === k) return r
      // A row that already holds typed values (an older saved draft, or typed
      // while the lookup ran) keeps them: only empty fields are filled.
      if (!r.item && [...ITEM_KEYS, 'site'].some((key) => String(r[key] || '').trim())) {
        const kept = applyAutoFill(r, { fleetRow: f, now })
        return { ...kept, siteChanged: siteKey(kept.site) !== siteKey(f.site), filledFor: k }
      }
      const first = (items.get(k) || [])[0] || null
      return { ...applyAutoFill({ ...r, site: '', siteChanged: false }, { fleetRow: f, item: first, now }), filledFor: k }
    }))
  }, [rows, fleet, items])

  const knownFleet = useMemo(() => {
    const m = new Map()
    for (const [k, v] of fleet) if (v) m.set(k, v)
    return { has: (k) => !fleet.has(k) || m.has(k), get: (k) => m.get(k) }
  }, [fleet])
  const registerSites = useMemo(() => {
    const m = new Map()
    for (const [k, v] of fleet) if (v) m.set(k, v.site)
    return m
  }, [fleet])

  const checked = useMemo(() => rows.map((r) => {
    if (!r.asset_no) return { row: r, errors: {}, empty: true }
    const errors = validateRow(r, { fleet: knownFleet, listed, sites: siteSet })
    const k = assetKey(r.asset_no)
    // Not looked up yet: hold the row until the register answers.
    if (!errors.asset_no && !fleet.has(k)) errors.asset_no = 'checking'
    return { row: r, errors, empty: false }
  }), [rows, knownFleet, listed, siteSet, fleet])

  const ready = checked.filter((c) => !c.empty && isSendable(c.row, c.errors))
  const problems = checked.filter((c) => !c.empty && !isSendable(c.row, c.errors) && c.errors.asset_no !== 'checking').length

  const setCell = (i, key, value) => setRows((list) => list.map((r, j) => {
    if (j !== i) return r
    if (key === 'asset_no') return { ...blankRow(), source_key: r.source_key, asset_no: value, remarks: r.remarks }
    if (key === 'site') {
      const reg = siteKey(registerSites.get(assetKey(r.asset_no)))
      return { ...r, site: value, siteChanged: siteKey(value) !== reg }
    }
    return { ...r, [key]: value }
  }))
  const pickItem = (i, itemId) => setRows((list) => list.map((r, j) => {
    if (j !== i) return r
    const opts = items.get(assetKey(r.asset_no)) || []
    return applyAutoFill(r, { item: opts.find((o) => o.id === itemId) || null })
  }))
  const removeRow = (i) => setRows((list) => (list.length === 1 ? [blankRow()] : list.filter((_, j) => j !== i)))

  const focusCell = (row, col) => {
    const el = tableRef.current?.querySelector(`[data-cell="${row}:${col}"]`)
    if (el) el.focus()
  }

  const onKeyDown = (e, i, col) => {
    if (e.key === 'Enter' || (e.key === 'ArrowDown' && e.target.tagName !== 'SELECT')) {
      e.preventDefault(); focusCell(Math.min(i + 1, rows.length - 1), col)
    } else if (e.key === 'ArrowUp' && e.target.tagName !== 'SELECT') {
      e.preventDefault(); focusCell(Math.max(i - 1, 0), col)
    }
  }

  const onPaste = (e, i) => {
    const text = e.clipboardData?.getData('text/plain') || ''
    if (!text.includes('\t') && !text.includes('\n')) return // a single value: normal paste
    e.preventDefault()
    // Only the asset codes are taken; everything else comes from the system.
    const { rows: pasted, header } = parsePastedTable(text, { startKey: 'asset_no' })
    const codes = pasted.map((p) => p.asset_no).filter(Boolean)
    if (!codes.length) return
    setRows((list) => {
      const next = list.filter((r, j) => j < i || r.asset_no)
      const at = Math.min(i, next.length)
      const fresh = codes.map((c) => ({ ...blankRow(), asset_no: c }))
      return [...next.slice(0, at), ...fresh, ...next.slice(at)]
    })
    setNote(g(header ? 'pastedWithHeader' : 'pasted', { n: codes.length }))
  }

  const send = async () => {
    if (!ready.length || sending) return
    setSending(true); setError(''); setResult(null)
    try {
      const res = await upsertIntakeRows({ country, source: 'manual', rows: toPayload(ready.map((c) => c.row), { registerSites }) })
      setResult(res)
      const done = new Set(res.rows.filter((x) => ['new', 'updated', 'unchanged'].includes(x.outcome)).map((x) => x.source_key))
      setRows((list) => {
        const keep = list.filter((r) => !done.has(r.source_key))
        return keep.length ? keep : [blankRow()]
      })
      onSent?.(res)
    } catch (err) {
      setError(toUserMessage(err, g('sendError')))
    } finally {
      setSending(false)
    }
  }

  const exportGaps = async () => {
    setExporting(true); setError(''); setNote('')
    try {
      const { rows: gaps, truncated } = await listFleetGaps({ country })
      if (!gaps.length) { setNote(g('gapsNone')); return }
      const { exportToExcel, reportFileName } = await import('../../lib/exportUtils')
      const keys = ['country', 'asset_no', 'site', 'make', 'registration_no', 'vehicle_type', 'missing']
      await exportToExcel(gaps, keys, keys.map((k) => g(`gapCols.${k}`)), reportFileName('Vehicles missing plate or type', country))
      setNote(g(truncated ? 'gapsExportedCapped' : 'gapsExported', { n: gaps.length }))
    } catch (err) {
      setError(toUserMessage(err, g('gapsError')))
    } finally {
      setExporting(false)
    }
  }

  const outcomeOf = useMemo(() => new Map((result?.rows || []).map((x) => [x.source_key, x])), [result])

  if (!country) {
    return <div className="wks-banner warn" role="status"><AlertTriangle size={17} aria-hidden="true" /><p>{g('pickCountry')}</p></div>
  }

  const autoCell = (key, f) => {
    if (!f) return ''
    if (key === 'reg_no') return f.registration_no ? <bdi dir="ltr">{f.registration_no}</bdi> : <span className="wks-intake-gap">{g('plateMissing')}</span>
    if (key === 'vehicle_category') return f.vehicle_type ? <bdi dir="ltr">{f.vehicle_type}</bdi> : <span className="wks-intake-gap">{g('typeMissing')}</span>
    const mm = [f.make, f.model].filter(Boolean).join(' ')
    return mm ? <bdi dir="ltr">{mm}</bdi> : ''
  }

  return (
    <div className="wks-intake-sheet">
      <div className="wks-intake-toolbar">
        <p className="wks-muted"><ClipboardPaste size={14} aria-hidden="true" /> {g('hint')}</p>
        <div className="wks-av-tools">
          <button type="button" className="cc-btn-ghost wks-tap" onClick={exportGaps} disabled={exporting}>
            {exporting ? <Loader2 size={14} className="wks-spin" aria-hidden="true" /> : <Download size={14} aria-hidden="true" />} {g('gapsExport')}
          </button>
          <button type="button" className="cc-btn-ghost wks-tap" onClick={() => setRows((r) => [...r, blankRow()])}>
            <Plus size={14} aria-hidden="true" /> {g('addRow')}
          </button>
          <button type="button" className="cc-btn wks-tap" onClick={send} disabled={!ready.length || sending}>
            {sending ? <Loader2 size={14} className="wks-spin" aria-hidden="true" /> : <Send size={14} aria-hidden="true" />}
            {' '}{g('send', { n: ready.length })}
          </button>
        </div>
      </div>
      {note && <p className="wks-muted" role="status">{note}</p>}
      {problems > 0 && <p className="wks-intake-warn" role="status">{g('problems', { n: problems })}</p>}
      {fleetState === 'loading' && <p className="wks-muted" role="status"><Loader2 size={13} className="wks-spin" aria-hidden="true" /> {g('lookingUp')}</p>}
      {fleetState === 'error' && <p className="wks-intake-warn" role="status">{g('fleetError')}</p>}
      {sitesState === 'error' && <p className="wks-intake-warn" role="status">{g('sitesError')}</p>}
      {unavailable.length > 0 && <p className="wks-intake-warn" role="status">{g('itemsUnavailable', { list: unavailable.map((s) => g(`src.${s}`)).join(', ') })}</p>}
      {error && (
        <div className="wks-banner bad" role="alert"><AlertTriangle size={17} aria-hidden="true" /><p>{error}</p></div>
      )}
      {result && (
        <div className="wks-banner ok" role="status">
          <CheckCircle2 size={17} aria-hidden="true" className="wks-ico-good" />
          <p>{g('result', { added: result.new, updated: result.updated, same: result.unchanged, listed: result.already_listed, bad: result.invalid })}</p>
        </div>
      )}

      <div className="wks-intake-wrap" ref={tableRef}>
        <table className="wks-intake-grid" aria-label={g('title')}>
          <thead>
            <tr>
              <th scope="col" className="wks-intake-n">#</th>
              {SHEET_COLUMNS.map((c) => (
                <th key={c.key} scope="col">{g(`cols.${c.key}`)}{c.required ? ' *' : ''}</th>
              ))}
              <th scope="col"><span className="wks-sr">{g('actions')}</span></th>
            </tr>
          </thead>
          <tbody>
            {checked.map(({ row, errors, empty }, i) => {
              const ak = assetKey(row.asset_no)
              const f = knownFleet.get(ak)
              const opts = items.get(ak) || []
              const out = outcomeOf.get(row.source_key)
              const live = Boolean(f)
              return (
                <tr key={row.source_key} className={empty ? 'is-empty' : ''}>
                  <td className="wks-intake-n">{i + 1}</td>
                  {SHEET_COLUMNS.map((c, ci) => {
                    if (c.auto) return <td key={c.key} className="wks-intake-auto">{autoCell(c.key, f)}</td>
                    const id = `wks-in-${i}-${c.key}`
                    const err = errors[c.key]
                    const showErr = err && err !== 'checking'
                    const locked = lockedByItem(row, c.key)
                    const off = c.key !== 'asset_no' && !live
                    const common = {
                      id,
                      'data-cell': `${i}:${ci}`,
                      value: row[c.key] || '',
                      'aria-label': `${g(`cols.${c.key}`)} ${i + 1}`,
                      'aria-invalid': showErr ? 'true' : undefined,
                      'aria-describedby': showErr ? `${id}-e` : undefined,
                      onChange: (e) => setCell(i, c.key, e.target.value),
                      onKeyDown: (e) => onKeyDown(e, i, ci),
                      className: `wks-intake-cell ${showErr ? 'has-err' : ''} ${locked ? 'is-locked' : ''}`,
                      disabled: off,
                    }
                    let control
                    if (c.key === 'site') {
                      const reg = f?.site ? siteKey(f.site) : ''
                      const inRegister = siteSet && reg ? siteSet.has(reg) : true
                      control = (
                        <>
                          {/* Site codes are Latin identifiers: keep them left to right so a long
                              name such as QIDDIYA-LOWER PLATEAU shows its start, not "ER PLATEAU". */}
                          <select {...common} className={`${common.className} wks-intake-site`} dir="ltr" title={row.site || undefined} value={siteKey(row.site)}>
                            <option value="">{''}</option>
                            {reg && !inRegister && <option value={reg}>{reg}</option>}
                            {sites.map((s) => <option key={s.id} value={siteKey(s.name)}>{s.name}</option>)}
                          </select>
                          {row.siteChanged && reg && <span className="wks-intake-note">{g('siteChanged', { site: reg })}</span>}
                        </>
                      )
                    } else if (c.options) {
                      control = (
                        <select {...common} disabled={off || locked}>
                          <option value="">{''}</option>
                          {c.options.map((o) => <option key={o} value={o}>{g(`opt.${o}`)}</option>)}
                        </select>
                      )
                    } else {
                      control = (
                        <input
                          {...common}
                          readOnly={locked}
                          dir={['asset_no', 'job_card_ref'].includes(c.key) ? 'ltr' : undefined}
                          onPaste={c.key === 'asset_no' ? (e) => onPaste(e, i) : undefined}
                          type={c.type === 'datetime' ? 'datetime-local' : 'text'}
                        />
                      )
                    }
                    return (
                      <td key={c.key}>
                        {control}
                        {c.key === 'complaint' && live && (
                          opts.length > 1 ? (
                            <label className="wks-intake-from">
                              <span className="wks-sr">{g('pickItem', { n: i + 1 })}</span>
                              <select value={row.item?.id || ''} onChange={(e) => pickItem(i, e.target.value)} aria-label={g('pickItem', { n: i + 1 })}>
                                {opts.map((o) => <option key={o.id} value={o.id}>{g(`from.${o.source}`, { ref: o.ref || '' })}</option>)}
                                <option value="">{g('noItem')}</option>
                              </select>
                            </label>
                          ) : opts.length === 1 && row.item ? (
                            <span className="wks-intake-chip"><Link2 size={11} aria-hidden="true" /> {g(`from.${row.item.source}`, { ref: row.item.ref || '' })}
                              <button type="button" className="wks-intake-chip-x" onClick={() => pickItem(i, '')}>{g('typeInstead')}</button>
                            </span>
                          ) : opts.length === 1 ? (
                            <button type="button" className="wks-intake-chip" onClick={() => pickItem(i, opts[0].id)}>{g('useItem', { item: g(`from.${opts[0].source}`, { ref: opts[0].ref || '' }) })}</button>
                          ) : <span className="wks-intake-note">{g('noOpenItems')}</span>
                        )}
                        {showErr && <span id={`${id}-e`} className="wks-intake-err">{g(`err.${err}`)}</span>}
                        {err === 'checking' && c.key === 'asset_no' && <span className="wks-intake-note">{g('err.checking')}</span>}
                      </td>
                    )
                  })}
                  <td className="wks-intake-act">
                    {out && <span className={`wks-chip is-${out.outcome}`}>{g(`out.${out.outcome}`)}</span>}
                    {!empty && (
                      <button type="button" className="cc-btn-ghost wks-tap" onClick={() => removeRow(i)} aria-label={g('remove', { n: i + 1 })}>
                        <Trash2 size={14} aria-hidden="true" />
                      </button>
                    )}
                  </td>
                </tr>
              )
            })}
          </tbody>
        </table>
      </div>
    </div>
  )
}
