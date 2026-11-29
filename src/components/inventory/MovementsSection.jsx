/**
 * Movements: the append-only ledger. Rows are never edited or deleted; a
 * mistake is corrected by a REVERSAL movement that points at the original
 * (`reverses_movement_id`), posted by the inv_reverse_movement RPC.
 */
import { useState } from 'react'
import { Undo2 } from 'lucide-react'
import Modal from '../ui/Modal'
import { useLanguage } from '../../contexts/LanguageContext'
import { listMovements, reverseMovement, newIdempotencyKey, listEntryCorrections, decideEntryCorrection } from '../../lib/api/inventory'
import { formatMoney, formatQty } from '../../lib/inventory/inventoryMoney'
import { toUserMessage } from '../../lib/inventory/errorText'
import { useInvQuery, useHubTab, PagedTable, SearchBox, Field, ErrorNote, StatusPill, NotSetUp, fmtDateTime } from './InvUi'
import { Tabs } from '../commandCenter/kit'
import { TransfersPanel } from './StockFlows'
import DateField from '../ui/DateField'

export const MOVEMENT_FILTER_TYPES = [
  'receipt', 'issue', 'return', 'transfer_out', 'transfer_in', 'adjustment_up', 'adjustment_down',
  'count_adjustment', 'opening_balance', 'scrap', 'reservation', 'release', 'reversal',
]

const inflow = new Set(['receipt', 'return', 'transfer_in', 'adjustment_up', 'opening_balance'])

function LedgerPanel({ scope, can }) {
  const { t } = useLanguage()
  const [page, setPage] = useState(0)
  const [pageSize, setPageSize] = useState(25)
  const [type, setType] = useState('all')
  const [from, setFrom] = useState('')
  const [to, setTo] = useState('')
  const [search, setSearch] = useState('')
  const [reversing, setReversing] = useState(null)
  const [busy, setBusy] = useState(false)
  const [err, setErr] = useState('')
  const showValue = can('view_value')
  const canReverse = can('adjustment_approve')

  const q = useInvQuery(() => listMovements({ ...scope, page, pageSize, type, from, to, search }),
    [scope.country, scope.site, page, pageSize, type, from, to, search])
  const reset = (fn) => (v) => { fn(v); setPage(0) }

  const columns = [
    { key: 'posted_at', header: t('inventory.movements.posted'), cell: (m) => fmtDateTime(m.posted_at || m.created_at) },
    { key: 'movement_type', header: t('inventory.movements.type'), cell: (m) => (
      <StatusPill value={m.movement_type} tone={m.reverses_movement_id ? 'muted' : inflow.has(m.movement_type) ? 'good' : 'warning'} />
    ) },
    { key: 'item_code', header: t('inventory.common.item'), cell: (m) => m.item_code || <span className="cc-na">{t('wmsfloor.common.na')}</span> },
    { key: 'location_code', header: t('inventory.common.location'), cell: (m) => m.location_code || m.site || <span className="cc-na">{t('wmsfloor.common.na')}</span> },
    { key: 'qty_change', header: t('inventory.movements.qty'), numeric: true, cell: (m) => <span className="inv-num">{Number(m.qty_change) > 0 ? '+' : ''}{formatQty(m.qty_change)}</span> },
    { key: 'qty_after', header: t('inventory.movements.after'), numeric: true, cell: (m) => <span className="inv-num">{formatQty(m.qty_after)}</span> },
    ...(showValue ? [{ key: 'value_change', header: t('inventory.movements.value'), numeric: true, cell: (m) => formatMoney(m.value_change, m.currency) }] : []),
    { key: 'source', header: t('inventory.movements.source'), cell: (m) => [m.source_doc_type, m.source_doc_id || m.reference_no].filter(Boolean).join(' ') || <span className="cc-na">{t('wmsfloor.common.na')}</span> },
    { key: 'reason', header: t('inventory.movements.reason'), cell: (m) => m.reason || <span className="cc-na">{t('wmsfloor.common.na')}</span> },
    ...(canReverse ? [{ key: 'act', header: '', sortable: false, cell: (m) => (m.reverses_movement_id ? null : (
      <button type="button" className="cc-icon-btn" aria-label={t('inventory.movements.reverse')} title={t('inventory.movements.reverse')}
        onClick={(e) => { e.stopPropagation(); setErr(''); setReversing({ m, reason: '', key: newIdempotencyKey() }) }}>
        <Undo2 size={14} aria-hidden="true" />
      </button>
    )) }] : []),
  ]

  const confirmReverse = async () => {
    if (!reversing.reason.trim()) { setErr(t('inventory.movements.reasonRequired')); return }
    setBusy(true); setErr('')
    try {
      await reverseMovement({ movementId: reversing.m.id, reason: reversing.reason.trim() }, reversing.key)
      setReversing(null); q.retry()
    } catch (e) { setErr(toUserMessage(e)) } finally { setBusy(false) }
  }

  return (
    <div className="inv-hub">
      <div className="cc-filters">
        <SearchBox value={search} onChange={reset(setSearch)} placeholder={t('inventory.movements.search')} />
        <label className="cc-field">
          <span>{t('inventory.movements.type')}</span>
          <select className="cc-select" value={type} onChange={(e) => reset(setType)(e.target.value)}>
            <option value="all">{t('inventory.common.all')}</option>
            {MOVEMENT_FILTER_TYPES.map((ty) => <option key={ty} value={ty}>{ty.replace(/_/g, ' ')}</option>)}
          </select>
        </label>
        <label className="cc-field"><span>{t('inventory.common.from')}</span><DateField value={from} onChange={reset(setFrom)} /></label>
        <label className="cc-field"><span>{t('inventory.common.to')}</span><DateField value={to} onChange={reset(setTo)} /></label>
      </div>
      <p className="cc-card-sub">{t('inventory.movements.appendOnly')}</p>
      <PagedTable query={q} columns={columns} page={page} pageSize={pageSize} onPage={setPage}
        onPageSize={(s) => { setPageSize(s); setPage(0) }} empty={t('inventory.movements.empty')}
        what={t('inventory.objects.ledger')} noun={t('inventory.movements.noun')} />

      <Modal className="cc inv-panel" open={!!reversing} onClose={() => !busy && setReversing(null)} size="sm" title={t('inventory.movements.reverseTitle')}
        footer={(
          <div className="inv-actions">
            <button type="button" className="cc-btn-ghost" onClick={() => setReversing(null)} disabled={busy}>{t('inventory.actions.cancel')}</button>
            <button type="button" className="cc-btn-primary" onClick={confirmReverse} disabled={busy}>{busy ? t('inventory.actions.saving') : t('inventory.movements.reverse')}</button>
          </div>
        )}>
        <p className="cc-card-sub">{t('inventory.movements.reverseBody')}</p>
        <Field label={t('inventory.movements.reason')} full>
          <textarea className="inv-input" value={reversing?.reason || ''} maxLength={500}
            onChange={(e) => setReversing((r) => ({ ...r, reason: e.target.value }))} />
        </Field>
        {err && <ErrorNote error={err} />}
      </Modal>
    </div>
  )
}

