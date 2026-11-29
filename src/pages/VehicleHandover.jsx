/**
 * VehicleHandover (route /vehicle-handover, also reached as /handovers) -
 * Vehicle Handover, rebuilt on the shared page kit to the owner's reference
 * design: a 5-step handover wizard (Vehicle Details, Condition Check, Photos &
 * Notes, Signatures, Complete) with the handover register beside it.
 *
 * Runs on the `handover_reports` table (V181). Damage markers placed on the
 * asset's own five-view picture are stored in
 * the existing `damages` jsonb (one entry per marker; older per-side entries
 * still read), so the damage roll-ups keep working. The drawn signature is saved as the same SVG
 * markup the field app stores. Engine hours, the driver's contact number and
 * the previous readings are context only: there is no column for them on a
 * handover, so they are shown, never saved.
 *
 * Kept from the previous page: register with filters, KPIs, monthly trend,
 * condition mix, vehicles still out, damage leaders, edit and delete, Excel and
 * PDF export of the filtered set, loading / error+Retry / not-provisioned states.
 * Pure wizard logic: src/lib/vehicleHandoverView.js. Register analytics:
 * src/lib/vehicleHandoverAnalytics.js.
 */
import { useState, useEffect, useMemo, useCallback, useRef } from 'react'
import { useSearchParams } from 'react-router-dom'
import {
  Chart as ChartJS, BarElement, CategoryScale, LinearScale, Tooltip, Legend,
} from 'chart.js'
import { Bar } from 'react-chartjs-2'
import {
  ClipboardCheck, LogOut, LogIn, ShieldAlert, X, Plus, Pencil, Trash2, Eye,
  AlertTriangle, Users, FileSpreadsheet, FileText, RefreshCw, Fuel, Car, Check,
  Search, Gauge, ArrowRight, ArrowLeft, CheckCircle2, Camera, PenLine, Truck,
  FileCheck2, Package, History, Droplet, Clock, Sun, Moon, Wrench, Warehouse,
  ArrowLeftRight, UserCheck, Repeat, MapPin,
} from 'lucide-react'
import { useLanguage } from '../contexts/LanguageContext'
import HandoverReceiptPanel from '../components/handover/HandoverReceiptPanel'
import Modal from '../components/ui/Modal'
import SignatureCapture from '../components/checklist/SignatureCapture'
import SignatureView from '../components/checklist/SignatureView'
import HandoverDamageMarker from '../components/handover/HandoverDamageMarker'
import HandoverSignOffPanel from '../components/handover/HandoverSignOffPanel'
import HandoverAuthorizationPanel from '../components/handover/HandoverAuthorizationPanel'
import HandoverLocation from '../components/handover/HandoverLocation'
import useHandoverArtwork from '../components/handover/useHandoverArtwork'
import {
  Card, Kpi, PageHero, Donut, KitTable, Tabs, VehicleThumb, fmtInt,
} from '../components/commandCenter/kit'
import { useSettings } from '../contexts/SettingsContext'
import { useTenant } from '../contexts/TenantContext'
import {
  listHandoverReports, getHandoverReport, createHandoverReport, updateHandoverReport, deleteHandoverReport,
  listHandoverDrivers, uploadHandoverPhoto, signHandover, getMyLinkedDriverId,
  getVehicleOpenHandoverIssues,
} from '../lib/api/handoverReports'
import {
  NEW_HANDOVER_TYPES, HANDOVER_TYPES as ALL_HANDOVER_TYPES, handoverTypeMeta, driverReceives, signersFor,
  SHIFTS, VEHICLE_CLASSES, vehicleClassFor, syncChecklist, CHECK_RESULTS,
  equipmentMeta, isExpired, checklistSummary, equipmentIssues, openIssuesFrom, defectsFromChecklist,
  meterWarnings, RECEIVER_DECISIONS, hasFullHandoverColumns, decisionMeta, DEFAULT_HANDOVER_TYPE,
} from '../lib/handoverChecklist'
import {
  partiesFor, captureLocation, locationArgs, isFrozen, PARTY_HANDING, PARTY_RECEIVING,
  wizardSigningModes, wizardSigningProblems, onBehalfPrompt, SIGN_ON_BEHALF, SIGN_BLOCKED,
  cannotSignNow, resolveHandoverSite,
} from '../lib/handoverAuthorization'
import { brandingForPdf } from '../lib/inspectionChecklistReport'
import { resolveStorageUrl, resolveStorageUrlMap } from '../lib/storageRefs'
import { statusSummary } from '../lib/handoverApproval'
import { getAssetMatches } from '../lib/api/assets'
import { listEngineHours } from '../lib/api/engineHours'
import { vehiclePhoto } from '../lib/vehiclePhoto'
import { damageCount } from '../lib/handoverReports'
import {
  HANDOVER_TYPE_LABEL, CONDITIONS, CONDITION_LABEL, CLEANLINESS, NOT_RATED,
  filterHandovers, handoverKpis, conditionMix, monthlyHandoverTrend, assetDamageLeaders,
  vehiclesStillOut, HANDOVER_EXPORT_COLUMNS, handoverExportRows,
} from '../lib/vehicleHandoverAnalytics'
import {
  WIZARD_STEPS, EMPTY_WIZARD, signatureProblems,
  latestHandoverFor, previousReadings, validateStep, firstInvalidStep, stepState,
  buildHandoverPayload, readingDeltas, driverOptions, matchDriver, num,
} from '../lib/vehicleHandoverView'
import { marksFromDamages, damagesFromMarks, handoverStemFor, handoverViewsFor } from '../lib/vehicleHandoverMarks'
import { exportHandoverPdf } from '../lib/vehicleHandoverPdf'
import { exportToExcel, exportToPdf, reportFileName, reportDateLabel } from '../lib/exportUtils'
import { safeImageSrc, safeHref } from '../lib/safeUrl'
import { toUserMessage } from '../lib/safeError'
import { isMissingRelation } from '../lib/api/_client'
import './VehicleHandover.css'

ChartJS.register(BarElement, CategoryScale, LinearScale, Tooltip, Legend)

const EMPTY_EDIT = {
  asset_no: '', report_no: '', handover_type: 'checkout', from_driver: '', to_driver: '',
  handover_at: '', odometer_km: '', fuel_level_pct: '', condition_rating: 'good',
  cleanliness: 'clean', signature_url: '', photo_url: '', notes: '',
}
const CONDITION_TONE = { excellent: 'good', good: 'good', fair: 'warn', poor: 'bad' }
const MIX_COLORS = ['#16a34a', '#22c55e', '#f59e0b', '#dc2626', '#94a3b8']
const isSvg = (v) => typeof v === 'string' && /^<svg[\s>]/i.test(v.trim())

const fmtFuel = (v) => (num(v) == null ? 'N/A' : `${num(v)}%`)
const fmtRate = (v) => (v == null ? 'N/A' : `${v}%`)
const cap = (s) => (s ? s.charAt(0).toUpperCase() + s.slice(1) : 'N/A')
function fmtDateTime(v) {
  if (!v) return 'N/A'
  const d = new Date(v)
  return Number.isNaN(d.getTime()) ? 'N/A' : d.toLocaleString()
}
function toLocalInput(v) {
  if (!v) return ''
  const d = new Date(v)
  if (Number.isNaN(d.getTime())) return ''
  return new Date(d.getTime() - d.getTimezoneOffset() * 60000).toISOString().slice(0, 16)
}

const TYPE_ICON = {
  checkout: LogOut, checkin: LogIn, shift_change: Repeat, reassignment: ArrowLeftRight,
  to_workshop: Wrench, from_workshop: Wrench, site_transfer: MapPin, yard_in: Warehouse, yard_out: Warehouse,
}
function TypePill({ type, label }) {
  if (!HANDOVER_TYPE_LABEL[type]) return <span className="cc-na">N/A</span>
  const Icon = TYPE_ICON[type] || ClipboardCheck
  return <span className={`cc-pill ${driverReceives(type) ? 'warn' : 'info'}`}><Icon size={11} aria-hidden="true" /> {label || HANDOVER_TYPE_LABEL[type]}</span>
}
function DecisionPill({ row, label }) {
  if (!hasFullHandoverColumns(row)) return <span className="cc-na">N/A</span>
  const meta = decisionMeta(row.receiver_decision || 'pending')
  return <span className={`cc-pill ${meta.tone}`}>{label}</span>
}
const newUuid = () => {
  try { if (typeof crypto !== 'undefined' && crypto.randomUUID) return crypto.randomUUID() } catch { /* fall through */ }
  return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
    const r = (Math.random() * 16) | 0
    return (c === 'x' ? r : (r & 0x3) | 0x8).toString(16)
  })
}

/** One answer row of a choice list (checklist / equipment / documents). */
function Choice({ name, value, options, onChange, label }) {
  return (
    <div className="vh-seg" role="radiogroup" aria-label={label}>
      {options.map((o) => (
        <label key={String(o.value)} className={`vh-seg-opt ${value === o.value ? `on ${o.tone || ''}` : ''}`}>
          <input type="radio" name={name} checked={value === o.value} onChange={() => onChange(o.value)} />
          <span>{o.label}</span>
        </label>
      ))}
    </div>
  )
}
function ConditionPill({ rating, label }) {
  if (!CONDITION_LABEL[rating]) return <span className="cc-na">N/A</span>
  return <span className={`cc-pill ${CONDITION_TONE[rating]}`}>{label || CONDITION_LABEL[rating]}</span>
}
const SIGNOFF_TONE = { good: 'good', bad: 'bad', warn: 'warn', muted: 'muted' }
function SignOffPill({ row, label }) {
  const s = statusSummary(row)
  return <span className={`cc-pill ${SIGNOFF_TONE[s.tone] || 'muted'}`}>{label || s.text}</span>
}

/** Read-only marked views of a saved handover (detail modal). */
function SavedMarks({ row, country }) {
  const { marks, stem } = useMemo(() => marksFromDamages(row?.damages), [row])
  const art = useHandoverArtwork(row?.asset_no, stem, country)
  return <HandoverDamageMarker stem={art.stem} views={art.views} marks={marks} compact />
}

