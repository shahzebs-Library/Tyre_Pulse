import { useEffect, useState } from 'react'
import { UserCheck, CheckCircle2, XCircle, AlertTriangle, Clock } from 'lucide-react'
import { useAuth } from '../../contexts/AuthContext'
import { useLanguage } from '../../contexts/LanguageContext'
import { toUserMessage } from '../../lib/safeError'
import { decideHandoverReceipt, getMyLinkedDriverId, RECEIPT_REFUSAL_TEXT } from '../../lib/api/handoverReports'
import { hasFullHandoverColumns, validateReceiverDecision, decisionMeta } from '../../lib/handoverChecklist'

function fmtWhen(v) {
  if (!v) return ''
  const d = new Date(v)
  return Number.isNaN(d.getTime()) ? '' : d.toLocaleString()
}

const ELEVATED = new Set(['admin', 'manager', 'director'])
const REASONS = new Set(['forbidden', 'not_signed_yet', 'review_open_issues', 'reason_required', 'already_decided', 'not_found', 'invalid_decision'])

/**
 * The receiving driver accepts, accepts with notes, or refuses the vehicle.
 *
 * The server (decide_handover_receipt) is the authority: it checks the caller
 * is the receiver or a supervisor-level account, that a refusal has a reason,
 * and that the previous handover's open issues were reviewed. The gate here
 * only hides buttons whose only outcome is a refusal. Rows from a database
 * without the full-handover update render nothing; a missing RPC hides the
 * panel quietly.
 *
 * @param {{ handover: object, onDecided?: Function }} props
 */
export default function HandoverReceiptPanel({ handover, onDecided }) {
  const { t } = useLanguage()
  const h = (k, v) => t(`handover.receipt.${k}`, v)
  const { user, profile } = useAuth() || {}
  const [note, setNote] = useState('')
  const [reviewed, setReviewed] = useState(false)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const [hidden, setHidden] = useState(false)
  const [myDriverId, setMyDriverId] = useState(null)

  useEffect(() => {
    let alive = true
    getMyLinkedDriverId().then((id) => { if (alive) setMyDriverId(id) }).catch(() => {})
    return () => { alive = false }
  }, [])
  useEffect(() => { setNote(''); setReviewed(false); setError('') }, [handover?.id])

  if (!handover || hidden || !hasFullHandoverColumns(handover)) return null
  const decision = handover.receiver_decision || 'pending'
  const meta = decisionMeta(decision) || decisionMeta('pending')
  const uid = user?.id || profile?.id || null
  const role = String(profile?.role || '').toLowerCase()
  // Mirrors public.handover_is_receiver: the account that signed as receiver,
  // the account linked (driver_account_links) to the receiving driver, or a
  // supervisor-level account. to_driver_id is a drivers.id, never a user id.
  const isReceiver = (uid && handover.to_signed_by === uid)
    || (myDriverId && handover.to_driver_id && handover.to_driver_id === myDriverId)
  const allowed = isReceiver || ELEVATED.has(role) || profile?.is_super_admin === true
  // The server refuses a decision until the handing party has signed.
  const notSignedYet = !handover.from_signed_at
  const canDecide = decision === 'pending' && allowed && !notSignedYet
  const reasonText = (reason) => (REASONS.has(reason) ? h(`reasons.${reason}`) : (RECEIPT_REFUSAL_TEXT[reason] || h('cannotDecide')))
  const needsReview = !!handover.previous_handover_id

  const decide = async (choice) => {
    const errs = validateReceiverDecision(choice, note)
    if (needsReview && !reviewed) errs.push(h('reasons.review_open_issues'))
    if (errs.length) { setError(errs.join(' ')); return }
    setBusy(true); setError('')
    try {
      const res = await decideHandoverReceipt(handover.id, { decision: choice, note, reviewedOpenIssues: needsReview ? reviewed : true })
      if (res?.notAvailable) { setHidden(true); return }
      if (!res?.ok) { setError(reasonText(res?.reason)); return }
      onDecided?.(choice)
    } catch (err) {
      setError(toUserMessage(err, 'Could not record the decision.'))
    } finally {
      setBusy(false)
    }
  }

  return (
    <section className="cc-card vh-receipt" aria-labelledby={`vh-receipt-${handover.id}`} data-testid="handover-receipt">
      <header className="vh-receipt-head">
        <UserCheck size={16} aria-hidden="true" />
        <h3 id={`vh-receipt-${handover.id}`}>{h('title')}</h3>
        <span className={`cc-pill ${meta.tone}`}>{h(`statuses.${decision}`)}</span>
      </header>
      {decision !== 'pending' ? (
        <div className="vh-receipt-body">
          {handover.receiver_note && <p className="vh-review-notes">{handover.receiver_note}</p>}
          {handover.receiver_decided_at && <p className="vh-hint">{h('decidedAt', { when: fmtWhen(handover.receiver_decided_at) })}</p>}
        </div>
      ) : (
        <div className="vh-receipt-body">
          <p className="vh-hint">{h('waitingHint')}</p>
          {handover.accept_due_at && <p className="vh-hint"><Clock size={12} aria-hidden="true" /> {h('dueBy', { when: fmtWhen(handover.accept_due_at) })}</p>}
          {canDecide ? (
            <>
              <label className="cc-field">
                <span>{h('note')}</span>
                <textarea className="vh-input vh-textarea" value={note} maxLength={2000} placeholder={h('notePh')} onChange={(e) => setNote(e.target.value)} />
              </label>
              {needsReview && (
                <label className="vh-check">
                  <input type="checkbox" checked={reviewed} onChange={(e) => setReviewed(e.target.checked)} /> {h('reviewed')}
                </label>
              )}
              <div className="vh-actions vh-receipt-actions">
                <button type="button" className="cc-btn-primary" onClick={() => decide('accepted')} disabled={busy}><CheckCircle2 size={14} aria-hidden="true" /> {busy ? h('saving') : h('accept')}</button>
                <button type="button" className="cc-btn-ghost" onClick={() => decide('accepted_with_notes')} disabled={busy}>{h('acceptNotes')}</button>
                <button type="button" className="cc-btn-ghost vh-danger" onClick={() => decide('refused')} disabled={busy}><XCircle size={14} aria-hidden="true" /> {h('refuse')}</button>
              </div>
            </>
          ) : <p className="vh-note">{allowed && notSignedYet ? h('reasons.not_signed_yet') : h('cannotDecide')}</p>}
          {error && <p className="vh-error" role="alert"><AlertTriangle size={14} aria-hidden="true" /> {error}</p>}
        </div>
      )}
    </section>
  )
}