const CORRECTION_TONE = { submitted: 'warning', approved: 'good', rejected: 'bad', cancelled: 'muted' }

/**
 * Correction requests sent from the phone on a count line or a movement. The
 * person who recorded the entry asks; a DIFFERENT approver decides here. A
 * decision records the answer only: the stock is then corrected by recount,
 * discrepancy review or a reversal, so nobody edits their own entry.
 */
function CorrectionRequestsPanel({ scope, can, userId }) {
  const { t } = useLanguage()
  const k = (key, vars) => t(`inventory.entryCorrections.${key}`, vars)
  const [page, setPage] = useState(0)
  const [pageSize, setPageSize] = useState(25)
  const [status, setStatus] = useState('submitted')
  const [deciding, setDeciding] = useState(null)
  const [busy, setBusy] = useState(false)
  const [err, setErr] = useState('')
  const canDecide = can('adjustment_approve')
  const q = useInvQuery(() => listEntryCorrections({ ...scope, page, pageSize, status }),
    [scope.country, scope.site, page, pageSize, status])

  if (q.data?.status === 'not_provisioned') return <NotSetUp what={k('title')} />

  const columns = [
    { key: 'requested_at', header: k('requested'), cell: (r) => fmtDateTime(r.requested_at) },
    { key: 'target_kind', header: k('entry'), cell: (r) => k(`kind.${r.target_kind}`) },
    { key: 'site', header: t('inventory.common.location'), cell: (r) => r.site || <span className="cc-na">{t('wmsfloor.common.na')}</span> },
    { key: 'recorded_qty', header: k('recorded'), numeric: true, cell: (r) => (r.recorded_qty == null ? <span className="cc-na">{t('wmsfloor.common.na')}</span> : formatQty(r.recorded_qty)) },
    { key: 'proposed_qty', header: k('proposed'), numeric: true, cell: (r) => (r.proposed_qty == null ? <span className="cc-na">{t('wmsfloor.common.na')}</span> : formatQty(r.proposed_qty)) },
    { key: 'reason', header: t('inventory.movements.reason'), cell: (r) => r.reason },
    { key: 'status', header: t('inventory.common.status'), cell: (r) => <StatusPill value={r.status} tone={CORRECTION_TONE[r.status]} label={k(`status.${r.status}`)} /> },
    ...(canDecide ? [{ key: 'act', header: '', sortable: false, cell: (r) => (r.status !== 'submitted' ? null
      : r.requested_by === userId ? <span className="cc-card-sub">{k('own')}</span> : (
        <button type="button" className="cc-btn-ghost" onClick={() => { setErr(''); setDeciding({ r, note: '', key: newIdempotencyKey() }) }}>
          {k('decide')}
        </button>
      )) }] : []),
  ]

  const decide = async (decision) => {
    if (decision === 'reject' && !deciding.note.trim()) { setErr(k('noteRequired')); return }
    setBusy(true); setErr('')
    try {
      await decideEntryCorrection({ id: deciding.r.id, decision, note: deciding.note.trim() }, deciding.key)
      setDeciding(null); q.retry()
    } catch (e) { setErr(toUserMessage(e)) } finally { setBusy(false) }
  }

  return (
    <div className="inv-hub">
      <div className="cc-filters">
        <label className="cc-field">
          <span>{t('inventory.common.status')}</span>
          <select className="cc-select" value={status} onChange={(e) => { setStatus(e.target.value); setPage(0) }}>
            {['submitted', 'approved', 'rejected', 'cancelled', 'all'].map((s) => (
              <option key={s} value={s}>{s === 'all' ? t('inventory.common.all') : k(`status.${s}`)}</option>
            ))}
          </select>
        </label>
      </div>
      <p className="cc-card-sub">{k('intro')}</p>
      <PagedTable query={q} columns={columns} page={page} pageSize={pageSize} onPage={setPage}
        onPageSize={(s) => { setPageSize(s); setPage(0) }} empty={k('empty')}
        what={k('title')} noun={k('noun')} />
      <Modal className="cc inv-panel" open={!!deciding} onClose={() => !busy && setDeciding(null)} size="sm" title={k('decideTitle')}
        footer={(
          <div className="inv-actions">
            <button type="button" className="cc-btn-ghost" onClick={() => setDeciding(null)} disabled={busy}>{t('inventory.actions.cancel')}</button>
            <button type="button" className="cc-btn-ghost" onClick={() => decide('reject')} disabled={busy}>{k('reject')}</button>
            <button type="button" className="cc-btn-primary" onClick={() => decide('approve')} disabled={busy}>{k('accept')}</button>
          </div>
        )}>
        <p className="cc-card-sub">{k('decideBody')}</p>
        {deciding && <p>{deciding.r.reason}</p>}
        <Field label={k('note')} full>
          <textarea className="inv-input" value={deciding?.note || ''} maxLength={1000}
            onChange={(e) => setDeciding((d) => ({ ...d, note: e.target.value }))} />
        </Field>
        {err && <ErrorNote error={err} />}
      </Modal>
    </div>
  )
}

/** Movements: the ledger and the transfers that move stock between locations. */
export default function MovementsSection(props) {
  const { t } = useLanguage()
  const [tab, setTab] = useHubTab(props.tab, props.onTab, ['ledger', 'transfers', 'corrections'], 'ledger')
  return (
    <div className="inv-hub">
      <Tabs label={t('inventory.sections.movements')} value={tab} onChange={setTab} tabs={[
        { key: 'ledger', label: t('inventory.flows.tabs.ledger') },
        { key: 'transfers', label: t('inventory.flows.tabs.transfers') },
        { key: 'corrections', label: t('inventory.entryCorrections.tab') },
      ]} />
      {tab === 'ledger' ? <LedgerPanel {...props} />
        : tab === 'corrections' ? <CorrectionRequestsPanel {...props} />
          : <TransfersPanel {...props} />}
    </div>
  )
}
