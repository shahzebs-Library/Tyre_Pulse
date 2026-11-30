import { useEffect, useState } from 'react'
import Modal from '../ui/Modal'
import { useLanguage } from '../../contexts/LanguageContext'
import { listWashCorrections, verifyWashRecord } from '../../lib/api/washRecords'
import { canVerifyWash, nextWashDueOf } from '../../lib/washVerification'
import { resolveStorageUrl } from '../../lib/storageRefs'
import { safeImageSrc } from '../../lib/safeUrl'
import { washEntryPerson, washLabel } from '../../lib/washLabels'

const AREA_KEYS = { exterior: 'areaExterior', engine_bay: 'areaEngineBay', undercarriage: 'areaUndercarriage', cabin: 'areaCabin', tyres_rims: 'areaTyres', drum_hopper: 'areaDrum', steam: 'areaSteam' }
const VIEW_KEYS = { front: 'sideFront', left: 'sideLeft', rear: 'sideRear', right: 'sideRight', top: 'sideTop' }
const hasValue = (v) => v !== null && v !== undefined && String(v).trim() !== ''

/** "Before · 2026-11-27 09:01 · 24.71360, 46.67530" for one photo_evidence entry. */
function photoStamp(e, t) {
  if (!e) return t('washing.viewer.noStamp')
  const time = String(e.taken_at || '').replace('T', ' ').slice(0, 16)
  const gps = Number.isFinite(e.lat) && Number.isFinite(e.lng) ? `${e.lat.toFixed(5)}, ${e.lng.toFixed(5)}` : t('washing.viewer.noGps')
  return `${e.stage === 'after' ? t('washing.viewer.after') : t('washing.viewer.before')} · ${time} · ${gps}`
}

/** The one-line verification status, translated (mirrors washVerification.verificationLine). */
function verificationText(row, verifierName, t) {
  switch (row?.verification_status) {
    case 'pending': return t('washing.viewer.pending')
    case 'verified': {
      const name = verifierName || t('washing.viewer.aSupervisor')
      return row.verified_at
        ? t('washing.viewer.verifiedByOn', { name, date: String(row.verified_at).replace('T', ' ').slice(0, 16) })
        : t('washing.viewer.verifiedBy', { name })
    }
    case 'not_required': return t('washing.viewer.notRequired')
    default: return t('washing.viewer.notSetUp')
  }
}

/**
 * Read-only wash record for auditors. The one action is a supervisor's
 * verification (verify_wash_record RPC): never by the person who logged the
 * wash, and a supervisor's own entry needs none. Mirrors the phone viewer.
 *
 * A wash is the whole vehicle, done in house at no charge: Area and Bay are
 * shown only when an older record actually carries a value, and cost is never
 * shown.
 */
