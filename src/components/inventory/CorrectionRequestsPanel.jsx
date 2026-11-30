/**
 * Stock correction requests (per location), the approver's tab.
 *
 * Sent from the phone by the person who counted a location, with photos. A
 * DIFFERENT person holding `adjustment_approve` decides; approving posts the
 * ledger movement(s) server side (inv_entry_correction_decide). The server
 * refuses a stale request ("Stock changed since this request, ask for a
 * recount.") and that sentence is shown as written, with a plain hint.
 *
 * Cards rather than a wide table so a request reads on a 390 px phone.
 */
import { useState } from 'react'
import { MapPin, ArrowRight, User } from 'lucide-react'
import Modal from '../ui/Modal'
import { Pager } from '../commandCenter/kit'
import { useLanguage } from '../../contexts/LanguageContext'
import { listEntryCorrections, decideEntryCorrection, newIdempotencyKey } from '../../lib/api/inventory'
import { formatQty } from '../../lib/inventory/inventoryMoney'
import { toUserMessage } from '../../lib/inventory/errorText'
import { correctionDiff, diffTone, correctionPhotoRefs, canDecideCorrection, CORRECTION_STATUSES } from '../../lib/inventory/stockCorrections'
import { useInvQuery, Field, ErrorNote, StatusPill, NotSetUp, Note, fmtDateTime } from './InvUi'
import StoragePhotoThumbs from './StoragePhotoThumbs'
import './inventory.css'

export const CORRECTION_TONE = { submitted: 'warning', approved: 'good', rejected: 'bad', cancelled: 'muted' }

const DIFF_COLOR = { good: 'var(--cc-green)', bad: 'var(--cc-red)', muted: 'var(--cc-ink-3)' }

// Unicode isolate so an Arabic name does not reorder the date beside it.
const iso = (v) => `\u2068${v}\u2069`

const locLabel = (code, name) => [code, name && name !== code ? name : null].filter(Boolean).join(' ')

/** One request as a card. `action` is the decide control (or nothing). */
export function CorrectionCard({ r, action, showItem = true }) {
  const { t } = useLanguage()
  const k = (key, vars) => t(`inventory.entryCorrections.${key}`, vars)
  const diff = correctionDiff(r)
  const tone = diffTone(diff)
  const refs = correctionPhotoRefs(r.photos)
  const where = locLabel(r.location_code, r.location_name)
  const reasonLabel = r.reason_code ? k(`reasons.${r.reason_code}`) : ''
  return (
    <article className="inv-corr-card">
      <header className="inv-corr-head">
        <div style={{ minWidth: 0 }}>
          {showItem && (
            <div className="inv-corr-item" dir="auto">
              {[r.item_code, r.item_name].filter(Boolean).join(' · ') || t('inventory.common.item')}
            </div>
          )}
          <div className="inv-corr-where">
            <MapPin size={13} aria-hidden="true" />
            <span dir="auto">{[r.site, where].filter(Boolean).join(' · ') || k('location')}</span>
          </div>
        </div>
        <StatusPill value={r.status} tone={CORRECTION_TONE[r.status]} label={k(`status.${r.status}`)} />
      </header>

      <dl className="inv-corr-qty">
        <div><dt>{k('current')}</dt><dd className="inv-num">{r.current_qty == null ? '-' : formatQty(r.current_qty)}</dd></div>
        <div><dt>{k('proposed')}</dt><dd className="inv-num">{r.proposed_qty == null ? '-' : formatQty(r.proposed_qty)}</dd></div>
        <div>
          <dt>{k('difference')}</dt>
          <dd className="inv-num" style={{ color: DIFF_COLOR[tone], fontWeight: 700 }} dir="ltr">
            {diff == null ? '-' : `${diff > 0 ? '+' : ''}${formatQty(diff)}`}
          </dd>
        </div>
      </dl>

      {r.move_to_location_id && (
        <p className="inv-corr-move">
          <ArrowRight size={13} aria-hidden="true" className="rtl-flip" />
          <span>{k('moveLine', { qty: formatQty(r.move_qty), location: locLabel(r.move_to_code, r.move_to_name) || k('location') })}</span>
        </p>
      )}

      <p className="inv-corr-reason">
        <strong>{reasonLabel}</strong>
        {r.reason ? <>{reasonLabel ? ': ' : ''}<bdi>{r.reason}</bdi></> : null}
      </p>

      <div className="inv-corr-photos">
        {refs.length
          ? <StoragePhotoThumbs refs={refs} size={56} label={k('photos')} />
          : <span className="cc-card-sub">{k('noPhotos')}</span>}
      </div>

      <footer className="inv-corr-foot">
        <span className="cc-card-sub">
          <User size={12} aria-hidden="true" /> {k('requestedBy', { name: iso(r.requested_by_name || k('unknownPerson')) })} · <bdi>{fmtDateTime(r.requested_at)}</bdi>
        </span>
        {r.decided_at && (
          <span className="cc-card-sub">
            {k('decidedBy', { name: iso(r.decided_by_name || k('unknownPerson')) })} · <bdi>{fmtDateTime(r.decided_at)}</bdi>
            {r.decision_note ? <> · <span dir="auto">{r.decision_note}</span></> : null}
          </span>
        )}
        {action}
      </footer>
    </article>
  )
}