/** The photos attached to a saved handover, resolved to signed URLs. */
function ViewPhotos({ row }) {
  const { t } = useLanguage()
  const refs = useMemo(() => {
    const out = []
    if (Array.isArray(row?.photos)) out.push(...row.photos)
    if (row?.photo_url) out.push(row.photo_url)
    return [...new Set(out.filter((v) => typeof v === 'string' && v.trim()))]
  }, [row])
  const refKey = refs.join('|')
  const [urls, setUrls] = useState({})
  useEffect(() => {
    let cancelled = false
    if (!refs.length) { setUrls({}); return undefined }
    resolveStorageUrlMap(refs).then((m) => { if (!cancelled) setUrls(m || {}) }).catch(() => { if (!cancelled) setUrls({}) })
    return () => { cancelled = true }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [refKey])
  if (!refs.length) return <span className="cc-na">{t('handover.detail.noPhotos')}</span>
  return (
    <div className="vh-photo-grid view">
      {refs.map((ref) => {
        const src = safeImageSrc(urls[ref])
        const href = safeHref(urls[ref])
        return src && href
          ? <a key={ref} href={href} target="_blank" rel="noopener noreferrer" className="vh-photo-tile" title={t('handover.detail.openFull')}><img src={src} alt={t('handover.detail.photoAlt')} /></a>
          : <span key={ref} className="vh-photo-tile pending"><Camera size={18} aria-hidden="true" /> </span>
      })}
    </div>
  )
}

/** The walk-around, equipment and documents of a saved handover (read only). */
function SavedChecks({ row, t }) {
  const groups = [
    { title: t('handover.view.checklist'), items: (row.checklist || []).map((c) => ({ key: c.key, label: t(`handover.checklist.items.${c.key}`), value: c.result ? t(`handover.checklist.results.${c.result}`) : 'N/A', bad: c.result === 'defect', note: c.note })) },
    { title: t('handover.view.equipment'), items: (row.equipment || []).map((e) => ({ key: e.key, label: t(`handover.equipment.items.${e.key}`), value: e.present === true ? `${t('handover.equipment.present')}${e.count != null ? ` (${e.count})` : ''}${e.expiry ? `, ${e.expiry}` : ''}` : e.present === false ? t('handover.equipment.missing') : 'N/A', bad: e.present === false || (e.present === true && isExpired(e.expiry)) })) },
    { title: t('handover.view.documents'), items: (row.documents || []).map((d) => ({ key: d.key, label: t(`handover.documents.items.${d.key}`), value: d.present === true ? t('handover.documents.carried') : d.present === false ? t('handover.documents.missing') : 'N/A', bad: d.present === false })) },
  ]
  return (
    <div className="vh-saved-checks" data-testid="saved-checks">
      {groups.map((g) => (
        <div key={g.title} className="vh-view-section">
          <span className="vh-view-label">{g.title}</span>
          {g.items.length === 0 ? <span className="cc-na">{t('handover.view.none')}</span> : (
            <ul className="vh-saved-list">
              {g.items.map((it) => (
                <li key={it.key} className={it.bad ? 'bad' : ''}><span>{it.label}</span><b>{it.value}</b>{it.note ? <small>{it.note}</small> : null}</li>
              ))}
            </ul>
          )}
        </div>
      ))}
    </div>
  )
}

function InfoField({ label, value }) {
  return (
    <div className="vh-info">
      <span>{label}</span>
      <b>{value == null || value === '' ? <span className="cc-na">N/A</span> : value}</b>
    </div>
  )
}

function Stepper({ step, onJump, labelOf, aria }) {
  return (
    <ol className="vh-stepper" aria-label={aria}>
      {WIZARD_STEPS.map((s, i) => {
        const st = stepState(i, step)
        return (
          <li key={s.key} className={`vh-step ${st}`}>
            <button type="button" onClick={() => onJump(i)} aria-current={st === 'active' ? 'step' : undefined} disabled={st === 'todo'}>
              <span className="vh-step-num">{st === 'done' ? <Check size={14} aria-hidden="true" /> : i + 1}</span>
              <span className="vh-step-label">{labelOf ? labelOf(s) : s.label}</span>
            </button>
          </li>
        )
      })}
    </ol>
  )
}

const SITE_REQUIRED = 'Enter the site of this handover. The fleet register has no site for this asset.'

export default function VehicleHandover() {
  const { t, language } = useLanguage()
  const h = (k, v) => t(`handover.${k}`, v)
  const typeLabel = (key) => (HANDOVER_TYPE_LABEL[key] ? t(`handover.types.${key}.label`) : 'N/A')
  const rg = (k, v) => t(`handover.reg.${k}`, v)
  const dt = (k, v) => t(`handover.detail.${k}`, v)
  const ed = (k, v) => t(`handover.edit.${k}`, v)
  const condLabel = (c) => (CONDITION_LABEL[c] ? t(`handover.values.condition.${c}`) : null)
  const cleanLabel = (c) => (CLEANLINESS.includes(c) ? t(`handover.values.cleanliness.${c}`) : (c ? cap(c) : 'N/A'))
  const kmText = (v) => (num(v) == null ? 'N/A' : t('handover.units.km', { value: num(v).toLocaleString('en-US') }))
  const statusText = (row) => { const s = statusSummary(row); const k = `handover.status.${s.key}`; const r = t(k); return r && r !== k ? r : s.text }
  const { activeCountry, appSettings } = useSettings()
  const { branding } = useTenant()
  const company = branding?.legal_name || branding?.display_name || appSettings?.company_name || 'TyrePulse'
  const [tab, setTab] = useState('new')

  // ── Register data ──────────────────────────────────────────────────────────
  const [rows, setRows] = useState(null)
  const [error, setError] = useState('')
  const [actionError, setActionError] = useState('')
  const [notProvisioned, setNotProvisioned] = useState(false)
  const [refreshing, setRefreshing] = useState(false)
  const [asOf] = useState(() => new Date())

  const load = useCallback(async () => {
    setRefreshing(true); setError(''); setNotProvisioned(false)
    try {
      const data = await listHandoverReports({ country: activeCountry })
      setRows(Array.isArray(data) ? data : [])
    } catch (err) {
      if (isMissingRelation(err)) setNotProvisioned(true)
      else setError(toUserMessage(err, 'Could not load handover reports.'))
      setRows(null)
    } finally {
      setRefreshing(false)
    }
  }, [activeCountry])
  useEffect(() => { load() }, [load])

  // Drivers for the picker load on their own; a failure only affects the picker.
  const [drivers, setDrivers] = useState({ loading: true, rows: [], error: '' })
  const loadDrivers = useCallback(async () => {
    setDrivers((d) => ({ ...d, loading: true, error: '' }))
    try {
      setDrivers({ loading: false, rows: await listHandoverDrivers({ country: activeCountry }), error: '' })
    } catch (err) {
      setDrivers({ loading: false, rows: [], error: toUserMessage(err, 'Could not load drivers.') })
    }
  }, [activeCountry])
  useEffect(() => { loadDrivers() }, [loadDrivers])
  const driverOpts = useMemo(() => driverOptions(drivers.rows), [drivers.rows])

  const failed = !!error || notProvisioned
  const all = useMemo(() => rows || [], [rows])

  // ── Wizard state ───────────────────────────────────────────────────────────
  const [step, setStep] = useState(0)
  // client_uuid is minted ONCE per handover (here and on New handover) so a
  // retry after a lost response saves the same handover instead of a second one.
  const [form, setForm] = useState(() => ({ ...EMPTY_WIZARD, client_uuid: newUuid() }))
  const [stepErrors, setStepErrors] = useState([])
  const [asset, setAsset] = useState({ loading: false, row: null, error: '', looked: '' })
  const [hours, setHours] = useState(null)
  const [saving, setSaving] = useState(false)
  const [saveError, setSaveError] = useState('')
  const [saved, setSaved] = useState(null)
  const [signKey, setSignKey] = useState(0)
  // Device location read when the signatures are collected. The time of each
  // signature is the server's, never this device's.
  const [location, setLocation] = useState({ busy: false, reading: null })
  // The driver linked to this account decides whether each signature is the
  // driver's own or given on their behalf (sign_handover enforces the same rule).
  const [myDriverId, setMyDriverId] = useState(null)
  useEffect(() => { let live = true; getMyLinkedDriverId().then((v) => { if (live) setMyDriverId(v) }); return () => { live = false } }, [])
  const signModes = useMemo(() => {
    const checkout = driverReceives(form.handover_type)
    const handingId = (checkout ? form.other_party_id : form.driver_id) || null
    const receivingId = (checkout ? form.driver_id : form.other_party_id) || null
    return wizardSigningModes({ handingDriverId: handingId, receivingDriverId: receivingId, myDriverId })
  }, [form.handover_type, form.driver_id, form.other_party_id, myDriverId])
  const readLocation = useCallback(async () => {
    setLocation({ busy: true, reading: null })
    setLocation({ busy: false, reading: await captureLocation() })
  }, [])
  // Photos: form.photos holds tp-storage:// refs; photoPreviews maps a ref to its
  // resolved signed URL for the thumbnail.
  const [photoPreviews, setPhotoPreviews] = useState({})
  const [photoBusy, setPhotoBusy] = useState(false)
  const [photoError, setPhotoError] = useState('')
  const photoInputRef = useRef(null)

  const setF = (k, v) => setForm((f) => ({ ...f, [k]: v }))
  const setMarks = (marks) => setForm((f) => ({ ...f, marks }))

  const onAddPhotos = useCallback(async (e) => {
    const files = Array.from(e.target?.files || [])
    if (photoInputRef.current) photoInputRef.current.value = ''
    if (!files.length) return
    setPhotoError(''); setPhotoBusy(true)
    try {
      for (const file of files) {
        const ref = await uploadHandoverPhoto(file, (form.photos?.length || 0))
        let url = null
        try { url = await resolveStorageUrl(ref) } catch { /* preview best-effort */ }
        setForm((f) => ({ ...f, photos: [...(f.photos || []), ref] }))
        setPhotoPreviews((p) => ({ ...p, [ref]: url }))
      }
    } catch (err) {
      setPhotoError(toUserMessage(err, 'Could not add the photo.'))
    } finally {
      setPhotoBusy(false)
    }
  }, [form.photos])

  const removePhoto = useCallback((ref) => {
    setForm((f) => ({ ...f, photos: (f.photos || []).filter((r) => r !== ref) }))
    setPhotoPreviews((p) => { const n = { ...p }; delete n[ref]; return n })
  }, [])

  // Open issues of the previous handover: the server summary when the database
  // has get_vehicle_open_handover_issues (null = not there yet, fall back to the
  // loaded register), else the latest loaded row.
  const [openIssues, setOpenIssues] = useState({ loading: false, data: null, asset: '' })
  const [defectBusy, setDefectBusy] = useState('')
  const [defectPreviews, setDefectPreviews] = useState({})

  const lookupAsset = useCallback(async (code) => {
    const assetNo = String(code || '').trim().toUpperCase()
    if (!assetNo) return
    setAsset({ loading: true, row: null, error: '', looked: assetNo }); setHours(null)
    setOpenIssues({ loading: true, data: null, asset: assetNo })
    getVehicleOpenHandoverIssues(assetNo)
      .then((d) => setOpenIssues((cur) => (cur.asset === assetNo ? { loading: false, data: d, asset: assetNo } : cur)))
      .catch(() => setOpenIssues((cur) => (cur.asset === assetNo ? { loading: false, data: null, asset: assetNo } : cur)))
    try {
      const [m, eh] = await Promise.all([
        getAssetMatches(assetNo, activeCountry),
        listEngineHours({ asset_no: assetNo, country: activeCountry, limit: 1 }).catch(() => []),
      ])
      // The same code in two countries is usually two different machines, so
      // on the All-countries view an ambiguous code is never resolved by guess.
      const ambiguousAll = (!activeCountry || activeCountry === 'All') && m.countries.length > 1
      const row = ambiguousAll ? null : m.row
      const msg = ambiguousAll
        ? `This asset number exists in ${m.countries.join(' and ')}. Choose a country at the top of the app to pick the right machine.`
        : row ? '' : 'This asset is not in the fleet register for this country. You can still record the handover.'
      setAsset({ loading: false, row: row || null, error: msg, looked: assetNo })
      setHours(!ambiguousAll && Array.isArray(eh) && eh.length ? eh[0] : null)
    } catch (err) {
      setAsset({ loading: false, row: null, error: toUserMessage(err, 'Could not look up this asset.'), looked: assetNo })
    }
  }, [activeCountry])

  const lastHandover = useMemo(() => {
    const c = asset.row?.country
    return latestHandoverFor(c ? all.filter((r) => !r.country || r.country === c) : all, form.asset_no)
  }, [all, form.asset_no, asset.row])
  const prev = useMemo(
    () => previousReadings({ lastHandover, asset: asset.looked === form.asset_no.trim().toUpperCase() ? asset.row : null, engineHours: hours }),
    [lastHandover, asset, hours, form.asset_no],
  )
  const deltas = readingDeltas(form, prev)
  // The asset's own five-view picture, only once the looked-up row matches the
  // typed asset number (never another machine's drawing).
  const wizardAsset = asset.looked && asset.looked === form.asset_no.trim().toUpperCase() ? asset.row : null
  const artStem = useMemo(() => handoverStemFor(wizardAsset), [wizardAsset])
  const artViews = useMemo(() => handoverViewsFor(wizardAsset || { asset_no: form.asset_no }), [wizardAsset, form.asset_no])

  // The walk-around follows the vehicle class: from the fleet register's type,
  // else the asset number prefix (TM mixer, MP pump). Answers already given are
  // kept for the items that still apply.
  const autoClass = vehicleClassFor(wizardAsset?.vehicle_type, form.asset_no)
  const classTouched = useRef(false)
  useEffect(() => {
    if (classTouched.current) return
    setForm((f) => (f.vehicle_class === autoClass ? f : { ...f, vehicle_class: autoClass, checklist: syncChecklist(f.checklist, autoClass) }))
  }, [autoClass])
  const setVehicleClass = (cls) => {
    classTouched.current = true
    setForm((f) => ({ ...f, vehicle_class: cls, checklist: syncChecklist(f.checklist, cls) }))
  }
  const setCheck = (key, patch) => setForm((f) => ({ ...f, checklist: f.checklist.map((c) => (c.key === key ? { ...c, ...patch } : c)) }))
  const setEquip = (key, patch) => setForm((f) => ({ ...f, equipment: f.equipment.map((e) => (e.key === key ? { ...e, ...patch } : e)) }))
  const setDoc = (key, patch) => setForm((f) => ({ ...f, documents: f.documents.map((d) => (d.key === key ? { ...d, ...patch } : d)) }))
  const markRestOk = () => setForm((f) => ({ ...f, checklist: f.checklist.map((c) => (c.result ? c : { ...c, result: 'ok' })) }))
  const onDefectPhoto = async (key, file) => {
    if (!file) return
    setDefectBusy(key); setPhotoError('')
    try {
      const ref = await uploadHandoverPhoto(file, 0)
      let url = null
      try { url = await resolveStorageUrl(ref) } catch { /* preview best-effort */ }
      setCheck(key, { photo: ref })
      setDefectPreviews((p) => ({ ...p, [ref]: url }))
    } catch (err) {
      setPhotoError(toUserMessage(err, 'Could not add the photo.'))
    } finally {
      setDefectBusy('')
    }
  }

  const issueSource = openIssues.asset && openIssues.asset === form.asset_no.trim().toUpperCase()
    ? (openIssues.data && (openIssues.data.handover_id || openIssues.data.id) ? openIssues.data : (openIssues.data && typeof openIssues.data === 'object' ? null : lastHandover))
    : lastHandover
  const issues = useMemo(() => openIssuesFrom(issueSource), [issueSource])
  const validationCtx = { issues }
  const carryMarks = useMemo(() => (issues ? marksFromDamages(issues.damages).marks : []), [issues])
  const hasCarried = form.marks.some((m) => m.carried)
  const carryOver = () => setForm((f) => ({ ...f, marks: [...carryMarks.map((m) => ({ ...m, carried: true })), ...f.marks.filter((m) => !m.carried)] }))

  const startWizard = (type = DEFAULT_HANDOVER_TYPE) => {
    setTab('new'); setStep(0); setForm({ ...EMPTY_WIZARD, handover_type: type, client_uuid: newUuid() })
    classTouched.current = false
    setOpenIssues({ loading: false, data: null, asset: '' }); setDefectPreviews({})
    setStepErrors([]); setSaveError(''); setSaved(null); setAsset({ loading: false, row: null, error: '', looked: '' }); setHours(null)
    setSignKey((k) => k + 1)
    setPhotoPreviews({}); setPhotoError('')
    setLocation({ busy: false, reading: null })
  }
  const formForCheck = () => ({ ...form, site: resolveHandoverSite(assetRow, form) || '' })
  const next = () => {
    const errs = [
      ...validateStep(step, formForCheck(), prev, validationCtx),
      ...(step === 0 && !resolveHandoverSite(assetRow, form) ? [SITE_REQUIRED] : []),
      ...(WIZARD_STEPS[step]?.key === 'signatures' ? wizardSigningProblems(signatureProblems(form), form, signModes) : []),
    ]
    setStepErrors(errs)
    if (!errs.length) setStep((s) => Math.min(WIZARD_STEPS.length - 1, s + 1))
  }
  const back = () => { setStepErrors([]); setStep((s) => Math.max(0, s - 1)) }
  const jump = (i) => { if (i <= step) { setStepErrors([]); setStep(i) } }
  const goComplete = () => {
    setTab('new')
    const f = formForCheck()
    const bad = firstInvalidStep(f, prev, WIZARD_STEPS.length - 1, validationCtx)
    if (bad >= 0) { setStep(bad); setStepErrors(validateStep(bad, f, prev, validationCtx)) } else { setStepErrors([]); setStep(WIZARD_STEPS.length - 1) }
  }
  const pickDriver = (text) => {
    const m = matchDriver(driverOpts, text)
    setForm((f) => ({ ...f, driver_name: text, driver_id: m ? m.id : '', driver_phone: m ? m.phone : f.driver_phone }))
    if (m?.asset && !form.asset_no) { setF('asset_no', m.asset); lookupAsset(m.asset) }
  }
  // The other party is a driver from the register when it matches one, else a
  // typed name (a yard, a workshop, a third party).
  const pickOther = (text) => {
    const m = matchDriver(driverOpts, text)
    setForm((f) => ({ ...f, other_party: text, other_party_id: m ? m.id : '' }))
  }

  const completeHandover = async () => {
    const f = formForCheck()
    const bad = firstInvalidStep(f, prev, WIZARD_STEPS.length - 1, validationCtx)
    if (bad >= 0) { setStep(bad); setStepErrors(validateStep(bad, f, prev, validationCtx)); return }
    // Site isolation only protects a handover that carries its site, so every
    // handover is saved with one: the asset's fleet site, else the one chosen.
    const site = resolveHandoverSite(assetRow, form)
    if (!site) { setStep(0); setStepErrors([SITE_REQUIRED]); return }
    const sigErrs = wizardSigningProblems(signatureProblems(form), form, signModes)
    if (sigErrs.length) {
      setStep(WIZARD_STEPS.findIndex((w) => w.key === 'signatures')); setStepErrors(sigErrs); return
    }
    setSaving(true); setSaveError('')
    let row = null
    try {
      const uuid = form.client_uuid || newUuid()
      if (!form.client_uuid) setForm((x) => ({ ...x, client_uuid: uuid }))
      const prevId = issues?.handoverId && /^[0-9a-f-]{36}$/i.test(String(issues.handoverId)) ? issues.handoverId : ''
      const payload = buildHandoverPayload(
        { ...form, artwork_stem: artStem, signature: null, previous_handover_id: prevId, client_uuid: uuid },
        { country: asset.row?.country || activeCountry, site },
      )
      row = await createHandoverReport(payload)
      const savedBasic = !!row?._basic
      const isCheckout = driverReceives(form.handover_type)
      const handingName = isCheckout ? form.other_party : form.driver_name
      const receivingName = isCheckout ? form.driver_name : form.other_party
      if (row?._legacy) {
        // The database has not had the authorization update yet: keep the old
        // single signature so nothing is lost.
        row = await updateHandoverReport(row.id, { signature_url: form.sig_receiving })
      } else {
        const loc = locationArgs(location.reading || await captureLocation())
        // A party this account may not sign for (it is the other driver) is left
        // for that driver or a supervisor to sign from the saved record. The
        // receiving party can only sign after the handing party.
        const handingMode = signModes[PARTY_HANDING]
        const receivingMode = signModes[PARTY_RECEIVING]
        // A retry of a save whose response was lost returns the row already
        // saved; a party who already signed it is not asked to sign again.
        let handingSigned = !!row.from_signed_at
        if (!handingSigned && !cannotSignNow(handingMode)) {
          await signHandover(row.id, PARTY_HANDING, { signature: form.sig_handing, name: handingName, location: loc, onBehalf: handingMode === SIGN_ON_BEHALF })
          handingSigned = true
        }
        if (handingSigned && !row.to_signed_at && !cannotSignNow(receivingMode)) {
          await signHandover(row.id, PARTY_RECEIVING, { signature: form.sig_receiving, name: receivingName, location: loc, onBehalf: receivingMode === SIGN_ON_BEHALF })
        }
        row = (await getHandoverReport(row.id)) || row
      }
      setSaved(row ? { ...row, _basic: savedBasic } : row)
      await load()
    } catch (err) {
      setSaveError(row?.id
        ? `${toUserMessage(err, 'Could not record the signatures.')} The handover ${row.document_no || ''} was saved; open it from the register to collect the missing signature.`
        : toUserMessage(err, 'Could not save the handover.'))
      if (row?.id) await load()
    } finally {
      setSaving(false)
    }
  }

  // ── Register filters + analytics ───────────────────────────────────────────
  const [countryFilter, setCountryFilter] = useState('')
  const [typeFilter, setTypeFilter] = useState('')
  // 'checkout' / 'checkin' by direction, across every handover type (KPI tiles).
  const [directionFilter, setDirectionFilter] = useState('')
  const [conditionFilter, setConditionFilter] = useState('')
  const [cleanFilter, setCleanFilter] = useState('')
  const [damagedOnly, setDamagedOnly] = useState(false)
  const [decisionFilter, setDecisionFilter] = useState('')
  const [unfitOnly, setUnfitOnly] = useState(false)
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [search, setSearch] = useState('')
  const countryOptions = useMemo(() => [...new Set(all.map((r) => r.country).filter(Boolean))].sort(), [all])
  const filtered = useMemo(() => filterHandovers(all, {
    country: countryFilter, type: typeFilter, condition: conditionFilter, cleanliness: cleanFilter,
    damagedOnly, from: fromDate, to: toDate, search, decision: decisionFilter, unfitOnly, direction: directionFilter,
  }), [all, directionFilter, countryFilter, typeFilter, conditionFilter, cleanFilter, damagedOnly, fromDate, toDate, search, decisionFilter, unfitOnly])
  const kpi = useMemo(() => handoverKpis(filtered, { now: asOf }), [filtered, asOf])
  const mix = useMemo(() => conditionMix(filtered), [filtered])
  const trend = useMemo(() => monthlyHandoverTrend(filtered, { now: asOf }), [filtered, asOf])
  const leaders = useMemo(() => assetDamageLeaders(filtered), [filtered])
  const stillOut = useMemo(() => vehiclesStillOut(filtered), [filtered])
  const hasFilters = !!(directionFilter || countryFilter || typeFilter || conditionFilter || cleanFilter || damagedOnly || fromDate || toDate || search || decisionFilter || unfitOnly)
  const tracksDecisions = all.some(hasFullHandoverColumns)
  const clearFilters = () => {
    setCountryFilter(''); setTypeFilter(''); setConditionFilter(''); setCleanFilter('')
    setDecisionFilter(''); setUnfitOnly(false); setDirectionFilter('')
    setDamagedOnly(false); setFromDate(''); setToDate(''); setSearch('')
  }
  const na = rows === null
  // First read still in flight: tiles show a neutral placeholder, not N/A.
  const kpiLoading = na && !error && !notProvisioned
  const trendTotal = trend.reduce((s, m) => s + m.checkouts + m.checkins, 0)
  const trendData = {
    labels: trend.map((m) => m.month),
    datasets: [
      { label: rg('kpiCheckouts'), data: trend.map((m) => m.checkouts), backgroundColor: '#f59e0b', borderRadius: 3 },
      { label: rg('kpiCheckins'), data: trend.map((m) => m.checkins), backgroundColor: '#16a34a', borderRadius: 3 },
    ],
  }
  const trendOpts = {
    responsive: true, maintainAspectRatio: false,
    plugins: { legend: { labels: { color: 'var(--cc-ink-2)', boxWidth: 12 } } },
    scales: {
      x: { stacked: true, ticks: { color: 'var(--cc-ink-3)', font: { size: 10 } }, grid: { display: false } },
      y: { stacked: true, beginAtZero: true, ticks: { color: 'var(--cc-ink-3)', precision: 0 }, grid: { color: 'var(--cc-track)' } },
    },
  }

  const exportRows = useMemo(() => handoverExportRows(filtered), [filtered])
  const fileName = reportFileName('TyrePulse Vehicle Handover', activeCountry !== 'All' ? activeCountry : null, reportDateLabel())
  const doExcel = () => exportToExcel(exportRows, HANDOVER_EXPORT_COLUMNS.map((c) => c[0]), HANDOVER_EXPORT_COLUMNS.map((c) => c[1]), fileName)
  const doPdf = () => exportToPdf(exportRows, HANDOVER_EXPORT_COLUMNS.map(([key, header]) => ({ key, header })), 'Vehicle Handover Reports', fileName, 'landscape')

  // ── View / edit / delete ───────────────────────────────────────────────────
  const [viewing, setViewing] = useState(null)
  // ?view=<id> opens one handover (the PDF verification QR and the Approvals
  // queue link here). RLS decides whether the reader may see it.
  const [searchParams] = useSearchParams()
  const viewParam = searchParams.get('view')
  useEffect(() => {
    if (!viewParam) return undefined
    let alive = true
    getHandoverReport(viewParam).then((r) => { if (alive && r) { setTab('register'); setViewing(r) } }).catch(() => {})
    return () => { alive = false }
  }, [viewParam])
  const [editing, setEditing] = useState(null)
  const [editForm, setEditForm] = useState(EMPTY_EDIT)
  const [editSaving, setEditSaving] = useState(false)
  const [editError, setEditError] = useState('')
  const [editMarks, setEditMarks] = useState({ marks: [], stem: null, dirty: false })
  const editArt = useHandoverArtwork(editing?.asset_no, editMarks.stem, activeCountry)
  const [pdfBusy, setPdfBusy] = useState(false)
  const [pdfError, setPdfError] = useState('')
  const downloadHandoverPdf = async (row) => {
    setPdfBusy(true); setPdfError('')
    try {
      await exportHandoverPdf(row, {
        // The paper follows the app language: Arabic and Urdu print right to left.
        lang: language,
        company,
        branding: await brandingForPdf(branding),
        vehiclePhotoUrl: vehiclePhoto(row) || undefined,
      })
    } catch (err) { setPdfError(toUserMessage(err, 'Could not build the handover PDF.')) } finally { setPdfBusy(false) }
  }
  // After a sign-off decision, refresh the open sheet so the panel reflects the
  // new rung, and refresh the register behind it.
  const refreshViewing = useCallback(async (id) => {
    try { const fresh = await getHandoverReport(id); if (fresh) setViewing(fresh) } catch { /* keep the stale copy */ }
  }, [])
  const [confirmDelete, setConfirmDelete] = useState(null)
  const [deleting, setDeleting] = useState(false)

  const openEdit = useCallback((r) => {
    setEditing(r)
    setEditForm({
      asset_no: r.asset_no || '', report_no: r.report_no || '', handover_type: r.handover_type || 'checkout',
      from_driver: r.from_driver || '', to_driver: r.to_driver || '', handover_at: toLocalInput(r.handover_at),
      odometer_km: r.odometer_km ?? '', fuel_level_pct: r.fuel_level_pct ?? '', condition_rating: r.condition_rating || 'good',
      cleanliness: r.cleanliness || 'clean', signature_url: r.signature_url || '', photo_url: r.photo_url || '', notes: r.notes || '',
    })
    const saved = marksFromDamages(r.damages)
    setEditMarks({ marks: saved.marks, stem: saved.stem, dirty: false })
    setEditError('')
  }, [])
  const setE = (k, v) => setEditForm((f) => ({ ...f, [k]: v }))
  const saveEdit = async (e) => {
    e?.preventDefault?.()
    if (!editForm.asset_no.trim()) { setEditError(ed('assetRequired')); return }
    setEditSaving(true); setEditError('')
    try {
      const marksPatch = {}
      if (editMarks.dirty) {
        const damages = damagesFromMarks(editMarks.marks, { stem: editMarks.stem || editArt.stem })
        marksPatch.damages = damages.length ? damages : null
        marksPatch.damage_count = damages.length
      }
      await updateHandoverReport(editing.id, {
        ...editForm,
        ...marksPatch,
        handover_at: editForm.handover_at ? new Date(editForm.handover_at).toISOString() : null,
      })
      setEditing(null)
      await load()
    } catch (err) {
      setEditError(toUserMessage(err, 'Could not save the handover report.'))
    } finally {
      setEditSaving(false)
    }
  }
  const doDelete = async () => {
    if (!confirmDelete) return
    setDeleting(true); setActionError('')
    try {
      await deleteHandoverReport(confirmDelete.id)
      setConfirmDelete(null)
      await load()
    } catch (err) {
      setActionError(toUserMessage(err, 'Could not delete the handover report.'))
      setConfirmDelete(null)
    } finally {
      setDeleting(false)
    }
  }

  const columns = useMemo(() => [
    {
      key: 'asset_no', header: rg('asset'), sortValue: (r) => r.asset_no || '',
      cell: (r) => (
        <div className="cc-vehicle">
          <VehicleThumb row={r} size="sm" />
          <div><b className="cc-strong"><bdi dir="ltr">{r.asset_no || 'N/A'}</bdi></b>{r.report_no && <span className="cc-sub">{r.report_no}</span>}</div>
        </div>
      ),
    },
    { key: 'handover_type', header: h('register.type'), sortValue: (r) => HANDOVER_TYPE_LABEL[r.handover_type] || '', cell: (r) => <TypePill type={r.handover_type} label={typeLabel(r.handover_type)} /> },
    { key: 'from_driver', header: rg('fromDriver'), cell: (r) => r.from_driver || <span className="cc-na">N/A</span> },
    { key: 'to_driver', header: rg('toDriver'), cell: (r) => r.to_driver || <span className="cc-na">N/A</span> },
    { key: 'handover_at', header: rg('handoverAt'), sortValue: (r) => (r.handover_at ? new Date(r.handover_at).getTime() : -Infinity), cell: (r) => fmtDateTime(r.handover_at) },
    { key: 'odometer_km', header: rg('odometer'), align: 'right', sortValue: (r) => num(r.odometer_km) ?? -1, cell: (r) => kmText(r.odometer_km) },
    { key: 'fuel_level_pct', header: rg('fuel'), align: 'right', sortValue: (r) => num(r.fuel_level_pct) ?? -1, cell: (r) => fmtFuel(r.fuel_level_pct) },
    { key: 'condition_rating', header: rg('condition'), sortValue: (r) => CONDITION_LABEL[r.condition_rating] || NOT_RATED, cell: (r) => <ConditionPill rating={r.condition_rating} label={condLabel(r.condition_rating)} /> },
    {
      key: 'damages', header: rg('damages'), align: 'right', sortValue: (r) => damageCount(r),
      cell: (r) => (damageCount(r) > 0 ? <span className="cc-pill warn"><ShieldAlert size={11} aria-hidden="true" /> {damageCount(r)}</span> : <span className="cc-na">{rg('noneLogged')}</span>),
    },
    { key: 'cleanliness', header: rg('cleanliness'), cell: (r) => cleanLabel(r.cleanliness) },
    {
      key: 'fit', header: h('register.fit'), sortValue: (r) => (r.fit_to_drive === false ? 0 : r.fit_to_drive === true ? 2 : 1),
      cell: (r) => (r.fit_to_drive === false ? <span className="cc-pill bad">{h('register.fitNo')}</span> : r.fit_to_drive === true ? <span className="cc-pill good">{h('register.fitYes')}</span> : <span className="cc-na">N/A</span>),
    },
    {
      key: 'receipt', header: h('register.decision'), sortValue: (r) => (hasFullHandoverColumns(r) ? r.receiver_decision || 'pending' : ''),
      cell: (r) => <DecisionPill row={r} label={hasFullHandoverColumns(r) ? t(`handover.receipt.statuses.${r.receiver_decision || 'pending'}`) : ''} />,
    },
    { key: 'signoff', header: rg('signoff'), sortValue: (r) => statusSummary(r).text, cell: (r) => <SignOffPill row={r} label={statusText(r)} /> },
    {
      key: 'actions', header: '', sortable: false,
      cell: (r) => (
        <div className="vh-row-actions">
          <button type="button" className="cc-icon-btn" onClick={() => setViewing(r)} aria-label={rg('viewFor', { asset: r.asset_no || rg('assetWord') })}><Eye size={14} /></button>
          {!isFrozen(r) && <button type="button" className="cc-icon-btn" onClick={() => openEdit(r)} aria-label={rg('editFor', { asset: r.asset_no || rg('assetWord') })}><Pencil size={14} /></button>}
          {!r.to_signed_at && <button type="button" className="cc-icon-btn" onClick={() => setConfirmDelete(r)} aria-label={rg('deleteFor', { asset: r.asset_no || rg('assetWord') })}><Trash2 size={14} /></button>}
        </div>
      ),
    },
  // eslint-disable-next-line react-hooks/exhaustive-deps
  ], [openEdit, t])

  const checkout = driverReceives(form.handover_type)
  const assetRow = asset.looked && asset.looked === form.asset_no.trim().toUpperCase() ? asset.row : null
  const stepLabel = (st) => (st ? t(`handover.steps.${st.key}`) : '')
  const nextLabel = stepLabel(WIZARD_STEPS[step + 1])
  const stepKey = WIZARD_STEPS[step]?.key
  const typeMeta = handoverTypeMeta(form.handover_type) || handoverTypeMeta(DEFAULT_HANDOVER_TYPE)
  const signers = signersFor(form.handover_type)
  const roleText = (role) => t(`handover.types.${typeMeta.key}.${role}`)
  const csum = checklistSummary(form.checklist)
  const eqIssues = equipmentIssues(form.equipment)
  const docsMissing = form.documents.filter((d) => d.present === false).map((d) => t(`handover.documents.items.${d.key}`))
  const defects = defectsFromChecklist(form.checklist)
  const warnings = stepKey === 'meters' ? meterWarnings(form, prev) : []

  // ── Render ─────────────────────────────────────────────────────────────────
  return (
    <div className="cc vh-page">
      <div className="vh-hero-wrap">
        <PageHero
          title={h('title')}
          lead={h('lead')}
          imgLight="/dashboard/hero-history-light.webp"
          imgDark="/dashboard/hero-history-dark.webp"
        />
        <div className="vh-hero-actions">
          <button type="button" className="cc-btn-ghost" onClick={() => startWizard()} disabled={failed}><Plus size={15} aria-hidden="true" /> {h('newHandover')}</button>
          <button type="button" className="cc-btn-primary" onClick={goComplete} disabled={failed || !!saved}><CheckCircle2 size={15} aria-hidden="true" /> {h('ui.complete')}</button>
        </div>
      </div>

      {notProvisioned && (
        <div className="cc-card vh-banner warn" role="status">
          <AlertTriangle size={17} aria-hidden="true" />
          <div><b>{rg('notEnabled')}</b><p>{rg('notEnabledHint')}</p></div>
        </div>
      )}
      {error && (
        <div className="cc-card vh-banner bad" role="alert">
          <AlertTriangle size={17} aria-hidden="true" />
          <div><b>{rg('loadFailed')}</b><p>{error}</p></div>
          <button type="button" className="cc-btn-ghost" onClick={load}><RefreshCw size={14} aria-hidden="true" /> {rg('retry')}</button>
        </div>
      )}
      {actionError && (
        <div className="cc-card vh-banner bad" role="alert">
          <AlertTriangle size={17} aria-hidden="true" />
          <div><p>{actionError}</p></div>
          <button type="button" className="cc-icon-btn" onClick={() => setActionError('')} aria-label={rg('dismiss')}><X size={14} /></button>
        </div>
      )}

      <Tabs
        variant="line" label={rg('sections')} value={tab} onChange={setTab}
        tabs={[{ key: 'new', label: h('tabs.new') }, { key: 'register', label: h('tabs.register'), count: na ? null : all.length }]}
      />

      {tab === 'new' && (
        <>
          <Card><Stepper step={step} onJump={jump} labelOf={stepLabel} aria={h('stepsAria')} /></Card>

          {saved ? (
            <Card title={h('ui.recorded')}>
              <div className="vh-done">
                <CheckCircle2 size={40} aria-hidden="true" />
                <p><b>{saved.asset_no}</b>, {typeLabel(saved.handover_type)}: {saved.from_driver || 'N/A'} <ArrowRight size={13} aria-hidden="true" /> {saved.to_driver || 'N/A'}.</p>
                {saved._basic && <p className="vh-note" role="status">{h('basicSaved')}</p>}
                {saved.document_no && <p>{h('ui.documentNo')} <b>{saved.document_no}</b>{saved.to_signed_at ? h('ui.signedBothSent') : '.'}</p>}
                <div className="vh-actions">
                  <button type="button" className="cc-btn-ghost" onClick={() => setTab('register')}>{h('ui.viewRegister')}</button>
                  <button type="button" className="cc-btn-primary" onClick={() => startWizard(form.handover_type)}><Plus size={14} aria-hidden="true" /> {h('ui.startAnother')}</button>
                </div>
              </div>
            </Card>
          ) : (
            <>
              {stepKey === 'vehicle' && (
                <div className="vh-grid">
                  <div className="vh-col">
                    <Card title={h('ui.vehicleInfo')} sub={h('ui.vehicleInfoSub')}>
                      <form className="vh-asset-find" onSubmit={(e) => { e.preventDefault(); lookupAsset(form.asset_no) }}>
                        <div className="cc-search">
                          <Search size={15} aria-hidden="true" />
                          <input aria-label={h('ui.assetNo')} placeholder={h('ui.assetNoPh')} value={form.asset_no} onChange={(e) => setF('asset_no', e.target.value)} onBlur={() => { if (form.asset_no.trim() && form.asset_no.trim().toUpperCase() !== asset.looked) lookupAsset(form.asset_no) }} />
                        </div>
                        <button type="submit" className="cc-btn-ghost" disabled={!form.asset_no.trim() || asset.loading}>{asset.loading ? h('ui.lookingUp') : h('ui.find')}</button>
                      </form>
                      {asset.error && <p className="vh-note" role="status">{asset.error}</p>}
                      <div className="vh-vehicle-head">
                        <VehicleThumb row={assetRow || { asset_no: form.asset_no }} size="lg" />
                        <div className="vh-info-grid">
                          <InfoField label={h('ui.fleetNo')} value={assetRow ? (assetRow.fleet_number || assetRow.asset_no) : null} />
                          <InfoField label={h('ui.makeModel')} value={assetRow ? [assetRow.make, assetRow.model].filter(Boolean).join(' ') : null} />
                          <InfoField label={h('ui.assetType')} value={assetRow?.vehicle_type} />
                          <InfoField label={h('ui.currentOdometer')} value={prev.prevOdometer != null ? t('handover.units.km', { value: fmtInt(prev.prevOdometer) }) : null} />
                          <InfoField label={h('ui.engineHours')} value={prev.engineHours != null ? t('handover.units.hours', { value: fmtInt(prev.engineHours) }) : null} />
                          <InfoField label={h('ui.currentFuel')} value={prev.prevFuel != null ? `${prev.prevFuel}%` : null} />
                          <InfoField label={h('ui.siteLocation')} value={assetRow?.site} />
                          {!assetRow?.site && (
                            <label className="vh-field" data-testid="wizard-site">
                              <span>{h('ui.siteOfHandover')}</span>
                              <input className="vh-input" aria-label={h('ui.siteOfHandover')} placeholder={h('ui.sitePh')} value={form.site || ''} maxLength={80} onChange={(e) => setF('site', e.target.value)} />
                              <small className="vh-hint">{h('ui.siteHint')}</small>
                            </label>
                          )}
                          <InfoField label={h('ui.country')} value={assetRow?.country} />
                        </div>
                      </div>
                    </Card>

                    <Card title={h('typeTitle')} sub={t(signers.receiverAccepts ? 'handover.signersAccept' : 'handover.signers', { handing: roleText('handing'), receiving: roleText('receiving') })}>
                      <div className="vh-radio-row vh-type-grid" role="radiogroup" aria-label={h('typeTitle')}>
                        {(typeMeta.legacy ? [...NEW_HANDOVER_TYPES, typeMeta] : NEW_HANDOVER_TYPES).map((o) => {
                          const Icon = TYPE_ICON[o.key] || ClipboardCheck
                          return (
                            <label key={o.key} className={`vh-radio ${form.handover_type === o.key ? 'on' : ''}`}>
                              <input type="radio" name="vh-type" value={o.key} checked={form.handover_type === o.key} onChange={() => setF('handover_type', o.key)} />
                              <Icon size={18} aria-hidden="true" />
                              <span><b>{t(`handover.types.${o.key}.label`)}</b><small>{t(`handover.types.${o.key}.sub`)}</small></span>
                            </label>
                          )
                        })}
                      </div>
                      {typeMeta.needsShift && <p className="vh-hint vh-sub-label">{h('shift.title')}</p>}
                      {typeMeta.needsShift && (
                        <div className="vh-radio-row" role="radiogroup" aria-label={h('shift.title')} data-testid="wizard-shift">
                          {SHIFTS.map((sh) => (
                            <label key={sh.key} className={`vh-radio ${form.shift === sh.key ? 'on' : ''}`}>
                              <input type="radio" name="vh-shift" value={sh.key} checked={form.shift === sh.key} onChange={() => setF('shift', sh.key)} />
                              {sh.key === 'night' ? <Moon size={18} aria-hidden="true" /> : <Sun size={18} aria-hidden="true" />}
                              <span><b>{h(`shift.${sh.key}`)}</b></span>
                            </label>
                          ))}
                        </div>
                      )}
                      {typeMeta.needsToSite && (
                        <label className="cc-field" data-testid="wizard-to-site">
                          <span>{h('toSite.label')}</span>
                          <input className="vh-input" value={form.to_site} maxLength={80} placeholder={h('toSite.placeholder')} onChange={(e) => setF('to_site', e.target.value)} />
                          <small className="vh-hint">{h('toSite.hint')}</small>
                        </label>
                      )}
                    </Card>

                    <Card title={h('ui.driverInfo')} sub={drivers.error ? drivers.error : undefined}>
                      <div className="vh-form-grid">
                        <label className="cc-field">
                          <span>{checkout ? roleText('receiving') : roleText('handing')}</span>
                          <input className="vh-input" list="vh-driver-list" placeholder={drivers.loading ? h('ui.loadingDrivers') : h('ui.searchDriver')} value={form.driver_name} onChange={(e) => pickDriver(e.target.value)} />
                          <datalist id="vh-driver-list">
                            {driverOpts.map((d) => <option key={d.id} value={d.name}>{d.code}</option>)}
                          </datalist>
                        </label>
                        <label className="cc-field">
                          <span>{h('ui.contactNo')}</span>
                          <input className="vh-input" value={form.driver_phone} readOnly placeholder={h('ui.fromRegister')} />
                        </label>
                        <label className="cc-field">
                          <span>{checkout ? roleText('handing') : roleText('receiving')}</span>
                          <input className="vh-input" list="vh-driver-list" placeholder={h('ui.otherPartyPh')} value={form.other_party} maxLength={200} onChange={(e) => pickOther(e.target.value)} />
                          <small className="vh-hint">{form.other_party_id ? h('ui.matched') : h('ui.otherSigns')}</small>
                        </label>
                        <label className="cc-field">
                          <span>{h('ui.handoverAt')}</span>
                          <input className="vh-input" type="datetime-local" value={form.handover_at} onChange={(e) => setF('handover_at', e.target.value)} />
                          <small className="vh-hint">{h('ui.blankNow')}</small>
                        </label>
                        <label className="cc-field">
                          <span>{h('ui.reportNo')}</span>
                          <input className="vh-input" value={form.report_no} maxLength={120} onChange={(e) => setF('report_no', e.target.value)} />
                        </label>
                      </div>
                      {!drivers.loading && !drivers.error && !driverOpts.length && <p className="vh-note">{h('ui.noDrivers')}</p>}
                    </Card>
                  </div>

                  <div className="vh-col">
                    <Card title={h('ui.conditionOverview')} sub={artStem ? h('ui.conditionOverviewSub') : h('ui.conditionOverviewPick')}>
                      <HandoverDamageMarker stem={artStem} views={artViews} marks={form.marks} compact />
                    </Card>
                  </div>
                </div>
              )}

              {stepKey === 'issues' && (
                <Card title={h('issues.title')} sub={h('issues.sub')}>
                  {!form.asset_no.trim() ? <p className="vh-note">{h('issues.chooseVehicle')}</p>
                    : openIssues.loading && openIssues.asset === form.asset_no.trim().toUpperCase() ? <div className="cc-skel" style={{ height: 80 }} aria-label={h('issues.loading')} />
                      : !issues ? <div className="cc-empty" data-testid="issues-none">{h('issues.noPrevious')}</div> : (
                        <div className="vh-issues" data-testid="issues-list">
                          <p className="vh-hint"><History size={13} aria-hidden="true" /> {h('issues.from', { doc: issues.documentNo || '', when: fmtDateTime(issues.at) })}</p>
                          {(issues.fromDriver || issues.toDriver) && <p className="vh-hint">{h('issues.drivers', { from: issues.fromDriver || 'N/A', to: issues.toDriver || 'N/A' })}</p>}
                          {!issues.hasIssues && <p className="vh-note">{h('issues.none')}</p>}
                          {issues.unfit && <p className="vh-error" role="status"><AlertTriangle size={14} aria-hidden="true" /> {h('issues.unfit')}</p>}
                          {issues.defects.length > 0 && (
                            <div className="vh-issue-block"><b>{h('issues.defects')}</b>
                              <ul>{issues.defects.map((d, i) => <li key={`${d.key || d.item}-${i}`}>{d.key ? t(`handover.checklist.items.${d.key}`) : d.item}{d.note ? `: ${d.note}` : ''}</li>)}</ul>
                            </div>
                          )}
                          {issues.damages.length > 0 && <div className="vh-issue-block"><b>{h('issues.damage')}</b> <span className="cc-pill warn">{issues.damages.length}</span></div>}
                          {issues.missingEquipment.length > 0 && <div className="vh-issue-block"><b>{h('issues.missingEquipment')}</b> {issues.missingEquipment.join(', ')}</div>}
                          {issues.notes && <div className="vh-issue-block"><b>{h('issues.notes')}</b><p className="vh-review-notes">{issues.notes}</p></div>}
                          {issues.hasIssues && (
                            <label className="vh-check" data-testid="issues-reviewed">
                              <input type="checkbox" checked={!!form.open_issues_reviewed} onChange={(e) => setF('open_issues_reviewed', e.target.checked)} /> {h('issues.reviewed')}
                            </label>
                          )}
                        </div>
                      )}
                </Card>
              )}

              {stepKey === 'meters' && (
                <Card title={h('meters.title')} sub={h('meters.sub')}>
                  <div className="vh-meters">
                    <label className="cc-field">
                      <span><Gauge size={14} aria-hidden="true" /> {h('meters.odometer')}</span>
                      <input className="vh-input" type="number" min="0" step="1" inputMode="numeric" value={form.odometer_km} onChange={(e) => setF('odometer_km', e.target.value)} />
                      <small className="vh-hint">{prev.prevOdometer != null ? h('meters.previous', { value: `${t('handover.units.km', { value: fmtInt(prev.prevOdometer) })}${prev.odometerSource ? ` (${prev.odometerSource})` : ''}` }) : h('meters.notRecorded')}</small>
                      {deltas.kmSince != null && deltas.kmSince >= 0 && <small className="vh-hint">{h('meters.kmSince', { km: fmtInt(deltas.kmSince) })}</small>}
                    </label>
                    <label className="cc-field">
                      <span><Clock size={14} aria-hidden="true" /> {h('meters.hourMeter')}</span>
                      <input className="vh-input" type="number" min="0" step="0.1" inputMode="decimal" value={form.hour_meter} onChange={(e) => setF('hour_meter', e.target.value)} />
                      <small className="vh-hint">{prev.engineHours != null ? h('meters.previous', { value: t('handover.units.hours', { value: fmtInt(prev.engineHours) }) }) : h('meters.notRecorded')}</small>
                    </label>
                    <label className="cc-field">
                      <span><Fuel size={14} aria-hidden="true" /> {h('meters.fuel')}</span>
                      <input className="vh-input" type="number" min="0" max="100" step="1" inputMode="numeric" value={form.fuel_level_pct} onChange={(e) => setF('fuel_level_pct', e.target.value)} />
                      {num(form.fuel_level_pct) != null && num(form.fuel_level_pct) >= 0 && num(form.fuel_level_pct) <= 100 && (
                        <span className="vh-fuel" aria-hidden="true"><i style={{ width: `${num(form.fuel_level_pct)}%` }} /></span>
                      )}
                      <small className="vh-hint">{prev.prevFuel != null ? h('meters.previous', { value: `${prev.prevFuel}%` }) : h('meters.notRecorded')}</small>
                    </label>
                    <label className="cc-field">
                      <span><Droplet size={14} aria-hidden="true" /> {h('meters.adblue')}</span>
                      <input className="vh-input" type="number" min="0" max="100" step="1" inputMode="numeric" value={form.adblue_pct} onChange={(e) => setF('adblue_pct', e.target.value)} />
                      {num(form.adblue_pct) != null && num(form.adblue_pct) >= 0 && num(form.adblue_pct) <= 100 && (
                        <span className="vh-fuel adblue" aria-hidden="true"><i style={{ width: `${num(form.adblue_pct)}%` }} /></span>
                      )}
                    </label>
                  </div>
                  {warnings.map((w) => <p key={w} className="vh-note" role="status"><AlertTriangle size={13} aria-hidden="true" /> {w}</p>)}
                </Card>
              )}

              {stepKey === 'checklist' && (
                <Card
                  title={h('checklist.title')}
                  sub={h('checklist.sub')}
                  action={<button type="button" className="cc-btn-ghost" onClick={markRestOk} disabled={!csum.unanswered}><Check size={14} aria-hidden="true" /> {h('checklist.allOk')}</button>}
                >
                  <div className="vh-check-head">
                    <label className="cc-field"><span>{h('checklist.class')}</span>
                      <select className="cc-select" value={form.vehicle_class} onChange={(e) => setVehicleClass(e.target.value)}>
                        {VEHICLE_CLASSES.map((c) => <option key={c} value={c}>{h(`checklist.classes.${c}`)}</option>)}
                      </select>
                    </label>
                    <span className="vh-hint">{h('checklist.progress', { done: csum.total - csum.unanswered, total: csum.total })}</span>
                  </div>
                  <ul className="vh-checklist" data-testid="wizard-checklist">
                    {form.checklist.map((c) => (
                      <li key={c.key} className={`vh-check-row ${c.result || 'todo'}`}>
                        <div className="vh-check-main">
                          <span className="vh-check-label">{t(`handover.checklist.items.${c.key}`)}</span>
                          <Choice
                            name={`chk-${c.key}`} label={t(`handover.checklist.items.${c.key}`)} value={c.result}
                            onChange={(v) => setCheck(c.key, { result: v })}
                            options={CHECK_RESULTS.map((r) => ({ value: r.key, label: h(`checklist.results.${r.key}`), tone: r.key === 'defect' ? 'bad' : r.key === 'ok' ? 'good' : '' }))}
                          />
                        </div>
                        {c.result === 'defect' && (
                          <div className="vh-defect">
                            <label className="cc-field"><span>{h('checklist.note')}</span>
                              <input className="vh-input" value={c.note} maxLength={1000} placeholder={h('checklist.notePh')} onChange={(e) => setCheck(c.key, { note: e.target.value })} />
                            </label>
                            <div className="vh-defect-photo">
                              {c.photo && safeImageSrc(defectPreviews[c.photo]) ? <img src={safeImageSrc(defectPreviews[c.photo])} alt={h('checklist.photo')} /> : c.photo ? <span className="vh-photo-pending"><Camera size={16} aria-hidden="true" /></span> : null}
                              <label className="cc-btn-ghost vh-file-btn">
                                <Camera size={14} aria-hidden="true" /> {defectBusy === c.key ? h('checklist.uploading') : c.photo ? h('checklist.replacePhoto') : h('checklist.addPhoto')}
                                <input type="file" accept="image/jpeg,image/png,image/webp,image/heic" hidden aria-label={h('checklist.photo')} disabled={!!defectBusy} onChange={(e) => { onDefectPhoto(c.key, e.target.files?.[0]); e.target.value = '' }} />
                              </label>
                            </div>
                          </div>
                        )}
                      </li>
                    ))}
                  </ul>
                  {photoError && <p className="vh-note" role="alert">{photoError}</p>}
                </Card>
              )}

              {stepKey === 'equipment' && (
                <Card title={h('equipment.title')} sub={h('equipment.sub')}>
                  <ul className="vh-checklist" data-testid="wizard-equipment">
                    {form.equipment.map((e) => {
                      const meta = equipmentMeta(e.key) || {}
                      const expired = e.present === true && isExpired(e.expiry)
                      return (
                        <li key={e.key} className={`vh-check-row ${e.present === false ? 'defect' : e.present === true ? 'ok' : 'todo'}`}>
                          <div className="vh-check-main">
                            <span className="vh-check-label"><Package size={14} aria-hidden="true" /> {h(`equipment.items.${e.key}`)}</span>
                            <Choice
                              name={`eq-${e.key}`} label={h(`equipment.items.${e.key}`)} value={e.present}
                              onChange={(v) => setEquip(e.key, { present: v })}
                              options={[{ value: true, label: h('equipment.present'), tone: 'good' }, { value: false, label: h('equipment.missing'), tone: 'bad' }]}
                            />
                          </div>
                          {e.present === true && (meta.counted || meta.hasExpiry) && (
                            <div className="vh-defect">
                              {meta.counted && (
                                <label className="cc-field"><span>{h('equipment.count')}</span>
                                  <input className="vh-input" type="number" min="1" step="1" inputMode="numeric" value={e.count ?? ''} onChange={(ev) => setEquip(e.key, { count: ev.target.value })} />
                                </label>
                              )}
                              {meta.hasExpiry && (
                                <label className="cc-field"><span>{h('equipment.expiry')}</span>
                                  <input className="vh-input" type="date" value={e.expiry || ''} onChange={(ev) => setEquip(e.key, { expiry: ev.target.value })} />
                                  {expired && <span className="cc-pill bad">{h('equipment.expired')}</span>}
                                </label>
                              )}
                            </div>
                          )}
                        </li>
                      )
                    })}
                  </ul>
                </Card>
              )}

              {stepKey === 'documents' && (
                <Card title={h('documents.title')} sub={h('documents.sub')}>
                  <ul className="vh-checklist" data-testid="wizard-documents">
                    {form.documents.map((d) => (
                      <li key={d.key} className={`vh-check-row ${d.present === false ? 'defect' : d.present === true ? 'ok' : 'todo'}`}>
                        <div className="vh-check-main">
                          <span className="vh-check-label"><FileCheck2 size={14} aria-hidden="true" /> {h(`documents.items.${d.key}`)}</span>
                          <Choice
                            name={`doc-${d.key}`} label={h(`documents.items.${d.key}`)} value={d.present}
                            onChange={(v) => setDoc(d.key, { present: v })}
                            options={[{ value: true, label: h('documents.carried'), tone: 'good' }, { value: false, label: h('documents.missing'), tone: 'bad' }]}
                          />
                        </div>
                      </li>
                    ))}
                  </ul>
                </Card>
              )}

              {stepKey === 'damage' && (
                <div className="vh-grid">
                  <div className="vh-col">
                    <Card title={h('ui.overallCondition')}>
                      <div className="vh-radio-row four" role="radiogroup" aria-label={h('ui.overallCondition')}>
                        {CONDITIONS.map((c) => (
                          <label key={c} className={`vh-radio ${form.condition_rating === c ? 'on' : ''}`}>
                            <input type="radio" name="vh-cond" value={c} checked={form.condition_rating === c} onChange={() => setF('condition_rating', c)} />
                            <span><b>{condLabel(c)}</b></span>
                          </label>
                        ))}
                      </div>
                    </Card>
                    <Card title={h('ui.cleanliness')}>
                      <div className="vh-radio-row" role="radiogroup" aria-label={h('ui.cleanliness')}>
                        {CLEANLINESS.map((c) => (
                          <label key={c} className={`vh-radio ${form.cleanliness === c ? 'on' : ''}`}>
                            <input type="radio" name="vh-clean" value={c} checked={form.cleanliness === c} onChange={() => setF('cleanliness', c)} />
                            <span><b>{cleanLabel(c)}</b></span>
                          </label>
                        ))}
                      </div>
                    </Card>
                    <Card title={h('damage.photosTitle')} sub={h('ui.photosSub')}>
                      <div className="vh-photo-grid">
                        {(form.photos || []).map((ref) => (
                          <div key={ref} className="vh-photo-tile">
                            {safeImageSrc(photoPreviews[ref])
                              ? <img src={safeImageSrc(photoPreviews[ref])} alt={h('ui.handoverPhoto')} />
                              : <span className="vh-photo-pending"><Camera size={18} aria-hidden="true" /></span>}
                            <button type="button" className="vh-photo-del" onClick={() => removePhoto(ref)} aria-label={h('ui.removePhoto')}><X size={13} /></button>
                          </div>
                        ))}
                        <button type="button" className="vh-photo-add" onClick={() => photoInputRef.current?.click()} disabled={photoBusy}>
                          <Camera size={20} aria-hidden="true" />
                          <span>{photoBusy ? h('ui.uploading') : h('ui.addPhotos')}</span>
                        </button>
                        <input ref={photoInputRef} type="file" accept="image/jpeg,image/png,image/webp,image/heic" multiple hidden aria-label={h('ui.addHandoverPhotos')} onChange={onAddPhotos} />
                      </div>
                      {photoError && <p className="vh-note" role="alert">{photoError}</p>}
                    </Card>
                  </div>
                  <div className="vh-col">
                    <Card
                      title={h('ui.markDamage')}
                      sub={h('ui.markDamageSub')}
                      action={carryMarks.length > 0 && !hasCarried ? <button type="button" className="cc-btn-ghost" onClick={carryOver} data-testid="carry-over"><History size={14} aria-hidden="true" /> {h('damage.carryOver', { count: carryMarks.length })}</button> : undefined}
                    >
                      {hasCarried && <p className="vh-hint">{h('damage.carriedDone')}</p>}
                      <HandoverDamageMarker stem={artStem} views={artViews} marks={form.marks} onChange={setMarks} />
                    </Card>
                  </div>
                </div>
              )}

              {stepKey === 'outcome' && (
                <div className="vh-grid">
                  <div className="vh-col">
                    <Card title={h('outcome.title')} sub={h('outcome.sub')}>
                      <div className="vh-radio-row" role="radiogroup" aria-label={h('outcome.title')} data-testid="wizard-fit">
                        {[
                          { v: true, label: h('outcome.fit'), sub: h('outcome.fitSub'), icon: CheckCircle2 },
                          { v: false, label: h('outcome.unfit'), sub: h('outcome.unfitSub'), icon: AlertTriangle },
                        ].map((o) => (
                          <label key={String(o.v)} className={`vh-radio ${form.fit_to_drive === o.v ? `on ${o.v ? '' : 'bad'}` : ''}`}>
                            <input type="radio" name="vh-fit" checked={form.fit_to_drive === o.v} onChange={() => setF('fit_to_drive', o.v)} />
                            <o.icon size={18} aria-hidden="true" />
                            <span><b>{o.label}</b><small>{o.sub}</small></span>
                          </label>
                        ))}
                      </div>
                      <label className="cc-field">
                        <span>{h('outcome.notes')}</span>
                        <textarea className="vh-input vh-textarea tall" aria-label={h('outcome.notes')} placeholder={h('outcome.notesPh')} value={form.notes} maxLength={8000} onChange={(e) => setF('notes', e.target.value)} />
                      </label>
                    </Card>
                  </div>
                  <div className="vh-col">
                    <Card title={h('outcome.defectsTitle')}>
                      {defects.length === 0 ? <div className="cc-empty">{h('outcome.noDefects')}</div> : (
                        <ul className="vh-defect-list">
                          {defects.map((d) => <li key={d.key}><AlertTriangle size={13} aria-hidden="true" /> <b>{t(`handover.checklist.items.${d.key}`)}</b>{d.note ? `: ${d.note}` : ''}</li>)}
                        </ul>
                      )}
                      {(eqIssues.missing.length > 0 || eqIssues.expired.length > 0) && (
                        <p className="vh-note">{h('review.missingList', { list: [...eqIssues.missing, ...eqIssues.expired].join(', ') })}</p>
                      )}
                    </Card>
                  </div>
                </div>
              )}

              {stepKey === 'signatures' && (() => {
                const parties = partiesFor(form.handover_type)
                const nameOf = (party) => (party === parties.driverParty ? form.driver_name : form.other_party)
                const pad = (party, key, label) => (
                  <Card key={party} title={label} sub={nameOf(party) ? h('ui.signedBy', { name: nameOf(party) }) : h('ui.nameThisPerson')}>
                    {signModes[party] === SIGN_BLOCKED ? (
                      <p className="vh-note" data-testid={`wizard-blocked-${party}`}>{h('ui.blockedOther', { name: nameOf(party) || h('ui.thisPerson') })}</p>
                    ) : cannotSignNow(signModes[party]) ? (
                      <p className="vh-note" data-testid={`wizard-other-account-${party}`}>{h('ui.oneAccount', { name: nameOf(party) || h('ui.thisPerson') })}</p>
                    ) : form[key] ? (
                      <div className="vh-sig">
                        <SignatureView value={form[key]} label={null} name={nameOf(party) || null} />
                        <button type="button" className="cc-btn-ghost" onClick={() => { setF(key, null); setSignKey((k) => k + 1) }}><PenLine size={14} aria-hidden="true" /> {h('ui.signAgain')}</button>
                      </div>
                    ) : (
                      <div className="vh-sig-pad">
                        <SignatureCapture key={`${key}-${signKey}`} label={h('ui.signHere')} onChange={(svg) => setF(key, svg)} height={150} />
                      </div>
                    )}
                    {signModes[party] === SIGN_ON_BEHALF && (
                      <label className="vh-check" data-testid={`wizard-on-behalf-${party}`}>
                        <input type="checkbox" checked={!!form[`behalf_${party}`]} onChange={(e) => setF(`behalf_${party}`, e.target.checked)} />
                        {onBehalfPrompt(nameOf(party))}. {h('ui.onBehalfNote')}
                      </label>
                    )}
                  </Card>
                )
                return (
                  <div className="vh-grid">
                    <div className="vh-col">
                      {pad(PARTY_HANDING, 'sig_handing', h('ui.handingSig'))}
                      {pad(PARTY_RECEIVING, 'sig_receiving', h('ui.receivingSig'))}
                      <p className="vh-hint">{h('ui.bothSign')}</p>
                    </div>
                    <div className="vh-col">
                      <Card title={h('ui.location')} sub={h('ui.locationSub')}>
                        {location.reading ? (
                          <HandoverLocation
                            location={location.reading.status === 'captured' ? { lat: location.reading.lat, lng: location.reading.lng, accuracy: location.reading.accuracy } : null}
                            status={location.reading.status}
                            label={form.asset_no.trim().toUpperCase() || h('ui.handover')}
                          />
                        ) : <p className="vh-note">{h('ui.locationNotRead')}</p>}
                        {location.reading?.message && <p className="vh-hint">{location.reading.message}</p>}
                        <button type="button" className="cc-btn-ghost" onClick={readLocation} disabled={location.busy}>
                          {location.busy ? h('ui.readingLocation') : location.reading ? h('ui.readLocationAgain') : h('ui.readLocation')}
                        </button>
                      </Card>
                    </div>
                  </div>
                )
              })()}

              {stepKey === 'complete' && (
                <Card title={h('ui.reviewTitle')} sub={h('ui.reviewSub')}>
                  <div className="vh-review">
                    <InfoField label={h('ui.vehicle')} value={form.asset_no.trim().toUpperCase()} />
                    <InfoField label={h('review.type')} value={typeLabel(form.handover_type)} />
                    {typeMeta.needsShift && <InfoField label={h('review.shift')} value={form.shift ? h(`shift.${form.shift}`) : null} />}
                    {typeMeta.needsToSite && <InfoField label={h('review.toSite')} value={form.to_site.trim().toUpperCase() || null} />}
                    <InfoField label={checkout ? roleText('receiving') : roleText('handing')} value={form.driver_name} />
                    <InfoField label={checkout ? roleText('handing') : roleText('receiving')} value={form.other_party} />
                    <InfoField label={h('ui.handoverAt')} value={form.handover_at ? fmtDateTime(form.handover_at) : h('ui.now')} />
                    <InfoField label={h('ui.odometer')} value={num(form.odometer_km) != null ? kmText(form.odometer_km) : null} />
                    <InfoField label={h('ui.fuelLevel')} value={num(form.fuel_level_pct) != null ? fmtFuel(form.fuel_level_pct) : null} />
                    <InfoField label={h('review.adblue')} value={num(form.adblue_pct) != null ? fmtFuel(form.adblue_pct) : null} />
                    <InfoField label={h('review.issuesReviewed')} value={!issues?.hasIssues ? h('review.noIssues') : form.open_issues_reviewed ? h('review.reviewed') : h('review.notReviewed')} />
                    <InfoField label={h('review.checklist')} value={h('review.checklistValue', { ok: csum.ok, defect: csum.defect, na: csum.na })} />
                    <InfoField label={h('review.equipment')} value={eqIssues.missing.length || eqIssues.expired.length ? h('review.missingList', { list: [...eqIssues.missing, ...eqIssues.expired].join(', ') }) : h('review.equipmentAll')} />
                    <InfoField label={h('review.documents')} value={docsMissing.length ? h('review.missingList', { list: docsMissing.join(', ') }) : h('review.documentsAll')} />
                    <InfoField label={h('review.fit')} value={form.fit_to_drive === true ? h('review.yes') : form.fit_to_drive === false ? h('review.no') : h('review.notSet')} />
                    <InfoField label={h('ui.overallCondition')} value={condLabel(form.condition_rating)} />
                    <InfoField label={h('ui.cleanliness')} value={cleanLabel(form.cleanliness)} />
                    <InfoField label={h('ui.damageMarks')} value={String(form.marks.length)} />
                    <InfoField label={h('ui.photos')} value={(form.photos || []).length ? h('ui.photosAdded', { count: form.photos.length }) : null} />
                    <InfoField label={h('ui.handingSig')} value={form.sig_handing ? h('ui.signed') : h('ui.notSigned')} />
                    <InfoField label={h('ui.receivingSig')} value={form.sig_receiving ? h('ui.signed') : h('ui.notSigned')} />
                    <InfoField label={h('ui.hourMeter')} value={num(form.hour_meter) != null ? t('handover.units.hours', { value: fmtInt(num(form.hour_meter)) }) : null} />
                    <InfoField label={h('ui.locationShort')} value={location.reading?.status === 'captured' ? h('ui.recordedShort') : location.reading ? h('ui.notAvailable') : h('ui.readWhenCompleted')} />
                  </div>
                  <HandoverDamageMarker stem={artStem} views={artViews} marks={form.marks} compact />
                  {form.notes && <p className="vh-review-notes">{form.notes}</p>}
                  {saveError && <p className="vh-error" role="alert"><AlertTriangle size={14} aria-hidden="true" /> {saveError}</p>}
                </Card>
              )}

              {stepErrors.length > 0 && (
                <div className="cc-card vh-banner bad" role="alert">
                  <AlertTriangle size={17} aria-hidden="true" />
                  <div>{stepErrors.map((e) => <p key={e}>{e}</p>)}</div>
                </div>
              )}

              <div className="vh-footer">
                <button type="button" className="cc-btn-ghost" onClick={() => startWizard(form.handover_type)} disabled={saving}>{h('ui.cancel')}</button>
                <div className="vh-actions">
                  {step > 0 && <button type="button" className="cc-btn-ghost" onClick={back} disabled={saving}><ArrowLeft size={14} aria-hidden="true" /> {h('ui.back')}</button>}
                  {step < WIZARD_STEPS.length - 1
                    ? <button type="button" className="cc-btn-primary" onClick={next} disabled={failed}>{h('next', { step: nextLabel })} <ArrowRight size={14} aria-hidden="true" /></button>
                    : <button type="button" className="cc-btn-primary" onClick={completeHandover} disabled={saving || failed}><CheckCircle2 size={14} aria-hidden="true" /> {saving ? h('ui.saving') : h('ui.completeHandover')}</button>}
                </div>
              </div>
            </>
          )}
        </>
      )}

      {tab === 'register' && (
        <>
          <div className="cc-kpis vh-kpis">
            <Kpi icon={ClipboardCheck} tone="t-neutral" loading={kpiLoading} display={na ? 'N/A' : fmtInt(kpi.totalReports)} label={na ? rg('kpiReports') : rg('kpiReports30', { count: kpi.last30Days })} />
            <Kpi icon={LogOut} tone="t-neutral" loading={kpiLoading} display={na ? 'N/A' : fmtInt(kpi.checkoutCount)} label={rg('kpiCheckouts')} onClick={() => setDirectionFilter('checkout')} />
            <Kpi icon={LogIn} tone="t-neutral" loading={kpiLoading} display={na ? 'N/A' : fmtInt(kpi.checkinCount)} label={rg('kpiCheckins')} onClick={() => setDirectionFilter('checkin')} />
            <Kpi icon={Car} tone="t-neutral" loading={kpiLoading} display={na ? 'N/A' : fmtInt(kpi.stillOut)} label={rg('kpiStillOut')} />
            <Kpi icon={ShieldAlert} tone={kpi.poorConditionCount > 0 ? 't-red' : 't-neutral'} loading={kpiLoading} display={na ? 'N/A' : fmtRate(kpi.poorRate)} label={na ? rg('kpiPoor') : rg('kpiPoorOf', { poor: kpi.poorConditionCount, rated: kpi.ratedReports })} />
            <Kpi icon={AlertTriangle} tone={kpi.totalDamages > 0 ? 't-amber' : 't-neutral'} loading={kpiLoading} display={na ? 'N/A' : fmtRate(kpi.damageRate)} label={na ? rg('kpiDamage') : rg('kpiDamageLogged', { count: kpi.totalDamages })} onClick={() => setDamagedOnly(true)} />
            <Kpi icon={UserCheck} tone={kpi.pendingAcceptance > 0 ? 't-amber' : 't-neutral'} loading={kpiLoading} display={na || kpi.pendingAcceptance == null ? 'N/A' : fmtInt(kpi.pendingAcceptance)} label={h('register.pendingAcceptance')} onClick={tracksDecisions ? () => setDecisionFilter('pending') : undefined} />
            <Kpi icon={X} tone={kpi.refused > 0 ? 't-red' : 't-neutral'} loading={kpiLoading} display={na || kpi.refused == null ? 'N/A' : fmtInt(kpi.refused)} label={h('register.refused')} onClick={tracksDecisions ? () => setDecisionFilter('refused') : undefined} />
            <Kpi icon={Wrench} tone={kpi.unfit > 0 ? 't-red' : 't-neutral'} loading={kpiLoading} display={na || kpi.unfit == null ? 'N/A' : fmtInt(kpi.unfit)} label={h('register.unfit')} onClick={tracksDecisions ? () => setUnfitOnly(true) : undefined} />
          </div>
          <div className="vh-kpi-foot">
            <span><Fuel size={13} aria-hidden="true" /> {rg('avgFuel')} <b>{na ? (kpiLoading ? '...' : 'N/A') : fmtRate(kpi.avgFuelPct)}</b></span>
            <span><Users size={13} aria-hidden="true" /> {rg('driversInvolved')} <b>{na ? 'N/A' : fmtInt(kpi.distinctDrivers)}</b> {rg('across')} <b>{na ? 'N/A' : fmtInt(kpi.distinctAssets)}</b> {rg('assets')}</span>
            {hasFilters && !na && <span>{rg('filteredNote', { count: filtered.length })}</span>}
          </div>

          <div className="vh-row3">
            <Card title={rg('perMonth')} sub={rg('last12')}>
              <div className="vh-chart">
                {na ? <div className="cc-skel" style={{ height: '100%' }} />
                  : trendTotal === 0 ? <div className="cc-empty">{rg('noDated')}</div>
                    : <Bar data={trendData} options={trendOpts} aria-label={rg('perMonthAria')} role="img" />}
              </div>
            </Card>
            <Card title={rg('conditionMix')}>
              {na ? <div className="cc-skel" style={{ height: 150 }} />
                : filtered.length === 0 ? <div className="cc-empty">{rg('noRate')}</div>
                  : <Donut segments={mix.map((m, i) => ({ label: condLabel(m.key) || t('handover.values.notRated'), count: m.count, color: MIX_COLORS[i % MIX_COLORS.length], key: m.key }))} centerLabel={rg('reports')} onSelect={(s) => setConditionFilter(s.key)} />}
            </Card>
            <Card title={na ? rg('stillOut') : rg('stillOutCount', { count: stillOut.length })} sub={rg('stillOutSub')}>
              {na ? <div className="cc-skel" style={{ height: 150 }} />
                : stillOut.length === 0 ? <div className="cc-empty">{rg('allBack')}</div> : (
                  <div className="cc-list vh-scroll">
                    {stillOut.slice(0, 30).map((r) => (
                      <div key={r.id} className="cc-row">
                        <span className="cc-row-icon t-amber"><Truck size={15} aria-hidden="true" /></span>
                        <div className="cc-row-main">
                          <div className="cc-row-title"><bdi dir="ltr">{r.asset_no}</bdi></div>
                          <div className="cc-row-meta">{r.to_driver || rg('driverNotRecorded')}</div>
                        </div>
                        <span className="cc-row-time">{fmtDateTime(r.handover_at)}</span>
                      </div>
                    ))}
                  </div>
                )}
            </Card>
          </div>

          {!na && leaders.length > 0 && (
            <Card title={rg('mostDamage')}>
              <div className="cc-list">
                {leaders.map((l) => (
                  <div key={l.asset} className="cc-row">
                    <span className="cc-row-icon t-red"><ShieldAlert size={15} aria-hidden="true" /></span>
                    <div className="cc-row-main"><div className="cc-row-title"><bdi dir="ltr">{l.asset}</bdi></div><div className="cc-row-meta">{rg('nReports', { count: l.reports })}</div></div>
                    <span className="cc-pill warn">{rg('nDamages', { count: l.damages })}</span>
                    <span className="cc-pill bad">{rg('nPoor', { count: l.poor })}</span>
                  </div>
                ))}
              </div>
            </Card>
          )}

          <Card
            title={rg('register')}
            sub={na ? undefined : rg('ofReports', { shown: filtered.length, total: all.length })}
            action={(
              <div className="vh-actions">
                <button type="button" className="cc-btn-ghost" onClick={load} disabled={refreshing}><RefreshCw size={14} aria-hidden="true" /> {rg('refresh')}</button>
                <button type="button" className="cc-btn-ghost" onClick={doExcel} disabled={!filtered.length}><FileSpreadsheet size={14} aria-hidden="true" /> Excel</button>
                <button type="button" className="cc-btn-ghost" onClick={doPdf} disabled={!filtered.length}><FileText size={14} aria-hidden="true" /> PDF</button>
                <button type="button" className="cc-btn-primary" onClick={() => startWizard()} disabled={failed}><Plus size={14} aria-hidden="true" /> {h('newHandover')}</button>
              </div>
            )}
          >
            <div className="cc-filters vh-filters">
              <div className="cc-search">
                <Search size={15} aria-hidden="true" />
                <input aria-label={rg('search')} placeholder={rg('searchPh')} value={search} onChange={(e) => setSearch(e.target.value)} />
              </div>
              {countryOptions.length > 1 && (
                <label className="cc-field"><span>{rg('country')}</span>
                  <select className="cc-select" value={countryFilter} onChange={(e) => setCountryFilter(e.target.value)}>
                    <option value="">{rg('allCountries')}</option>
                    {countryOptions.map((c) => <option key={c} value={c}>{c}</option>)}
                  </select></label>
              )}
              <label className="cc-field"><span>{rg('type')}</span>
                <select className="cc-select" value={typeFilter} onChange={(e) => setTypeFilter(e.target.value)}>
                  <option value="">{h('register.allTypes')}</option>
                  {ALL_HANDOVER_TYPES.map((ty) => <option key={ty.key} value={ty.key}>{typeLabel(ty.key)}</option>)}
                </select></label>
              {tracksDecisions && (
                <label className="cc-field"><span>{h('register.decision')}</span>
                  <select className="cc-select" value={decisionFilter} onChange={(e) => setDecisionFilter(e.target.value)}>
                    <option value="">{h('register.anyDecision')}</option>
                    {RECEIVER_DECISIONS.map((d) => <option key={d.key} value={d.key}>{t(`handover.receipt.statuses.${d.key}`)}</option>)}
                  </select></label>
              )}
              <label className="cc-field"><span>{rg('condition')}</span>
                <select className="cc-select" value={conditionFilter} onChange={(e) => setConditionFilter(e.target.value)}>
                  <option value="">{rg('allConditions')}</option>
                  {CONDITIONS.map((c) => <option key={c} value={c}>{condLabel(c)}</option>)}
                  <option value={NOT_RATED}>{t('handover.values.notRated')}</option>
                </select></label>
              <label className="cc-field"><span>{rg('cleanliness')}</span>
                <select className="cc-select" value={cleanFilter} onChange={(e) => setCleanFilter(e.target.value)}>
                  <option value="">{rg('any')}</option>
                  {CLEANLINESS.map((c) => <option key={c} value={c}>{cleanLabel(c)}</option>)}
                </select></label>
              <label className="cc-field"><span>{rg('from')}</span><input type="date" className="vh-input" value={fromDate} onChange={(e) => setFromDate(e.target.value)} /></label>
              <label className="cc-field"><span>{rg('to')}</span><input type="date" className="vh-input" value={toDate} onChange={(e) => setToDate(e.target.value)} /></label>
              <label className="vh-check"><input type="checkbox" checked={damagedOnly} onChange={(e) => setDamagedOnly(e.target.checked)} /> {rg('onlyDamage')}</label>
              {tracksDecisions && <label className="vh-check"><input type="checkbox" checked={unfitOnly} onChange={(e) => setUnfitOnly(e.target.checked)} /> {h('register.unfitOnly')}</label>}
              {directionFilter && (
                <button type="button" className="cc-pill info" onClick={() => setDirectionFilter('')} aria-label={rg('clear')}>
                  {directionFilter === 'checkout' ? rg('kpiCheckouts') : rg('kpiCheckins')} <X size={11} aria-hidden="true" />
                </button>
              )}
              {hasFilters && <button type="button" className="cc-btn-ghost" onClick={clearFilters}><X size={14} aria-hidden="true" /> {rg('clear')}</button>}
            </div>
            {failed ? <div className="cc-empty">{rg('unavailable')}</div> : (
              <KitTable
                columns={columns}
                rows={filtered}
                getRowId={(r) => String(r.id)}
                loading={na}
                empty={all.length === 0 ? rg('emptyNone') : rg('emptyFiltered')}
              />
            )}
          </Card>
        </>
      )}

      {/* View */}
      <Modal open={!!viewing} onClose={() => setViewing(null)} title={dt('title', { asset: viewing?.asset_no ? `\u2066${viewing.asset_no}\u2069` : '' })} size="lg">
        {viewing && (
          <div className="cc vh-view">
            <div className="vh-review">
              <InfoField label={dt('type')} value={typeLabel(viewing.handover_type)} />
              {viewing.shift && <InfoField label={h('view.shift')} value={h(`shift.${viewing.shift}`)} />}
              {viewing.to_site && <InfoField label={h('view.toSite')} value={viewing.to_site} />}
              {num(viewing.adblue_pct) != null && <InfoField label={h('view.adblue')} value={fmtFuel(viewing.adblue_pct)} />}
              {hasFullHandoverColumns(viewing) && <InfoField label={h('view.fit')} value={viewing.fit_to_drive === true ? h('review.yes') : viewing.fit_to_drive === false ? h('review.no') : null} />}
              <InfoField label={dt('reportNo')} value={viewing.report_no} />
              <InfoField label={dt('handoverAt')} value={fmtDateTime(viewing.handover_at)} />
              <InfoField label={dt('fromDriver')} value={viewing.from_driver} />
              <InfoField label={dt('toDriver')} value={viewing.to_driver} />
              <InfoField label={dt('odometer')} value={num(viewing.odometer_km) != null ? kmText(viewing.odometer_km) : null} />
              <InfoField label={dt('fuel')} value={num(viewing.fuel_level_pct) != null ? fmtFuel(viewing.fuel_level_pct) : null} />
              <InfoField label={dt('condition')} value={condLabel(viewing.condition_rating)} />
              <InfoField label={dt('cleanliness')} value={viewing.cleanliness ? cleanLabel(viewing.cleanliness) : null} />
              <InfoField label={dt('damages')} value={String(damageCount(viewing))} />
              {viewing.document_no && <InfoField label={dt('documentNo')} value={viewing.document_no} />}
              {num(viewing.hour_meter) != null && <InfoField label={dt('hourMeter')} value={t('handover.units.hours', { value: fmtInt(num(viewing.hour_meter)) })} />}
              {viewing.site && <InfoField label={dt('site')} value={viewing.site} />}
            </div>
            {hasFullHandoverColumns(viewing) && <SavedChecks row={viewing} t={t} />}
            <SavedMarks row={viewing} country={activeCountry} />
            {viewing.notes && <p className="vh-review-notes">{viewing.notes}</p>}
            <div className="vh-view-section">
              <span className="vh-view-label">{dt('photos')}</span>
              <ViewPhotos row={viewing} />
            </div>
            <div className="vh-view-actions">
              <button type="button" className="cc-btn-ghost" onClick={() => downloadHandoverPdf(viewing)} disabled={pdfBusy}>
                <FileText size={14} aria-hidden="true" /> {pdfBusy ? dt('buildingPdf') : dt('downloadPdf')}
              </button>
              {pdfError && <p className="vh-error" role="alert"><AlertTriangle size={14} aria-hidden="true" /> {pdfError}</p>}
            </div>
            {viewing.signature_url && (
              <div className="vh-view-media">
                <SignatureView value={viewing.signature_url} label={dt('singleSig')} name={viewing.handover_type === 'checkin' ? (viewing.from_driver || null) : (viewing.to_driver || null)} />
              </div>
            )}
            <HandoverReceiptPanel handover={viewing} onDecided={() => { load(); refreshViewing(viewing.id) }} />
            <HandoverAuthorizationPanel handover={viewing} onSigned={() => { load(); refreshViewing(viewing.id) }} />
            <HandoverSignOffPanel handover={viewing} onDecided={() => { load(); refreshViewing(viewing.id) }} />
          </div>
        )}
      </Modal>

      {/* Edit */}
      <Modal open={!!editing} onClose={() => { if (!editSaving) setEditing(null) }} title={ed('title')} size="lg">
        <form onSubmit={saveEdit} className="space-y-4" noValidate>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <label className="block"><span className="label">{ed('assetNo')}</span>
              <input className="input w-full" required value={editForm.asset_no} maxLength={120} onChange={(e) => setE('asset_no', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('reportNo')}</span>
              <input className="input w-full" value={editForm.report_no} maxLength={120} onChange={(e) => setE('report_no', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('type')}</span>
              <select className="input w-full" value={editForm.handover_type} onChange={(e) => setE('handover_type', e.target.value)}>
                {ALL_HANDOVER_TYPES.map((ty) => <option key={ty.key} value={ty.key}>{typeLabel(ty.key)}</option>)}
              </select></label>
            <label className="block"><span className="label">{ed('at')}</span>
              <input className="input w-full" type="datetime-local" value={editForm.handover_at} onChange={(e) => setE('handover_at', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('fromDriver')}</span>
              <input className="input w-full" value={editForm.from_driver} maxLength={200} onChange={(e) => setE('from_driver', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('toDriver')}</span>
              <input className="input w-full" value={editForm.to_driver} maxLength={200} onChange={(e) => setE('to_driver', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('odometer')}</span>
              <input className="input w-full" type="number" step="1" min="0" value={editForm.odometer_km} onChange={(e) => setE('odometer_km', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('fuel')}</span>
              <input className="input w-full" type="number" step="1" min="0" max="100" value={editForm.fuel_level_pct} onChange={(e) => setE('fuel_level_pct', e.target.value)} /></label>
            <label className="block"><span className="label">{ed('condition')}</span>
              <select className="input w-full" value={editForm.condition_rating} onChange={(e) => setE('condition_rating', e.target.value)}>
                {CONDITIONS.map((c) => <option key={c} value={c}>{condLabel(c)}</option>)}
              </select></label>
            <label className="block"><span className="label">{ed('cleanliness')}</span>
              <select className="input w-full" value={editForm.cleanliness} onChange={(e) => setE('cleanliness', e.target.value)}>
                {CLEANLINESS.map((c) => <option key={c} value={c}>{cleanLabel(c)}</option>)}
              </select></label>
            {isSvg(editForm.signature_url) ? (
              <div className="block"><span className="label">{ed('signature')}</span>
                <SignatureView value={editForm.signature_url} label={ed('driver')} />
                <button type="button" className="btn-secondary text-sm mt-2" onClick={() => setE('signature_url', '')}>{ed('removeSig')}</button>
              </div>
            ) : (
              <label className="block"><span className="label">{ed('sigUrl')}</span>
                <input className="input w-full" type="url" placeholder="https://" value={editForm.signature_url} maxLength={2000} onChange={(e) => setE('signature_url', e.target.value)} /></label>
            )}
            <label className="block"><span className="label">{ed('photoUrl')}</span>
              <input className="input w-full" type="url" placeholder="https://" value={editForm.photo_url} maxLength={2000} onChange={(e) => setE('photo_url', e.target.value)} /></label>
          </div>
          <div className="cc">
            <span className="label">{ed('damage')}</span>
            <HandoverDamageMarker
              stem={editArt.stem}
              views={editArt.views}
              marks={editMarks.marks}
              onChange={(marks) => setEditMarks((m) => ({ ...m, marks, dirty: true }))}
              compact
            />
          </div>
          <label className="block"><span className="label">{ed('notes')}</span>
            <textarea className="input w-full min-h-[80px] resize-y" value={editForm.notes} maxLength={8000} onChange={(e) => setE('notes', e.target.value)} /></label>
          {editError && <p className="text-sm text-red-400" role="alert">{editError}</p>}
          <div className="flex items-center justify-end gap-2 pt-1">
            <button type="button" onClick={() => setEditing(null)} className="btn-secondary text-sm min-h-[44px]" disabled={editSaving}>{ed('cancel')}</button>
            <button type="submit" className="btn-primary text-sm min-h-[44px]" disabled={editSaving}>{editSaving ? ed('saving') : ed('save')}</button>
          </div>
        </form>
      </Modal>

      {/* Delete confirm */}
      <Modal
        open={!!confirmDelete}
        onClose={() => { if (!deleting) setConfirmDelete(null) }}
        title={ed('deleteTitle')}
        size="sm"
        footer={(
          <>
            <button type="button" onClick={() => setConfirmDelete(null)} className="btn-secondary text-sm min-h-[44px]" disabled={deleting}>{ed('cancel')}</button>
            <button type="button" onClick={doDelete} className="btn-danger text-sm inline-flex items-center gap-1.5 min-h-[44px]" disabled={deleting}>
              <Trash2 size={14} aria-hidden="true" /> {deleting ? ed('deleting') : ed('delete')}
            </button>
          </>
        )}
      >
        <p className="text-sm text-[var(--text-muted)]">
          <bdi dir="ltr">{confirmDelete?.asset_no || ed('report')}</bdi>, {typeLabel(confirmDelete?.handover_type)}, {fmtDateTime(confirmDelete?.handover_at)}. {ed('cannotUndo')}
        </p>
      </Modal>
    </div>
  )
}