export default function WashRecordViewer({ row, onClose, profile = null, isSuperAdmin = false, verifierName = null, onVerified }) {
  const { t } = useLanguage()
  const [note, setNote] = useState(''), [verifying, setVerifying] = useState(false), [verifyError, setVerifyError] = useState(''), [verifiedHere, setVerifiedHere] = useState(false)
  const [history, setHistory] = useState([]), [error, setError] = useState(''), [loading, setLoading] = useState(true)
  const [photos, setPhotos] = useState([])
  useEffect(() => {
    let live = true
    setHistory([]); setError(''); setLoading(true); setPhotos([]); setNote(''); setVerifyError(''); setVerifiedHere(false)
    if (!row) return () => { live = false }
    listWashCorrections(row.id).then(data => { if (live) setHistory(data) }).catch(() => { if (live) setError('history') }).finally(() => { if (live) setLoading(false) })
    // Photos are stored as tp-storage:// refs (or legacy paths); resolveStorageUrl
    // turns each into a short-lived signed URL for the private bucket.
    Promise.all((row.photos || []).map(async ref => { try { return safeImageSrc(await resolveStorageUrl(ref)) } catch { return null } })).then(p => { if (live) setPhotos(p) })
    return () => { live = false }
  }, [row])
  if (!row) return null
  const details = row.wash_details
  const evidence = Array.isArray(details?.photo_evidence) ? details.photo_evidence : []
  const nextDue = nextWashDueOf(row)
  const status = verifiedHere ? 'verified' : row.verification_status
  const mayVerify = !verifiedHere && canVerifyWash(row, profile, isSuperAdmin)
  const ownPending = row.verification_status === 'pending' && profile?.id && row.created_by === profile.id
  async function verify() {
    setVerifying(true); setVerifyError('')
    try { await verifyWashRecord(row.id, note); setVerifiedHere(true); onVerified?.() }
    catch { setVerifyError(t('washing.viewer.verifyFailed')) }
    finally { setVerifying(false) }
  }
  const fields = [
    [t('washing.viewer.recordId'), row.id],
    [t('washing.viewer.enteredBy'), washEntryPerson(t, row)],
    [t('washing.viewer.username'), row.entry_username],
    [t('washing.viewer.receivedAt'), row.created_at],
    [t('washing.viewer.capturedAt'), row.captured_at],
    [t('washing.viewer.washedBy'), row.washed_by],
    [t('washing.viewer.washType'), washLabel(t, 'types', row.wash_type)],
    [t('washing.viewer.site'), row.site],
    // Not asked any more: show only when an older record carries a value.
    ...(hasValue(row.area) ? [[t('washing.viewer.area'), row.area]] : []),
    ...(hasValue(row.bay) ? [[t('washing.viewer.bay'), row.bay]] : []),
    [t('washing.viewer.completedAt'), row.completed_at],
    [t('washing.viewer.completedBy'), row.completed_by],
    [t('washing.viewer.sides'), (details?.views || []).map(v => (VIEW_KEYS[v] ? t(`washing.viewer.${VIEW_KEYS[v]}`) : v)).join(', ')],
    [t('washing.viewer.areas'), (details?.areas || []).map(a => (AREA_KEYS[a] ? t(`washing.viewer.${AREA_KEYS[a]}`) : a)).join(', ')],
  ]
  const statusText = row.status ? washLabel(t, 'status', row.status) : t('washing.common.notRecorded')
  return <Modal open onClose={onClose} title={t('washing.viewer.title', { asset: row.asset_no })} subtitle={`${row.wash_date || ''} · ${statusText}`} size="lg">
    <div className="space-y-5">
      <p className="text-xs rounded border border-[var(--input-border)] p-2">{t('washing.viewer.immutable')}</p>
      <section aria-label={t('washing.viewer.check')} className={`rounded border p-3 ${status === 'pending' ? 'border-amber-500' : status ? 'border-emerald-500' : 'border-[var(--input-border)]'}`}>
        <h3 className="font-semibold">{t('washing.viewer.check')}</h3>
        <p className="text-sm" data-testid="wash-verification">{verifiedHere ? t('washing.viewer.verifiedHere') : verificationText(row, verifierName, t)}</p>
        {status === 'verified' && !verifiedHere && row.verification_note && <p className="text-xs">{row.verification_note}</p>}
        {ownPending && <p className="text-xs text-[var(--text-muted)]">{t('washing.viewer.ownPending')}</p>}
        {mayVerify && <div className="mt-2 flex flex-wrap gap-2 items-end">
          <label className="text-xs flex-1 min-w-[12rem]">{t('washing.viewer.noteOptional')}<input className="input w-full" maxLength={500} value={note} onChange={e => setNote(e.target.value)} /></label>
          <button className="btn-primary" disabled={verifying} onClick={verify}>{verifying ? t('washing.viewer.verifying') : t('washing.viewer.verify')}</button>
        </div>}
        {verifyError && <p role="alert" className="text-sm text-red-500">{verifyError}</p>}
      </section>
      {nextDue && <p className="text-sm font-semibold" data-testid="wash-next-due">{t('washing.viewer.nextDue', { date: nextDue })}</p>}
      <dl className="grid sm:grid-cols-2 gap-3">{fields.map(([label, value]) => <div key={label}><dt className="text-xs text-[var(--text-muted)]">{label}</dt><dd className="text-sm break-words"><bdi>{value || t('washing.common.notRecorded')}</bdi></dd></div>)}</dl>
      <section><h3 className="font-semibold mb-2">{t('washing.viewer.chemicals')}</h3>
        <p>{details?.chemical_status === 'none' ? t('washing.details.none') : details?.chemical_status === 'used' ? '' : t('washing.common.notRecorded')}</p>
        {(details?.chemicals || []).map((c, i) => <div key={i} className="border-b border-[var(--input-border)] py-2"><strong>{c.name}</strong><p className="text-sm">{[c.manufacturer, [c.quantity, c.unit].filter(Boolean).join(' '), c.dilution && t('washing.viewer.dilution', { value: c.dilution })].filter(Boolean).join(' · ')}</p>{/^https:\/\/\S+$/.test(c.sds_url || '') && <a className="text-blue-400 underline" href={c.sds_url} target="_blank" rel="noreferrer">{t('washing.viewer.sdsLink')}</a>}</div>)}
      </section>
      <section><h3 className="font-semibold mb-2">{t('washing.viewer.photos')}</h3>{!row.photos?.length && <p>{t('washing.viewer.noPhotos')}</p>}<div className="grid sm:grid-cols-2 gap-3">{photos.map((url, i) => <figure key={i}>{url ? <a href={url} target="_blank" rel="noreferrer"><img src={url} alt={t('washing.viewer.attachment', { n: i + 1 })} className="w-full rounded object-contain max-h-72" /></a> : <p>{t('washing.viewer.unavailable', { n: i + 1 })}</p>}{evidence.length > 0 && <figcaption className="text-xs text-[var(--text-muted)]"><bdi>{photoStamp(evidence.find(e => e.index === i), t)}</bdi></figcaption>}</figure>)}</div></section>
      {row.notes && <section><h3 className="font-semibold">{t('washing.viewer.notes')}</h3><p className="whitespace-pre-wrap">{row.notes}</p></section>}
      <section><h3 className="font-semibold mb-2">{t('washing.viewer.history')}</h3>{loading ? <p>{t('washing.viewer.historyLoading')}</p> : error ? <p role="alert">{t('washing.viewer.historyError')}</p> : !history.length ? <p>{t('washing.viewer.historyNone')}</p> : history.map(h => <div key={h.id} className="py-2 border-b border-[var(--input-border)] text-sm break-words"><p>{h.field}: {h.old_value || t('washing.common.blank')} → {h.new_value || t('washing.common.blank')}</p><p>{h.reason} · {h.corrected_at} · {h.corrected_by}</p></div>)}</section>
    </div>
  </Modal>
}