export default function CorrectionRequestsPanel({ scope = {}, can = () => false, userId }) {
  const { t } = useLanguage()
  const k = (key, vars) => t(`inventory.entryCorrections.${key}`, vars)
  const [page, setPage] = useState(0)
  const [pageSize, setPageSize] = useState(25)
  const [status, setStatus] = useState('submitted')
  const [deciding, setDeciding] = useState(null)
  const [busy, setBusy] = useState(false)
  const [err, setErr] = useState(null)
  const canApprove = can('adjustment_approve')
  const q = useInvQuery(() => listEntryCorrections({ ...scope, page, pageSize, status }),
    [scope.country, scope.site, page, pageSize, status])

  if (q.data?.status === 'not_provisioned') return <NotSetUp what={k('title')} />

  const decide = async (decision) => {
    if (decision === 'reject' && !deciding.note.trim()) { setErr({ text: k('noteRequired') }); return }
    setBusy(true); setErr(null)
    try {
      await decideEntryCorrection({ id: deciding.r.id, decision, note: deciding.note.trim() }, deciding.key)
      setDeciding(null); q.retry()
    } catch (e) {
      const code = String(e?.cause?.code || e?.code || '')
      setErr({ text: toUserMessage(e), stale: code === 'PT409' || /stock changed since/i.test(String(e?.message || '')) })
    } finally { setBusy(false) }
  }

  const actionFor = (r) => {
    if (r.status !== 'submitted') return null
    if (r.mine || (userId && r.requested_by === userId)) return <span className="cc-pill muted">{k('own')}</span>
    if (!canApprove) return <span className="cc-card-sub">{k('noRight')}</span>
    if (!canDecideCorrection(r, { canApprove, userId })) return null
    return (
      <button type="button" className="cc-btn-primary inv-corr-decide"
        onClick={() => { setErr(null); setDeciding({ r, note: '', key: newIdempotencyKey() }) }}>
        {k('decide')}
      </button>
    )
  }

  const rows = q.data?.rows || []
  return (
    <div className="inv-hub">
      <div className="cc-filters">
        <label className="cc-field">
          <span>{t('inventory.common.status')}</span>
          <select className="cc-select" value={status} onChange={(e) => { setStatus(e.target.value); setPage(0) }}>
            {[...CORRECTION_STATUSES, 'all'].map((s) => (
              <option key={s} value={s}>{s === 'all' ? t('inventory.common.all') : k(`status.${s}`)}</option>
            ))}
          </select>
        </label>
      </div>
      <p className="cc-card-sub">{k('intro')}</p>
      {q.error && <ErrorNote error={q.error} onRetry={q.retry} />}
      {!q.error && q.loading && !q.data && <p className="cc-card-sub" role="status">{k('loading')}</p>}
      {!q.error && q.data && rows.length === 0 && <Note>{k('empty')}</Note>}
      {rows.length > 0 && (
        <div className="inv-corr-list">
          {rows.map((r) => <CorrectionCard key={r.id} r={r} action={actionFor(r)} />)}
        </div>
      )}
      {(q.data?.total ?? 0) > 0 && (
        <Pager page={page} pageSize={pageSize} total={q.data.total} onPage={setPage}
          onPageSize={(s) => { setPageSize(s); setPage(0) }} sizes={[25, 50, 100, 200]} noun={k('noun')} />
      )}

      <Modal className="cc inv-panel" open={!!deciding} onClose={() => !busy && setDeciding(null)} size="md" title={k('decideTitle')}
        footer={(
          <div className="inv-actions">
            <button type="button" className="cc-btn-ghost" onClick={() => setDeciding(null)} disabled={busy}>{t('inventory.actions.cancel')}</button>
            <button type="button" className="cc-btn-ghost" onClick={() => decide('reject')} disabled={busy}>{k('reject')}</button>
            <button type="button" className="cc-btn-primary" onClick={() => decide('approve')} disabled={busy}>
              {busy ? t('inventory.actions.saving') : k('approve')}
            </button>
          </div>
        )}>
        <p className="cc-card-sub">{k('decideBody')}</p>
        {deciding && <CorrectionCard r={deciding.r} />}
        <Field label={k('note')} full>
          <textarea className="inv-input" value={deciding?.note || ''} maxLength={1000}
            onChange={(e) => setDeciding((d) => ({ ...d, note: e.target.value }))} />
        </Field>
        {err && <ErrorNote error={err.stale ? `${err.text} ${k('staleHint')}` : err.text} />}
      </Modal>
    </div>
  )
}
