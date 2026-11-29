/**
 * VehicleWashing (route /vehicle-washing) - log vehicle washes, correct them,
 * schedule them and report on them.
 *
 * Four tabs:
 *   1. Reporting - date-range + site + wash-type filters (with quick
 *      ranges), volume KPI tiles, three charts (monthly trend line, washes by
 *      type doughnut, washes by site bar) and a due-for-wash list.
 *   2. Log - the full record register with its own filters (dates, site, asset,
 *      status, wash type), a downloadable Excel / PDF of exactly what is
 *      filtered on screen, and a row action to correct a record.
 *   3. Schedule - book a wash for a future date, see what is upcoming and what
 *      was scheduled and never done, and close a plan out as completed.
 *   4. Quick Log - a compact create form for a wash that has just happened.
 *
 * TWO RULES THIS PAGE EXISTS TO HOLD:
 *   - A scheduled wash is a PLAN, a different record from a completed one, and
 *     is never counted as work done. The engine enforces it; the UI keeps the
 *     two visually apart as well.
 *   - Washing is done in house at no charge, so it is reported on COMPLIANCE
 *     (was it washed, when, how often), never as a cost driver. Cost appears per
 *     record only, where 0 reads "No charge" and blank reads "Not recorded" -
 *     two different facts that must never be collapsed.
 *
 * Editing goes through correct_wash_record (V534), which records a correction
 * AGAINST the record so the original value stays visible in its history rather
 * than being silently overwritten.
 *
 * All maths live in the pure, unit-tested washAnalytics engine; this page is
 * presentation + orchestration only. Data is org-isolated and country + site
 * scoped by RLS. Honest loading / empty / error states, no fabricated data.
 */
import { useState, useEffect, useMemo, useCallback, useRef } from 'react'
import {
  Chart as ChartJS, CategoryScale, LinearScale, BarElement, ArcElement,
  PointElement, LineElement, Filler, Tooltip, Legend,
} from 'chart.js'
import { Bar, Doughnut, Line } from 'react-chartjs-2'
import {
  Droplets, LayoutDashboard, ClipboardList, Plus, X,
  MapPin, Layers, Car, TrendingUp, PieChart, BarChart3, CheckCircle2,
  AlertTriangle, Loader2, Save, FileSpreadsheet, FileText, Trash2, ExternalLink,
  ImagePlus, Image as ImageIcon, Pencil, CalendarClock, CalendarPlus, History,
  ListChecks, ShieldCheck, CalendarX, RefreshCw,
} from 'lucide-react'
import { Link } from 'react-router-dom'
import DownloadNotice from '../components/ui/DownloadNotice'
import PageHeader from '../components/ui/PageHeader'
import Card, { CardHeader } from '../components/ui/Card'
import DateField from '../components/ui/DateField'
import Modal from '../components/ui/Modal'
import NotInUseNotice from '../components/ui/NotInUseNotice'
import ReferencePicker from '../components/checklist/ReferencePicker'
import { useSettings } from '../contexts/SettingsContext'
import { useAuth } from '../contexts/AuthContext'
import { useLanguage } from '../contexts/LanguageContext'
import { washEntryPerson, washLabel } from '../lib/washLabels'
import { useReportMeta } from '../hooks/useReportMeta'
import { useFilterState } from '../hooks/useFilterState'
import {
  listWashRecords, washExportFleet, createWashRecord, deleteWashRecord, uploadWashPhoto,
  correctWashRecord, listWashCorrections, scheduleWash,
  WASH_TYPES, WASH_FORM_TYPES, WASH_STATUSES,
} from '../lib/api/washRecords'
import { getAssetByNo } from '../lib/api/assets'
import {
  summarizeWashes, filterWashes, washDue, overdueSchedules, upcomingSchedules,
  washCompliance, WASH_INTERVAL_DAYS,
} from '../lib/washAnalytics'
import { colorAt, categorical, withAlpha } from '../lib/reportColors'
import { applyExportPolicy, exportToExcel, reportFileName, reportDateLabel } from '../lib/exportUtils'
import { usePagedRows, TablePagination } from '../components/ui/TablePagination'
import EnterpriseTable from '../components/ui/EnterpriseTable'
import { resolveStorageUrl } from '../lib/storageRefs'
import { washVehicleKey } from '../lib/washReportPdf'
import { safeImageSrc } from '../lib/safeUrl'
import { toUserMessage } from '../lib/safeError'
import { enrichWashPeople } from '../lib/api/washRecords'
import { emptyWashDetails, staffWashActivity, washPhotoEvidence, washPhotosComplete } from '../lib/washDetails'
import WashDetailsForm from '../components/washing/WashDetailsForm'
import WashRecordViewer from '../components/washing/WashRecordViewer'
import { nextWashDueOf } from '../lib/washVerification'
import WashAdvancedFilters from '../components/washing/WashAdvancedFilters'
import { isMissingRelation } from '../lib/api/_client'
import { currentMonthToDate } from '../lib/defaultPeriod'

ChartJS.register(
  CategoryScale, LinearScale, BarElement, ArcElement,
  PointElement, LineElement, Filler, Tooltip, Legend,
)

const WRITE_ROLES = new Set(['Admin', 'Manager', 'Director'])

const WASH_FILTER_DEFAULTS = Object.freeze({
  search: '', status: 'all', site: 'all', area: 'all', type: 'all',
  region: 'all', vehicleType: 'all', enteredBy: 'all', correctedBy: 'all',
  washedBy: 'all', bay: 'all', photos: 'all', chemicals: 'all',
  corrections: 'all', dateBasis: 'wash', ...currentMonthToDate(),
})

const TABS = [
  { id: 'reporting', icon: LayoutDashboard },
  { id: 'register', icon: ListChecks },
  { id: 'staff', icon: BarChart3 },
  { id: 'schedule', icon: CalendarClock },
  { id: 'log', icon: ClipboardList },
]
/** Tabs only a writer may open. Reporting and Log are read surfaces. */
const WRITE_TABS = new Set(['log', 'schedule'])

// A wash always covers the whole vehicle, so the form asks only what has a
// purpose: vehicle, wash type (Exterior or Full), date, operator, site, notes,
// chemicals and before/after photos. Area, bay, odometer and status are not asked: they were
// filled on a handful of records, mean nothing for an in-house whole-vehicle
// wash, and a logged wash is done, so it is saved as Completed. The columns
// stay in the database and older values still show on the record. The type is
// left unchosen so it is a deliberate answer, as on the phone.
// See docs/washing/FIELD_PURPOSE.md.
const EMPTY_FORM = {
  asset_no: '', vehicle_type: '', site: '',
  wash_date: '', wash_type: '', washed_by: '',
  status: 'Completed', notes: '', shots: [],
}

const EMPTY_SCHEDULE = {
  asset_no: '', vehicle_type: '', site: '',
  wash_date: '', wash_type: 'Full', notes: '',
}

const MAX_PHOTOS = 6

const STATUS_TONE = {
  Completed: 'bg-emerald-500/15 text-emerald-300 border-emerald-500/30',
  Scheduled: 'bg-amber-500/15 text-amber-300 border-amber-500/30',
  Missed: 'bg-red-500/15 text-red-300 border-red-500/30',
  Cancelled: 'bg-slate-500/15 text-slate-300 border-slate-500/30',
}

/** Fields the correction dialog can restate, in the order they are shown. */
const EDIT_FIELDS = [
  { key: 'wash_date', label: 'fieldWashDate', type: 'date' },
  { key: 'wash_time', label: 'fieldWashTime', type: 'text', placeholder: 'HH:MM' },
  { key: 'status', label: 'fieldStatus', type: 'select', options: WASH_STATUSES, group: 'status' },
  { key: 'wash_type', label: 'fieldWashType', type: 'select', options: WASH_TYPES, group: 'types' },
  { key: 'asset_no', label: 'fieldAsset', type: 'text' },
  { key: 'vehicle_type', label: 'fieldVehicleType', type: 'text' },
  { key: 'site', label: 'fieldSite', type: 'text' },
  { key: 'washed_by', label: 'fieldOperator', type: 'text' },
  { key: 'notes', label: 'fieldNotes', type: 'text' },
]
/** Dictionary key (under washing.edit) for each correctable field. */
const EDIT_LABEL = { ...Object.fromEntries(EDIT_FIELDS.map((f) => [f.key, f.label])), wash_details: 'fieldDetails' }

/** Current local time as HH:MM (auto-captured at save; not user-editable). */
function nowHHMM() {
  const d = new Date()
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
}

const todayISO = () => {
  const d = new Date()
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}
function fmtDate(v, na = 'N/A') {
  if (!v) return na
  const d = new Date(v)
  return Number.isNaN(d.getTime()) ? String(v).slice(0, 10) : d.toLocaleDateString()
}
function fmtNum(v, na = 'N/A') {
  const n = Number(v)
  return Number.isFinite(n) ? n.toLocaleString() : na
}
function fmtStamp(v, na = 'N/A') {
  if (!v) return na
  const d = new Date(v)
  return Number.isNaN(d.getTime()) ? String(v) : `${d.toLocaleDateString()} ${d.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}`
}
/** A stored empty value renders as a word, never as a blank cell. */
function fmtWas(v, blank = '(blank)') {
  return v === null || v === undefined || String(v) === '' ? blank : String(v)
}

// Date helpers for the quick ranges.
function firstOfMonth() {
  const d = new Date()
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-01`
}
function firstOfYear() {
  return `${new Date().getFullYear()}-01-01`
}
function daysAgo(n) {
  const d = new Date()
  d.setDate(d.getDate() - n)
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`
}

// Shared light-legible chart options (grid var resolved by chartVarPlugin).
const AXIS = {
  x: { grid: { display: false }, ticks: { color: 'rgba(148,163,184,0.9)', font: { size: 10 } } },
  y: { beginAtZero: true, grid: { color: 'var(--panel-2)' }, ticks: { color: 'rgba(148,163,184,0.9)', font: { size: 10 }, precision: 0 } },
}

export default function VehicleWashing() {
  const { activeCountry, activeCurrency } = useSettings()
  const { profile, isSuperAdmin, hasPermission } = useAuth()
  const { t } = useLanguage()
  const NA = t('washing.common.na')
  const statusText = (v) => washLabel(t, 'status', v)
  const typeText = (v) => washLabel(t, 'types', v)
  // `t` changes identity whenever a lazy dictionary lands; the loader reads it
  // through a ref so a language load never triggers a second fetch.
  const tRef = useRef(t)
  tRef.current = t
  const canWrite = isSuperAdmin === true || WRITE_ROLES.has(profile?.role)
  const canCreate = canWrite || profile?.role === 'Fleet Supervisor'
  const canReadFleet = hasPermission?.('fleet_master') === true
  const reportMeta = useReportMeta(t('washing.page.reportTitle'))
  const [pdfBusy, setPdfBusy] = useState(false)
  const [pdfStatus, setPdfStatus] = useState('')
  const pdfLock = useRef(false)
  const dismissDownload = useCallback(() => setPdfStatus(''), [])

  const [tab, setTab] = useState('reporting')
  const [viewRow, setViewRow] = useState(null)
  const loadTicket = useRef(0)
  const [rows, setRows] = useState([])
  const [loading, setLoading] = useState(true)
  const [refreshing, setRefreshing] = useState(false)
  const [error, setError] = useState('')
  const [missing, setMissing] = useState(false)
  const [updatedAt, setUpdatedAt] = useState(null)

  // Reporting, Log and Staff use one URL-backed filter state. A drill-down or
  // browser Back action therefore cannot leave a hidden filter behind on a
  // different tab, and a filtered washing view can be shared like Inspections.
  const [filters, setFilter, clearFilters, , setFilters] = useFilterState(WASH_FILTER_DEFAULTS)

  // Quick-log form.
  const [form, setForm] = useState(() => ({ ...EMPTY_FORM, client_uuid: crypto.randomUUID(), wash_date: todayISO(), wash_details: emptyWashDetails() }))
  const setField = (k, v) => setForm((f) => ({ ...f, [k]: v }))
  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState('')
  const [formOk, setFormOk] = useState('')
  const assetLookupRef = useRef(0)

  // Master context (read-only) for the picked asset.
  const [master, setMaster] = useState(null)

  // Photos: form.shots holds { ref, stage, taken_at } with tp-storage:// refs,
  // exactly like the phone: at least one BEFORE and one AFTER photo, saved as
  // photos (before then after) + wash_details.photo_evidence. previews holds the
  // resolved signed URLs for the thumbnails, keyed by ref.
  const [previews, setPreviews] = useState({})
  const [photoBusy, setPhotoBusy] = useState(false)
  const [photoError, setPhotoError] = useState('')
  const photoInputRef = useRef(null)
  const photoStageRef = useRef('before')

  const regFilters = filters
  const setRegFilter = setFilter

  // Schedule form.
  const [sched, setSched] = useState({ ...EMPTY_SCHEDULE })
  const setSchedField = (k, v) => setSched((f) => ({ ...f, [k]: v }))
  const [schedSaving, setSchedSaving] = useState(false)
  const [schedError, setSchedError] = useState('')
  const [schedOk, setSchedOk] = useState('')
  const schedLookupRef = useRef(0)

  // Edit / correction dialog.
  const [editRow, setEditRow] = useState(null)
  const [editDraft, setEditDraft] = useState({})
  const [editReason, setEditReason] = useState('')
  const [editSaving, setEditSaving] = useState(false)
  const [editError, setEditError] = useState('')
  const [editOk, setEditOk] = useState('')
  const [corrections, setCorrections] = useState([])
  const [correctionsState, setCorrectionsState] = useState('idle') // idle | loading | ready | error

  // Delete confirm.
  const [confirmDelete, setConfirmDelete] = useState(null)
  const [deleting, setDeleting] = useState(false)

  const load = useCallback(async () => {
    const ticket = ++loadTicket.current
    setRefreshing(true)
    setError('')
    try {
      const data = await enrichWashPeople(await listWashRecords({
        country: activeCountry,
        // The reporting default is month-to-date. Keep the server read inside
        // that same window so the UI does not download the entire wash history.
        // Created-date mode uses client-side dates and therefore remains unbounded.
        from: filters.dateBasis === 'created' ? undefined : filters.from || undefined,
        to: filters.dateBasis === 'created' ? undefined : filters.to || undefined,
      }))
      const fleet = canReadFleet ? await washExportFleet(data) : []
      const fleetMap = new Map(fleet.map(v => [washVehicleKey(v),v]))
      if (ticket !== loadTicket.current) return
      setRows(data.map(r => ({ ...r, registration_no: fleetMap.get(washVehicleKey(r))?.registration_no, region: fleetMap.get(washVehicleKey(r))?.region })))
      setMissing(false)
      setUpdatedAt(new Date())
    } catch (err) {
      if (ticket !== loadTicket.current) return
      setRows([])
      if (isMissingRelation(err)) { setMissing(true); setRows([]) }
      else setError(toUserMessage(err, tRef.current('washing.page.loadFailed')))
    } finally {
      if (ticket === loadTicket.current) { setLoading(false); setRefreshing(false) }
    }
  }, [activeCountry, canReadFleet, filters.dateBasis, filters.from, filters.to])

  useEffect(() => { setLoading(true); setRows([]); setViewRow(null); load() }, [load, profile?.id, profile?.organisation_id])

  // Reporting KPI / chart summary (single pure pass over the reporting filters).
  const summary = useMemo(() => summarizeWashes(rows, filters), [rows, filters])

  // Log register (own filters).
  const regRows = useMemo(() => filterWashes(rows, regFilters), [rows, regFilters])
  // Paged, not capped. The register used to render regRows.slice(0, 500), so
  // wash 501 was unreachable. The downloads still cover the whole filtered set.

  // Schedule + due lists. `washDue` is fed the WHOLE record set, not the
  // reporting filter, because "this vehicle has not been washed for 12 days" is
  // a fleet fact and must not change because someone picked a date range.
  const dueList = useMemo(() => washDue(rows, null, {}), [rows])
  const overduePlans = useMemo(() => overdueSchedules(rows, {}), [rows])
  const upcomingPlans = useMemo(() => upcomingSchedules(rows, {}), [rows])
  // Fleet compliance: washing is reported on whether vehicles are washed on
  // their interval, never on money. Whole record set, same basis as dueList.
  const compliance = useMemo(() => washCompliance(rows, {}), [rows])
  const staffRows = useMemo(() => staffWashActivity(regRows), [regRows])

  // ── Chart data ────────────────────────────────────────────────────────────
  const trendData = useMemo(() => {
    const tr = summary.monthlyTrend
    const accent = colorAt(0)
    return {
      labels: tr.map((b) => b.label),
      datasets: [{
        label: t('washing.charts.washes'),
        data: tr.map((b) => b.count),
        borderColor: accent,
        backgroundColor: withAlpha(accent, 0.15),
        pointBackgroundColor: accent,
        borderWidth: 2,
        tension: 0.35,
        fill: true,
      }],
    }
  }, [summary.monthlyTrend, t])

  const typeData = useMemo(() => {
    const g = summary.byType
    const colors = categorical(g.length)
    return {
      labels: g.map((x) => typeText(x.key)),
      datasets: [{ data: g.map((x) => x.count), backgroundColor: colors, borderColor: colors, borderWidth: 1 }],
    }
  // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [summary.byType, t])

  const siteCountData = useMemo(() => {
    const g = summary.bySite.slice(0, 12)
    const colors = g.map((_, i) => colorAt(i))
    return {
      labels: g.map((x) => x.key),
      datasets: [{ label: t('washing.charts.washes'), data: g.map((x) => x.count), backgroundColor: colors, borderColor: colors, borderWidth: 1, borderRadius: 4 }],
    }
  }, [summary.bySite, t])

  const barOpts = { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: AXIS }
  const lineOpts = { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: AXIS }
  const doughnutOpts = {
    responsive: true, maintainAspectRatio: false, cutout: '58%',
    plugins: { legend: { position: 'right', labels: { color: 'rgba(148,163,184,0.95)', font: { size: 11 }, boxWidth: 12 } } },
  }

  // ── Quick ranges ──────────────────────────────────────────────────────────
  const quickRanges = [
    { id: 'month', label: t('washing.ranges.month'), from: firstOfMonth(), to: todayISO() },
    { id: '30', label: t('washing.ranges.days30'), from: daysAgo(30), to: todayISO() },
    { id: 'year', label: t('washing.ranges.year'), from: firstOfYear(), to: todayISO() },
    { id: 'all', label: t('washing.ranges.all'), from: '', to: '' },
  ]

  // ── Asset picker: on select, auto-fill vehicle type + site + country from the
  // fleet master (only when empty, never overwriting a typed value) and show a
  // read-only master context line. ─────────────────────────────────────────────
  const onAssetPick = useCallback(async (value) => {
    const assetNo = String(value || '').trim()
    setForm((f) => ({ ...f, asset_no: assetNo }))
    if (!assetNo) { setMaster(null); return }
    const ticket = ++assetLookupRef.current
    try {
      // Country-scoped: an identical asset code in another country is a
      // different machine (V376) and must not fill this wash record.
      const asset = await getAssetByNo(assetNo, activeCountry)
      if (ticket !== assetLookupRef.current) return
      setMaster(asset || null)
      if (asset) {
        setForm((f) => ({
          ...f,
          vehicle_type: f.vehicle_type || asset.vehicle_type || '',
          site: f.site || asset.site || '',
        }))
      }
    } catch { /* lookup is a convenience; never surface an error */ }
  }, [activeCountry])

  const resetForm = useCallback(() => {
    setForm({ ...EMPTY_FORM, client_uuid: crypto.randomUUID(), wash_date: todayISO(), wash_details: emptyWashDetails() })
    setMaster(null)
    setPreviews({})
    setPhotoError('')
  }, [])

  // ── Photos: validate + upload to the private bucket, storing tp-storage refs ─
  const pickPhotos = useCallback((stage) => {
    photoStageRef.current = stage
    photoInputRef.current?.click()
  }, [])

  const onAddPhotos = useCallback(async (e) => {
    const files = Array.from(e.target?.files || [])
    if (photoInputRef.current) photoInputRef.current.value = ''
    if (!files.length) return
    const stage = photoStageRef.current === 'after' ? 'after' : 'before'
    setPhotoError('')
    setPhotoBusy(true)
    try {
      let added = 0
      for (const file of files) {
        // Cap using the latest known count to avoid exceeding MAX_PHOTOS.
        if ((form.shots?.length || 0) + added >= MAX_PHOTOS) break
        const ref = await uploadWashPhoto(file, (form.shots?.length || 0) + added)
        added += 1
        let url = null
        try { url = await resolveStorageUrl(ref) } catch { /* preview best-effort */ }
        // The file's own timestamp is when the photo was taken; fall back to now.
        const takenAt = Number.isFinite(file.lastModified) && file.lastModified > 0 ? new Date(file.lastModified) : new Date()
        setForm((f) => ({ ...f, shots: [...(f.shots || []), { ref, stage, taken_at: takenAt.toISOString() }] }))
        setPreviews((p) => ({ ...p, [ref]: url }))
      }
    } catch (err) {
      setPhotoError(toUserMessage(err, t('washing.quick.photoFailed')))
    } finally {
      setPhotoBusy(false)
    }
  }, [form.shots, t])

  const removePhoto = useCallback((ref) => {
    setForm((f) => ({ ...f, shots: (f.shots || []).filter((s) => s.ref !== ref) }))
    setPreviews((p) => { const n = { ...p }; delete n[ref]; return n })
  }, [])

  const submitForm = useCallback(async (e) => {
    e?.preventDefault?.()
    setFormError(''); setFormOk('')
    if (!String(form.asset_no || '').trim()) { setFormError(t('washing.quick.assetRequired')); return }
    if (!WASH_FORM_TYPES.includes(form.wash_type)) { setFormError(t('washing.quick.typeRequired')); return }
    if (!washPhotosComplete(form.shots)) { setFormError(t('washing.quick.photosRequired')); return }
    setSaving(true)
    try {
      const { shots, ...rest } = form
      const { photos, photo_evidence } = washPhotoEvidence(shots)
      const created = await createWashRecord({
        ...rest,
        photos,
        wash_details: { ...(rest.wash_details || emptyWashDetails()), photo_evidence },
        status: 'Completed',
        wash_date: form.wash_date || todayISO(),
        wash_time: nowHHMM(),               // captured automatically at save
        country: activeCountry !== 'All' ? activeCountry : null,
      })
      if (created) setRows((r) => [created, ...r.filter(x => x.id !== created.id)])
      setFormOk(t('washing.quick.ok'))
      resetForm()
      setUpdatedAt(new Date())
    } catch (err) {
      setFormError(toUserMessage(err, t('washing.quick.failed')))
    } finally {
      setSaving(false)
    }
  }, [form, activeCountry, resetForm, t])

  // ── Schedule a future wash ────────────────────────────────────────────────
  const onSchedAssetPick = useCallback(async (value) => {
    const assetNo = String(value || '').trim()
    setSched((f) => ({ ...f, asset_no: assetNo }))
    if (!assetNo) return
    const ticket = ++schedLookupRef.current
    try {
      const asset = await getAssetByNo(assetNo, activeCountry)
      if (ticket !== schedLookupRef.current || !asset) return
      setSched((f) => ({
        ...f,
        vehicle_type: f.vehicle_type || asset.vehicle_type || '',
        site: f.site || asset.site || '',
      }))
    } catch { /* lookup is a convenience; never surface an error */ }
  }, [activeCountry])

  const submitSchedule = useCallback(async (e) => {
    e?.preventDefault?.()
    setSchedError(''); setSchedOk('')
    if (!String(sched.asset_no || '').trim()) { setSchedError(t('washing.schedule.assetRequired')); return }
    if (!sched.wash_date) { setSchedError(t('washing.schedule.dateRequired')); return }
    setSchedSaving(true)
    try {
      const created = await scheduleWash({
        ...sched,
        country: activeCountry !== 'All' ? activeCountry : null,
      })
      if (created) setRows((r) => [created, ...r])
      setSchedOk(t('washing.schedule.ok', { date: fmtDate(sched.wash_date, NA) }))
      setSched({ ...EMPTY_SCHEDULE })
      setUpdatedAt(new Date())
    } catch (err) {
      setSchedError(toUserMessage(err, t('washing.schedule.failed')))
    } finally {
      setSchedSaving(false)
    }
  }, [sched, activeCountry, t, NA])

  // ── Edit / correct ────────────────────────────────────────────────────────
  const openEdit = useCallback(async (row) => {
    if (!row) return
    setEditRow(row)
    setEditError(''); setEditOk(''); setEditReason('')
    const draft = {}
    for (const f of EDIT_FIELDS) {
      const v = row[f.key]
      draft[f.key] = v === null || v === undefined ? '' : String(v).slice(0, f.key === 'wash_date' ? 10 : 4000)
    }
    draft.wash_details = row.wash_details || emptyWashDetails()
    setEditDraft(draft)
    setCorrections([])
    setCorrectionsState('loading')
    try {
      const hist = await listWashCorrections(row.id)
      setCorrections(Array.isArray(hist) ? hist : [])
      setCorrectionsState('ready')
    } catch {
      // "we could not look" is not "nothing was corrected" - say so.
      setCorrectionsState('error')
    }
  }, [])

  const closeEdit = useCallback(() => {
    setEditRow(null); setEditDraft({}); setEditReason('')
    setCorrections([]); setCorrectionsState('idle'); setEditError(''); setEditOk('')
  }, [])

  /** Fields the draft genuinely changes (the RPC skips no-ops too; this keeps the UI honest). */
  const editChanged = useMemo(() => {
    if (!editRow) return []
    return EDIT_FIELDS.filter((f) => {
      const before = editRow[f.key] === null || editRow[f.key] === undefined ? '' : String(editRow[f.key])
      const after = String(editDraft[f.key] ?? '')
      return before.slice(0, f.key === 'wash_date' ? 10 : undefined) !== after
    }).map((f) => f.key).concat(JSON.stringify(editRow.wash_details || emptyWashDetails()) !== JSON.stringify(editDraft.wash_details) ? ['wash_details'] : [])
  }, [editRow, editDraft])

  const saveCorrection = useCallback(async () => {
    if (!editRow) return
    setEditError(''); setEditOk('')
    if (!editChanged.length) { setEditError(t('washing.edit.nothingChanged')); return }
    if (String(editReason || '').trim().length < 4) {
      setEditError(t('washing.edit.reasonRequired'))
      return
    }
    setEditSaving(true)
    try {
      const patch = {}
      for (const k of editChanged) patch[k] = editDraft[k]
      const res = await correctWashRecord(editRow.id, patch, editReason)
      if (!res || res.ok !== true) {
        const reason = res?.reason
        setEditError(
          reason === 'forbidden' ? t('washing.edit.forbidden')
            : reason === 'not_found' ? t('washing.edit.notFound')
              : reason === 'unavailable' ? t('washing.edit.unavailable')
                : t('washing.edit.failed'),
        )
        return
      }
      const updated = { ...editRow, ...patch, ...(res.record || {}) }
      setRows((r) => r.map((x) => (x.id === editRow.id ? updated : x)))
      setEditRow(updated)
      setEditOk(res.changed === 1 ? t('washing.edit.okOne') : t('washing.edit.okMany', { count: res.changed }))
      setEditReason('')
      setUpdatedAt(new Date())
      setCorrectionsState('loading')
      try {
        const hist = await listWashCorrections(updated.id)
        setCorrections(Array.isArray(hist) ? hist : [])
        setCorrectionsState('ready')
      } catch { setCorrectionsState('error') }
    } catch (err) {
      setEditError(toUserMessage(err, t('washing.edit.failed')))
    } finally {
      setEditSaving(false)
    }
  }, [editRow, editDraft, editChanged, editReason, t])

  /**
   * Close a scheduled wash out as done. This is a STATUS CORRECTION through the
   * same RPC, never a second write path, so completing a plan leaves the same
   * audit trail as any other change.
   */
  const completeSchedule = useCallback(async (row) => {
    await openEdit(row)
    setEditDraft(d => ({ ...d, status: 'Completed', wash_date: todayISO(), wash_time: nowHHMM() }))
    setEditReason(t('washing.schedule.completedReason'))
  }, [openEdit, t])

  const doDelete = useCallback(async () => {
    if (!confirmDelete) return
    setDeleting(true)
    try {
      await deleteWashRecord(confirmDelete.id)
      setRows((r) => r.filter((x) => x.id !== confirmDelete.id))
      setConfirmDelete(null)
    } catch (err) {
      setError(toUserMessage(err, t('washing.delete.failed')))
    } finally {
      setDeleting(false)
    }
  }, [confirmDelete, t])

  // ── Exports (whatever is filtered on screen) ──────────────────────────────
  // Every column carries something: area, bay and cost are left out because a
  // wash is the whole vehicle, done in house at no charge, and those fields
  // were almost never filled (docs/washing/FIELD_PURPOSE.md). The record view
  // and the vehicle PDF still show an older value when a record has one.
  const EXPORT_COLS = ['wash_date', 'wash_time', 'asset_no', 'vehicle_type', 'wash_type', 'site', 'washed_by', 'status', 'entered_by', 'username', 'received_at', 'chemicals']
  const EXPORT_HEADERS = ['hDate', 'hTime', 'hAsset', 'hVehicleType', 'hWashType', 'hSite', 'hOperator', 'hStatus', 'hEnteredBy', 'hUsername', 'hReceived', 'hChemicals'].map((k) => t(`washing.export.${k}`))
  const exportRowsFrom = (list) => (Array.isArray(list) ? list : []).map((r) => ({
    wash_date: r.wash_date ? String(r.wash_date).slice(0, 10) : '',
    wash_time: r.wash_time || '',
    asset_no: r.asset_no || '',
    vehicle_type: r.vehicle_type || '',
    wash_type: r.wash_type || '',
    site: r.site || '',
    washed_by: r.washed_by || '',
    status: r.status || '',
    entered_by: washEntryPerson(t, r), username: r.entry_username || '', received_at: r.created_at || '',
    chemicals: r.wash_details?.chemical_status === 'none' ? t('washing.export.noChemical') : (r.wash_details?.chemicals || []).map(c => [c.name,c.manufacturer,c.quantity,c.unit,c.dilution,c.sds_url].filter(Boolean).join(' / ')).join('; ') || t('washing.common.notRecorded'),
  }))
  const exportExcel = async (list, label = t('washing.export.label')) => {
    if (pdfLock.current) return
    pdfLock.current = true; setPdfBusy(true); setPdfStatus(t('washing.export.preparingExcel'))
    try {
      if (applyExportPolicy(list).length !== list.length) throw new Error(t('washing.export.limit'))
      const name = reportFileName(label, reportDateLabel())
      await exportToExcel(exportRowsFrom(list), EXPORT_COLS, EXPORT_HEADERS, name, t('washing.export.sheet'), { title: label, currency: activeCurrency })
      setPdfStatus(t('washing.export.excelSaved', { count: list.length }))
    } catch (err) { setPdfStatus(toUserMessage(err, t('washing.export.excelFailed'))) }
    finally { pdfLock.current = false; setPdfBusy(false) }
  }
  const exportPdf = async (list, label = t('washing.export.label'), selection = regFilters) => {
    if (pdfLock.current) return
    pdfLock.current = true; setPdfBusy(true); setPdfStatus(t('washing.export.preparingPdf'))
    try {
      const { exportVehicleWashPdf } = await import('../lib/washReportPdf')
      let selected = list
      if (hasPermission?.('fleet_master')) {
        const fleet = await washExportFleet(list)
        const identity = new Map(fleet.map(r => [washVehicleKey(r), r]))
        selected = list.map(r => ({ ...r, registration_no: identity.get(washVehicleKey(r))?.registration_no, region: identity.get(washVehicleKey(r))?.region }))
      }
      const result = await exportVehicleWashPdf(selected, { ...reportMeta, filters: selection, filename: reportFileName(label, reportDateLabel()),
        onProgress: (done, total) => setPdfStatus(t('washing.export.photosProgress', { done, total })) })
      setPdfStatus(t(result.vehicles === 1 ? 'washing.export.pdfSavedOne' : 'washing.export.pdfSavedMany', { vehicles: result.vehicles, attached: result.totalPhotos - result.missingPhotos })
        + (result.missingPhotos ? t('washing.export.pdfMissing', { missing: result.missingPhotos }) : ''))
    } catch (err) { setPdfStatus(toUserMessage(err, t('washing.export.pdfFailed'))) }
    finally { pdfLock.current = false; setPdfBusy(false) }
  }
  const exportVehiclePdf = row => exportPdf(regRows.filter(r => washVehicleKey(r) === washVehicleKey(row)), t('washing.export.vehicleLabel', { asset: row.asset_no }), { ...regFilters, assetNo: row.asset_no })

  // Keep the washing register on the shared SaaS table. The final View column
  // is fixed so opening the operational record is always in the same place.
  const washRecordColumns = [
    { id: 'wash_date', header: t('washing.register.colDate'), accessorFn: (row) => row.wash_date || '', size: 110,
      cell: ({ row }) => <span className="text-[var(--text-secondary)]">{fmtDate(row.original.wash_date, NA)}</span> },
    { id: 'asset_no', header: t('washing.register.colAsset'), accessorFn: (row) => row.asset_no || '', size: 120,
      cell: ({ row }) => row.original.asset_no ? (
        <Link onClick={(event) => event.stopPropagation()} to={`/asset-management/${encodeURIComponent(row.original.asset_no)}`} className="inline-flex items-center gap-1 text-blue-400 hover:text-blue-300" dir="ltr">
          {row.original.asset_no} <ExternalLink size={11} className="opacity-70" />
        </Link>
      ) : <span className="text-[var(--text-muted)]">{NA}</span> },
    { id: 'wash_type', header: t('washing.register.colWashType'), accessorFn: (row) => row.wash_type || '', size: 140,
      cell: ({ getValue }) => typeText(getValue()) || NA },
    { id: 'site', header: t('washing.register.colSite'), accessorFn: (row) => row.site || '', size: 140,
      cell: ({ getValue }) => getValue() || NA },
    { id: 'washed_by', header: t('washing.register.colWashedBy'), accessorFn: (row) => row.washed_by || '', size: 140,
      cell: ({ getValue }) => getValue() || NA },
    { id: 'entered_by', header: t('washing.register.colEnteredBy'), accessorFn: (row) => washEntryPerson(t, row), size: 170,
      cell: ({ row }) => <span>{washEntryPerson(t, row.original)}<span className="block text-xs text-[var(--text-muted)]">{fmtStamp(row.original.created_at, NA)}</span></span> },
    { id: 'photos', header: t('washing.register.colPhotos'), accessorFn: (row) => Array.isArray(row.photos) ? row.photos.length : 0, size: 90,
      cell: ({ getValue }) => getValue() > 0 ? <span className="inline-flex items-center gap-1"><ImageIcon size={13} className="opacity-70" /> {getValue()}</span> : <span className="text-[var(--text-muted)]">-</span>, meta: { align: 'center' } },
    { id: 'status', header: t('washing.register.colStatus'), accessorFn: (row) => row.status || '', size: 110,
      cell: ({ row }) => <span className={`inline-block text-[11px] px-2 py-0.5 rounded-full border ${STATUS_TONE[row.original.status] || STATUS_TONE.Cancelled}`}>{statusText(row.original.status) || NA}</span> },
    { id: 'verification', header: t('washing.register.colCheck'), accessorFn: (row) => row.verification_status || '', size: 110,
      cell: ({ row }) => row.original.verification_status === 'pending'
        ? <span className="inline-block text-[11px] px-2 py-0.5 rounded-full border border-amber-500/40 text-amber-500">{t('washing.register.toVerify')}</span>
        : row.original.verification_status === 'verified'
          ? <span className="inline-block text-[11px] px-2 py-0.5 rounded-full border border-emerald-500/40 text-emerald-500">{t('washing.register.verified')}</span>
          : row.original.verification_status === 'not_required'
            ? <span className="inline-block text-[11px] px-2 py-0.5 rounded-full border border-emerald-500/40 text-emerald-500">{t('washing.register.supervisorEntry')}</span>
            : <span className="text-[var(--text-muted)]">-</span> },
    { id: 'next_wash_due', header: t('washing.register.colNextDue'), accessorFn: (row) => nextWashDueOf(row) || '', size: 120,
      cell: ({ getValue }) => getValue() ? fmtDate(getValue(), NA) : NA },
    { id: 'vehicle_pdf', header: t('washing.register.colReport'), size: 120, enableSorting: false, enableHiding: false,
      cell: ({ row }) => <button className="btn-secondary text-xs" disabled={pdfBusy || !row.original.asset_no} onClick={(event) => { event.stopPropagation(); exportVehiclePdf(row.original) }} aria-label={t('washing.register.pdfFor', { asset: row.original.asset_no })}>{t('washing.register.pdfPhotos')}</button>, meta: { export: false, pinnable: false } },
    ...(canWrite ? [{ id: 'actions', header: t('washing.register.colActions'), size: 90, enableSorting: false, enableHiding: false,
      cell: ({ row }) => <div className="flex items-center justify-end whitespace-nowrap">
        <button onClick={(event) => { event.stopPropagation(); openEdit(row.original) }} className="p-1.5 rounded hover:bg-blue-500/10 text-[var(--text-muted)] hover:text-blue-300" title={t('washing.register.editTitle')} aria-label={t('washing.register.editAria', { asset: row.original.asset_no })}><Pencil size={14} /></button>
        <button onClick={(event) => { event.stopPropagation(); setConfirmDelete(row.original) }} className="p-1.5 rounded hover:bg-red-500/10 text-[var(--text-muted)] hover:text-red-300" title={t('washing.register.deleteTitle')} aria-label={t('washing.register.deleteAria', { asset: row.original.asset_no })}><Trash2 size={14} /></button>
      </div>, meta: { export: false, align: 'right', pinnable: false } }] : []),
    { id: 'view', header: t('washing.register.colView'), size: 110, enableSorting: false, enableHiding: false,
      cell: ({ row }) => <button className="btn-secondary text-xs whitespace-nowrap" onClick={(event) => { event.stopPropagation(); setViewRow(row.original) }} aria-label={t('washing.register.viewAria', { asset: row.original.asset_no })}>{t('washing.register.viewRecord')}</button>, meta: { export: false, pinnable: false } },
  ]


  const kpis = [
    { label: t('washing.kpi.washes'), value: fmtNum(summary.totalWashes, NA), icon: Droplets, hint: t('washing.kpi.washesHint') },
    { label: t('washing.kpi.vehicles'), value: fmtNum(summary.distinctAssets, NA), icon: Car },
    { label: t('washing.kpi.sites'), value: fmtNum(summary.bySite.length, NA), icon: MapPin },
    { label: t('washing.kpi.types'), value: fmtNum(summary.byType.length, NA), icon: Layers },
  ]

  const complianceTiles = [
    {
      label: t('washing.kpi.compliance'),
      value: compliance.compliancePct == null ? NA : `${compliance.compliancePct.toFixed(0)}%`,
      icon: ShieldCheck,
      hint: compliance.tracked
        ? t('washing.kpi.complianceHint', { onInterval: fmtNum(compliance.onInterval, NA), tracked: fmtNum(compliance.tracked, NA), days: WASH_INTERVAL_DAYS })
        : t('washing.kpi.complianceNone'),
    },
    { label: t('washing.kpi.overdue'), value: fmtNum(compliance.overdue, NA), icon: CalendarClock,
      hint: compliance.worstDaysOverdue == null ? t('washing.kpi.overdueNone') : t('washing.kpi.overdueWorst', { days: fmtNum(compliance.worstDaysOverdue, NA) }) },
    { label: t('washing.kpi.plannedNotDone'), value: fmtNum(compliance.scheduledOverdue, NA), icon: CalendarX, hint: t('washing.kpi.plannedNotDoneHint') },
    { label: t('washing.kpi.plannedAhead'), value: fmtNum(compliance.scheduledUpcoming, NA), icon: CalendarPlus, hint: t('washing.kpi.plannedAheadHint') },
  ]

  const staffColumns = [
    { id: 'name', header: t('washing.staff.colPerson'), accessorFn: (p) => p.name || '', size: 180,
      cell: ({ row }) => <button type="button" className="text-blue-400 underline hover:text-blue-300 text-left min-h-[32px]" onClick={() => { setRegFilter('enteredBy', row.original.id); setTab('register') }}>{row.original.name}</button> },
    { id: 'entries', header: t('washing.staff.colEntries'), accessorFn: (p) => p.entries, size: 130, meta: { align: 'right' } },
    { id: 'vehicles', header: t('washing.staff.colVehicles'), accessorFn: (p) => p.vehicles, size: 130, meta: { align: 'right' } },
    { id: 'completed', header: t('washing.staff.colCompleted'), accessorFn: (p) => p.completed, size: 140, meta: { align: 'right' } },
    { id: 'scheduled', header: t('washing.staff.colScheduled'), accessorFn: (p) => p.scheduled, size: 140, meta: { align: 'right' } },
    { id: 'last', header: t('washing.staff.colLast'), accessorFn: (p) => p.last || '', size: 160, cell: ({ row }) => fmtStamp(row.original.last, NA) },
  ]

  const dueColumns = [
    { id: 'asset_no', header: t('washing.due.asset'), accessorFn: (d) => d.asset_no, size: 130,
      cell: ({ row }) => <Link to={`/asset-management/${encodeURIComponent(row.original.asset_no)}`} className="text-blue-400 hover:text-blue-300" dir="ltr">{row.original.asset_no}</Link> },
    { id: 'site', header: t('washing.common.site'), accessorFn: (d) => d.site || NA, size: 130 },
    { id: 'last_wash_date', header: t('washing.due.lastWashed'), accessorFn: (d) => d.last_wash_date || '', size: 140,
      cell: ({ row }) => (row.original.basis === 'never' ? t('washing.due.neverRecorded') : fmtDate(row.original.last_wash_date, NA)) },
    { id: 'next_due_date', header: t('washing.due.dueDate'), accessorFn: (d) => d.next_due_date || '', size: 130,
      cell: ({ row }) => (row.original.next_due_date ? fmtDate(row.original.next_due_date, NA) : NA) },
    { id: 'days_overdue', header: t('washing.due.daysOverdue'), accessorFn: (d) => (d.days_overdue == null ? -1 : d.days_overdue), size: 120, meta: { align: 'right' },
      cell: ({ row }) => (row.original.days_overdue == null ? NA : fmtNum(row.original.days_overdue, NA)) },
  ]

  const inputCls = 'w-full rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] px-3 py-2 text-sm text-[var(--text-primary)] focus:outline-none focus:border-blue-500'

  return (
    <div className="space-y-6">
      <PageHeader
        title={t('washing.page.title')}
        subtitle={t('washing.page.subtitle')}
        icon={Droplets}
        onRefresh={load}
        refreshing={refreshing}
        updatedAt={updatedAt}
        actions={canCreate && (
          <button onClick={() => setTab('log')} className="btn-primary text-sm inline-flex items-center gap-1.5" disabled={missing}>
            <Plus size={14} /> {t('washing.page.logWash')}
          </button>
        )}
      />

      {missing && (
        // `border border-amber-800/50` would be DEAD as a class: Card sets border
        // inline and wins, so the tint is carried by `tone`. Card is `flex flex-col`
        // and `.flex-col` is emitted after `.flex-row`, so row direction has to be
        // inline too - Card spreads `style` last.
        <Card tone="warn" className="items-start gap-[var(--space-3)]" style={{ flexDirection: 'row' }}>
          <AlertTriangle size={18} className="text-amber-400 mt-0.5 shrink-0" />
          <div>
            <p className="text-amber-300 font-medium">{t('washing.page.notEnabledTitle')}</p>
            <p className="text-[var(--text-muted)] text-sm mt-1">
              {t('washing.page.notEnabledApply')} <span className="font-mono text-[var(--text-primary)]" dir="ltr">MIGRATIONS_V270_WASH_MODULE.sql</span> {t('washing.page.notEnabledReload')}
            </p>
          </div>
        </Card>
      )}

      {error && (
        <Card tone="crit" className="items-start gap-[var(--space-3)]" style={{ flexDirection: 'row' }}>
          <AlertTriangle size={18} className="text-red-400 mt-0.5 shrink-0" />
          <div className="flex-1 min-w-0"><p className="text-red-300 font-medium">{t('washing.page.loadFailedTitle')}</p><p className="text-[var(--text-muted)] text-sm mt-1">{error}</p></div>
          <button type="button" onClick={load} disabled={refreshing} className="btn-secondary text-sm inline-flex items-center gap-1.5 min-h-[44px] shrink-0">
            <RefreshCw size={14} className={refreshing ? 'animate-spin' : ''} /> {t('washing.page.retry')}
          </button>
        </Card>
      )}

      {/* Nothing has ever been logged: state it above the zeros so an empty
          module is not read as a clean compliance record. */}
      {!loading && !missing && !error && (
        <NotInUseNotice
          count={rows.length}
          label={t('washing.page.notInUseLabel')}
          hint={t('washing.page.notInUseHint')}
        />
      )}

      <DownloadNotice message={pdfStatus} busy={pdfBusy} onDismiss={dismissDownload} />
      {/* Tabs */}
      <div className="flex items-center gap-1 border-b border-[var(--input-border)] overflow-x-auto">
        {TABS.filter((tb) => !WRITE_TABS.has(tb.id) || canCreate).map((tb) => {
          const on = tab === tb.id
          const Icon = tb.icon
          return (
            <button
              key={tb.id}
              type="button"
              onClick={() => setTab(tb.id)}
              aria-current={on ? 'page' : undefined}
              className={`inline-flex items-center gap-1.5 px-4 min-h-[44px] whitespace-nowrap text-sm font-medium border-b-2 -mb-px transition-colors focus-visible:outline focus-visible:outline-2 focus-visible:outline-blue-500 ${on ? 'border-blue-500 text-[var(--text-primary)]' : 'border-transparent text-[var(--text-muted)] hover:text-[var(--text-secondary)]'}`}
            >
              <Icon size={15} /> {t(`washing.tabs.${tb.id}`)}
            </button>
          )
        })}
      </div>

      {/* ─────────────── REPORTING ─────────────── */}
      {['reporting','register','staff'].includes(tab) && <Card>
        <WashAdvancedFilters
          rows={rows}
          value={filters}
          onChange={setFilters}
          onClear={clearFilters}
          userId={profile?.id}
          scope={`${profile?.organisation_id}:${profile?.id}:${activeCountry}`}
          statuses={WASH_STATUSES}
          resultCount={regRows.length}
          quickRanges={quickRanges}
          canUseFleetFields={canReadFleet}
        />
      </Card>}

      {tab === 'staff' && <div className="card space-y-4">
        <h2 className="font-semibold">{t('washing.staff.heading')}</h2>
        <p className="text-sm text-[var(--text-muted)]">{t('washing.staff.intro')}</p>
        <div><button type="button" className="btn-secondary min-h-[44px] inline-flex items-center gap-1.5" disabled={!regRows.length || pdfBusy} onClick={() => exportExcel(regRows, t('washing.staff.exportLabel'))}><FileSpreadsheet size={14} /> {t('washing.staff.export')}</button></div>
        <EnterpriseTable
          columns={staffColumns}
          data={staffRows}
          getRowId={(p) => String(p.id)}
          loading={loading}
          error={error || null}
          onRetry={load}
          enableColumnFilters={false}
          enableExport={false}
          searchPlaceholder={t('washing.staff.search')}
          initialPageSize={50}
          emptyMessage={rows.length === 0 ? t('washing.staff.emptyNone') : t('washing.staff.emptyFiltered')}
        />
      </div>}

      {tab === 'reporting' && (
        <div className="space-y-4">
          {/* KPI tiles */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
            {kpis.map((k) => {
              const Icon = k.icon
              return (
                <Card key={k.label}>
                  <div className="flex items-center justify-between">
                    <p className="text-xs text-[var(--text-muted)]">{k.label}</p>
                    <Icon size={15} className="text-[var(--text-muted)]" />
                  </div>
                  <p className="text-xl font-bold text-[var(--text-primary)] mt-1">{loading ? '-' : k.value}</p>
                  {k.hint && <p className="text-[11px] text-[var(--text-muted)] mt-1">{k.hint}</p>}
                </Card>
              )
            })}
          </div>

          {/* Compliance: are vehicles washed on their interval. Whole record
              set, never money. N/A when no vehicle has a completed wash. */}
          <div className="grid grid-cols-2 lg:grid-cols-4 gap-3" aria-label={t('washing.kpi.complianceAria')}>
            {complianceTiles.map((k) => {
              const Icon = k.icon
              return (
                <Card key={k.label}>
                  <div className="flex items-center justify-between">
                    <p className="text-xs text-[var(--text-muted)]">{k.label}</p>
                    <Icon size={15} className="text-[var(--text-muted)]" aria-hidden="true" />
                  </div>
                  <p className="text-xl font-bold text-[var(--text-primary)] mt-1 tabular-nums">{loading ? '-' : k.value}</p>
                  {k.hint && <p className="text-[11px] text-[var(--text-muted)] mt-1">{k.hint}</p>}
                </Card>
              )
            })}
          </div>

          {/* Plans are shown beside the work, never inside it. */}
          {!loading && (summary.scheduledCount > 0 || summary.missedCount > 0 || summary.cancelledCount > 0) && (
            <p className="text-xs text-[var(--text-muted)]">
              {t('washing.kpi.alsoInRange', { scheduled: fmtNum(summary.scheduledCount, NA), missed: fmtNum(summary.missedCount, NA), cancelled: fmtNum(summary.cancelledCount, NA) })}
            </p>
          )}

          {/* Charts */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
            <Card>
              <CardHeader icon={TrendingUp} title={t('washing.charts.trend')} />
              <div className="h-[240px]">
                {summary.totalWashes === 0
                  ? <EmptyChart hint={t('washing.charts.empty')} />
                  : <Line data={trendData} options={lineOpts} />}
              </div>
            </Card>
            <Card>
              <CardHeader icon={PieChart} title={t('washing.charts.byType')} />
              <div className="h-[240px]">
                {summary.byType.length === 0
                  ? <EmptyChart hint={t('washing.charts.empty')} />
                  : <Doughnut data={typeData} options={doughnutOpts} />}
              </div>
            </Card>
            <Card>
              <CardHeader icon={BarChart3} title={t('washing.charts.bySite')} />
              <div className="h-[240px]">
                {summary.bySite.length === 0
                  ? <EmptyChart hint={t('washing.charts.empty')} />
                  : <Bar data={siteCountData} options={barOpts} />}
              </div>
            </Card>
          </div>

          {/* Compliance: who is overdue for a wash. This reads the WHOLE record
              set, not the filters above, because a vehicle being 12 days
              unwashed is a fleet fact that a date range must not soften. */}
          <Card>
            {/* The basis line moves to CardHeader's `description`, under the title.
                It is what keeps "Due for a wash" honest, so it must keep reading
                next to the heading rather than being dropped in the migration. */}
            <CardHeader
              icon={CalendarClock}
              title={t('washing.due.title')}
              description={t('washing.due.basis', { days: WASH_INTERVAL_DAYS })}
            />
            {loading ? (
              <div className="space-y-2">{[0, 1, 2].map((i) => <div key={i} className="h-9 bg-[var(--input-bg)] rounded animate-pulse" />)}</div>
            ) : dueList.length === 0 ? (
              <p className="text-sm text-[var(--text-muted)] py-4">
                {rows.length === 0
                  ? t('washing.due.noneEver')
                  : t('washing.due.none')}
              </p>
            ) : (
              <EnterpriseTable
                columns={dueColumns}
                data={dueList}
                getRowId={(d) => String(d.asset_no)}
                enableColumnFilters={false}
                enableExport={false}
                searchPlaceholder={t('washing.due.search')}
                initialPageSize={50}
                emptyMessage={t('washing.due.noMatch')}
              />
            )}
          </Card>
        </div>
      )}

      {/* ─────────────── LOG (register) ─────────────── */}
      {tab === 'register' && (
        <div className="space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <span className="text-xs text-[var(--text-muted)]">{t('washing.register.exportNote')}</span>
            <div className="ms-auto flex flex-wrap gap-2">
              <button onClick={() => exportExcel(regRows, t('washing.export.logLabel'))} type="button" disabled={pdfBusy || regRows.length === 0} className="inline-flex items-center gap-1.5 px-3 min-h-[44px] text-xs rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] text-[var(--text-secondary)] hover:text-[var(--text-primary)] disabled:opacity-50"><FileSpreadsheet size={14} /> {t('washing.register.excel')}</button>
              <button onClick={() => exportPdf(regRows, t('washing.export.logLabel'))} type="button" disabled={pdfBusy || regRows.length === 0} className="inline-flex items-center gap-1.5 px-3 min-h-[44px] text-xs rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] text-[var(--text-secondary)] hover:text-[var(--text-primary)] disabled:opacity-50"><FileText size={14} /> {t('washing.register.pdf')}</button>
            </div>
          </div>

          <section className="space-y-2" aria-labelledby="wash-records-heading">
            <div className="flex flex-wrap items-center gap-2 px-1">
              <h2 id="wash-records-heading" className="font-semibold inline-flex items-center gap-2"><ClipboardList size={16} /> {t('washing.register.heading')}</h2>
              <span className="text-[11px] text-[var(--text-muted)]">{t('washing.register.matched', { count: regRows.length })}</span>
            </div>
            <EnterpriseTable
              className="tp-register-pro"
              reportMeta={reportMeta}
              columns={washRecordColumns}
              data={regRows}
              getRowId={(row) => String(row.id)}
              onRowClick={setViewRow}
              loading={loading}
              error={error}
              onRetry={load}
              enableGlobalFilter={false}
              enableSorting
              enableExport={false}
              enableColumnVisibility
              initialPageSize={50}
              pageSizeOptions={[25, 50, 100, 200]}
              emptyIcon={<Droplets size={28} className="opacity-50" aria-hidden="true" />}
              emptyMessage={rows.length === 0 ? t('washing.register.emptyNone') : t('washing.register.emptyFiltered')}
            />
          </section>
        </div>
      )}

      {/* ─────────────── SCHEDULE ─────────────── */}
      {tab === 'schedule' && canCreate && (
        <div className="space-y-4">
          {/* NOT clipped: ReferencePicker below renders its result list as real DOM
              inside this card, and clipping would cut it off. */}
          <Card>
            {/* The plan-is-not-a-wash rule is the point of this panel, so it keeps
                its place directly under the heading as CardHeader's description. */}
            <CardHeader
              icon={CalendarPlus}
              title={t('washing.schedule.title')}
              description={t('washing.schedule.description')}
            />

            {schedOk && (
              <div className="mb-4 rounded-lg border border-emerald-800/50 bg-emerald-500/10 flex items-center gap-2 px-3 py-2">
                <CheckCircle2 size={15} className="text-emerald-400" />
                <span className="text-sm text-emerald-200">{schedOk}</span>
                <button onClick={() => setSchedOk('')} className="ms-auto p-1 text-[var(--text-muted)] hover:text-[var(--text-primary)]"><X size={14} /></button>
              </div>
            )}
            {schedError && (
              <div className="mb-4 rounded-lg border border-red-800/50 bg-red-500/10 flex items-center gap-2 px-3 py-2">
                <AlertTriangle size={15} className="text-red-400" />
                <span className="text-sm text-red-200">{schedError}</span>
              </div>
            )}

            <form onSubmit={submitSchedule} className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
              <div className="text-xs text-[var(--text-muted)] space-y-1 sm:col-span-2 lg:col-span-3">
                <span>{t('washing.common.assetNumber')} <span className="text-red-400">*</span></span>
                <ReferencePicker
                  source="asset"
                  value={sched.asset_no}
                  onChange={onSchedAssetPick}
                  country={activeCountry}
                  placeholder={t('washing.common.searchAssets')}
                />
              </div>
              <label className="text-xs text-[var(--text-muted)] space-y-1">
                <span>{t('washing.schedule.plannedDate')} <span className="text-red-400">*</span></span>
                <input type="date" value={sched.wash_date} onChange={(e) => setSchedField('wash_date', e.target.value)} className={inputCls} />
              </label>
              <label className="text-xs text-[var(--text-muted)] space-y-1">
                <span>{t('washing.common.washType')}</span>
                <select value={sched.wash_type} onChange={(e) => setSchedField('wash_type', e.target.value)} className={inputCls}>
                  {WASH_FORM_TYPES.map((wt) => <option key={wt} value={wt}>{typeText(wt)}</option>)}
                </select>
              </label>
              <label className="text-xs text-[var(--text-muted)] space-y-1">
                <span>{t('washing.common.site')}</span>
                <input value={sched.site} onChange={(e) => setSchedField('site', e.target.value)} className={inputCls} placeholder={t('washing.common.autoFilled')} />
              </label>
              <label className="text-xs text-[var(--text-muted)] space-y-1">
                <span>{t('washing.common.notes')} <span className="text-[var(--text-muted)]">{t('washing.common.optionalParen')}</span></span>
                <input value={sched.notes} onChange={(e) => setSchedField('notes', e.target.value)} className={inputCls} placeholder={t('washing.common.optional')} />
              </label>
              <div className="sm:col-span-2 lg:col-span-3 flex items-center gap-3 pt-1">
                <button type="submit" disabled={schedSaving || missing} className="btn-primary text-sm inline-flex items-center gap-1.5 disabled:opacity-60">
                  {schedSaving ? <Loader2 size={14} className="animate-spin" /> : <CalendarPlus size={14} />} {t('washing.schedule.submit')}
                </button>
                <button type="button" onClick={() => { setSched({ ...EMPTY_SCHEDULE }); setSchedError(''); setSchedOk('') }} className="text-sm text-[var(--text-muted)] hover:text-[var(--text-secondary)]">{t('washing.common.clear')}</button>
              </div>
            </form>
          </Card>

          <SchedulePanel
            title={t('washing.schedule.missedTitle')}
            emptyText={upcomingPlans.length === 0 && rows.length === 0
              ? t('washing.schedule.noneScheduled')
              : t('washing.schedule.noneMissed')}
            rows={overduePlans}
            loading={loading}
            lateColumn
            canWrite={canWrite}
            onComplete={completeSchedule}
            onEdit={openEdit}
            tone="warn"
          />

          <SchedulePanel
            title={t('washing.schedule.upcomingTitle')}
            emptyText={t('washing.schedule.noneUpcoming')}
            rows={upcomingPlans}
            loading={loading}
            canWrite={canWrite}
            onComplete={completeSchedule}
            onEdit={openEdit}
          />
        </div>
      )}

      {/* ─────────────── QUICK LOG ─────────────── */}
      {tab === 'log' && canCreate && (
        // `max-w-*` is not one of the properties Card sets inline, so it still wins.
        // Not clipped: the asset ReferencePicker renders a DOM result list in here.
        <Card className="max-w-4xl">
          <CardHeader icon={Droplets} title={t('washing.quick.title')} />

          {formOk && (
            <div className="mb-4 rounded-lg border border-emerald-800/50 bg-emerald-500/10 flex items-center gap-2 px-3 py-2">
              <CheckCircle2 size={15} className="text-emerald-400" />
              <span className="text-sm text-emerald-200">{formOk}</span>
              <button onClick={() => setFormOk('')} className="ms-auto p-1 text-[var(--text-muted)] hover:text-[var(--text-primary)]"><X size={14} /></button>
            </div>
          )}
          {formError && (
            <div className="mb-4 rounded-lg border border-red-800/50 bg-red-500/10 flex items-center gap-2 px-3 py-2">
              <AlertTriangle size={15} className="text-red-400" />
              <span className="text-sm text-red-200">{formError}</span>
            </div>
          )}

          <form onSubmit={submitForm} className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            {/* Asset picker (searchable) + read-only master context */}
            <div className="text-xs text-[var(--text-muted)] space-y-1 sm:col-span-2 lg:col-span-3">
              <span>{t('washing.common.assetNumber')} <span className="text-red-400">*</span></span>
              <ReferencePicker
                source="asset"
                value={form.asset_no}
                onChange={onAssetPick}
                country={activeCountry}
                placeholder={t('washing.common.searchAssets')}
              />
              {master && (
                <p className="text-[11px] text-[var(--text-secondary)] pt-0.5">
                  {t('washing.quick.master', { details: [
                    master.vehicle_type,
                    [master.make, master.model].filter(Boolean).join(' '),
                    master.fleet_number ? t('washing.quick.fleet', { number: master.fleet_number }) : null,
                    master.site,
                  ].filter(Boolean).join(' | ') || t('washing.quick.masterNone') })}
                </p>
              )}
            </div>

            <label className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.common.vehicleType')}</span>
              <input value={form.vehicle_type} onChange={(e) => setField('vehicle_type', e.target.value)} className={inputCls} placeholder={t('washing.common.autoFilled')} />
            </label>
            <label className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.common.washType')} <span className="text-red-400">*</span></span>
              <select aria-label={t('washing.common.washType')} value={form.wash_type} onChange={(e) => setField('wash_type', e.target.value)} className={inputCls}>
                <option value="">{t('washing.quick.choose')}</option>
                <option value="Exterior">{t('washing.quick.exteriorOption')}</option>
                <option value="Full">{t('washing.quick.fullOption')}</option>
              </select>
            </label>

            <label className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.quick.washDate')}</span>
              <input type="date" value={form.wash_date} onChange={(e) => setField('wash_date', e.target.value)} className={inputCls} />
            </label>
            <div className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.quick.washTime')}</span>
              <div className={`${inputCls} flex items-center gap-1.5 text-[var(--text-secondary)]`}>
                <CheckCircle2 size={13} className="text-[var(--text-muted)]" />
                {t('washing.quick.timeAuto')}
              </div>
            </div>
            <label className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.quick.operator')} <span className="text-[var(--text-muted)]">{t('washing.common.optionalParen')}</span></span>
              <input value={form.washed_by} onChange={(e) => setField('washed_by', e.target.value)} className={inputCls} placeholder={t('washing.quick.operatorPlaceholder')} />
            </label>

            <label className="text-xs text-[var(--text-muted)] space-y-1">
              <span>{t('washing.common.site')}</span>
              <input value={form.site} onChange={(e) => setField('site', e.target.value)} className={inputCls} placeholder={t('washing.common.autoFilled')} />
            </label>
            <label className="text-xs text-[var(--text-muted)] space-y-1 sm:col-span-2 lg:col-span-2">
              <span>{t('washing.common.notes')} <span className="text-[var(--text-muted)]">{t('washing.common.optionalParen')}</span></span>
              <input value={form.notes} onChange={(e) => setField('notes', e.target.value)} className={inputCls} placeholder={t('washing.common.optional')} />
            </label>

            {/* Photos: before + after, both required (same rule as the phone) */}
            <div className="text-xs text-[var(--text-muted)] space-y-3 sm:col-span-2 lg:col-span-3">
              <span>{t('washing.quick.photos')} <span className="text-[var(--text-muted)]">{t('washing.quick.photosHint', { max: MAX_PHOTOS })}</span></span>
              {[['before', t('washing.quick.before')], ['after', t('washing.quick.after')]].map(([stage, label]) => {
                const list = (form.shots || []).filter((s) => s.stage === stage)
                return (
                  <div key={stage} className="space-y-1.5">
                    <span className="block text-[11px] font-medium text-[var(--text-secondary)]">{label} <span className="text-red-300">*</span>{list.length === 0 && <span className="ms-1 text-amber-300">{t('washing.quick.required')}</span>}</span>
                    <div className="flex flex-wrap items-center gap-2">
                      {list.map(({ ref }) => {
                        const src = safeImageSrc(previews[ref] || '')
                        return (
                          <div key={ref} className="relative w-20 h-20 rounded-lg overflow-hidden border border-[var(--input-border)] bg-[var(--input-bg)]">
                            {src ? (
                              <img src={src} alt={label} className="w-full h-full object-cover" />
                            ) : (
                              <div className="w-full h-full flex items-center justify-center"><ImageIcon size={18} className="text-[var(--text-muted)]" /></div>
                            )}
                            <button
                              type="button"
                              onClick={() => removePhoto(ref)}
                              className="absolute top-0.5 right-0.5 p-0.5 rounded-full bg-black/55 text-white hover:bg-black/75"
                              title={t('washing.quick.removePhoto')}
                              aria-label={t('washing.quick.removePhoto')}
                            >
                              <X size={13} />
                            </button>
                          </div>
                        )
                      })}
                      {(form.shots?.length || 0) < MAX_PHOTOS && (
                        <button
                          type="button"
                          onClick={() => pickPhotos(stage)}
                          disabled={photoBusy}
                          aria-label={stage === 'after' ? t('washing.quick.addAfter') : t('washing.quick.addBefore')}
                          className="w-20 h-20 rounded-lg border-2 border-dashed border-[var(--input-border)] flex flex-col items-center justify-center gap-1 text-[var(--text-muted)] hover:border-blue-500/50 hover:text-[var(--text-secondary)] disabled:opacity-60"
                        >
                          {photoBusy ? <Loader2 size={18} className="animate-spin" /> : <ImagePlus size={18} />}
                          <span className="text-[10px] text-center px-1">{stage === 'after' ? t('washing.quick.addAfter') : t('washing.quick.addBefore')}</span>
                        </button>
                      )}
                    </div>
                  </div>
                )
              })}
              <input
                ref={photoInputRef}
                type="file"
                accept="image/jpeg,image/png,image/webp,image/heic"
                multiple
                onChange={onAddPhotos}
                className="hidden"
              />
              {photoError && <p className="text-[11px] text-red-300">{photoError}</p>}
            </div>

            <div className="sm:col-span-2 lg:col-span-3">
              {rows.some(r=>r.asset_no === form.asset_no && r.wash_date === form.wash_date && r.status === 'Completed') && <p role="status" className="text-sm text-amber-600 mb-3">{t('washing.quick.duplicate')}</p>}
              <p className="text-sm mb-3">{t('washing.quick.enteredBy', { name: profile?.full_name || profile?.username || t('washing.quick.yourAccount') })}</p><WashDetailsForm value={form.wash_details} onChange={v => setField('wash_details',v)} />
            </div>
            <div className="sm:col-span-2 lg:col-span-3 flex items-center gap-3 pt-1">
              <button type="submit" disabled={saving || missing} className="btn-primary text-sm inline-flex items-center gap-1.5 disabled:opacity-60">
                {saving ? <Loader2 size={14} className="animate-spin" /> : <Save size={14} />} {t('washing.quick.submit')}
              </button>
              <button type="button" onClick={resetForm} className="text-sm text-[var(--text-muted)] hover:text-[var(--text-secondary)]">{t('washing.common.clear')}</button>
            </div>
          </form>
        </Card>
      )}

      <WashRecordViewer row={viewRow} onClose={() => setViewRow(null)} profile={profile} isSuperAdmin={isSuperAdmin === true} onVerified={() => load()} />
      {/* Edit / correct */}
      <Modal
        open={!!editRow}
        onClose={closeEdit}
        size="xl"
        title={t('washing.edit.title')}
        subtitle={editRow ? t('washing.edit.subtitle', { asset: editRow.asset_no || t('washing.common.unknownAsset'), date: fmtDate(editRow.wash_date, NA) }) : ''}
        footer={(
          <div className="flex items-center gap-3 w-full">
            <span className="text-xs text-[var(--text-muted)]">
              {editChanged.length === 0
                ? t('washing.edit.noChange')
                : t('washing.edit.willChange', { count: editChanged.length, fields: editChanged.map((k) => t(`washing.edit.${EDIT_LABEL[k]}`)).join(', ') })}
            </span>
            <div className="ms-auto flex items-center gap-2">
              <button onClick={closeEdit} className="px-3 py-1.5 text-sm rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] text-[var(--text-secondary)]">{t('washing.common.close')}</button>
              <button
                onClick={saveCorrection}
                disabled={editSaving || editChanged.length === 0}
                className="btn-primary text-sm inline-flex items-center gap-1.5 disabled:opacity-60"
              >
                {editSaving ? <Loader2 size={14} className="animate-spin" /> : <Save size={14} />} {t('washing.edit.save')}
              </button>
            </div>
          </div>
        )}
      >
        {editRow && (
          <div className="space-y-4">
            <p className="text-xs text-[var(--text-muted)]">
              {t('washing.edit.intro')}
            </p>
            <WashDetailsForm value={editDraft.wash_details} onChange={v => setEditDraft(d => ({ ...d, wash_details: v }))} />

            {editOk && (
              <div className="rounded-lg border border-emerald-800/50 bg-emerald-500/10 flex items-center gap-2 px-3 py-2">
                <CheckCircle2 size={15} className="text-emerald-400" />
                <span className="text-sm text-emerald-200">{editOk}</span>
              </div>
            )}
            {editError && (
              <div className="rounded-lg border border-red-800/50 bg-red-500/10 flex items-center gap-2 px-3 py-2">
                <AlertTriangle size={15} className="text-red-400" />
                <span className="text-sm text-red-200">{editError}</span>
              </div>
            )}

            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
              {EDIT_FIELDS.map((f) => {
                const changed = editChanged.includes(f.key)
                return (
                  <label key={f.key} className="text-xs text-[var(--text-muted)] space-y-1">
                    <span>{t(`washing.edit.${f.label}`)}{changed && <span className="text-amber-400"> {t('washing.edit.changed')}</span>}</span>
                    {f.type === 'select' ? (
                      <select
                        value={editDraft[f.key] ?? ''}
                        onChange={(e) => setEditDraft((d) => ({ ...d, [f.key]: e.target.value }))}
                        className={inputCls}
                      >
                        <option value="">{t('washing.edit.notSet')}</option>
                        {f.options.map((o) => <option key={o} value={o}>{washLabel(t, f.group, o)}</option>)}
                      </select>
                    ) : (
                      <input
                        type={f.type === 'date' ? 'date' : f.type === 'number' ? 'number' : 'text'}
                        value={editDraft[f.key] ?? ''}
                        placeholder={f.placeholder || ''}
                        onChange={(e) => setEditDraft((d) => ({ ...d, [f.key]: e.target.value }))}
                        className={inputCls}
                      />
                    )}
                  </label>
                )
              })}
            </div>

            <label className="text-xs text-[var(--text-muted)] space-y-1 block">
              <span>{t('washing.edit.reason')} <span className="text-red-400">*</span></span>
              <input
                value={editReason}
                onChange={(e) => setEditReason(e.target.value)}
                className={inputCls}
                placeholder={t('washing.edit.reasonPlaceholder')}
              />
            </label>

            <div className="pt-2 border-t border-[var(--input-border)]">
              <div className="flex items-center gap-2 mb-2">
                <History size={15} className="text-[var(--text-secondary)]" />
                <h4 className="text-sm font-semibold text-[var(--text-primary)]">{t('washing.edit.history')}</h4>
              </div>
              {correctionsState === 'loading' ? (
                <p className="text-xs text-[var(--text-muted)]">{t('washing.edit.historyLoading')}</p>
              ) : correctionsState === 'error' ? (
                <p className="text-xs text-amber-300">{t('washing.edit.historyError')}</p>
              ) : corrections.length === 0 ? (
                <p className="text-xs text-[var(--text-muted)]">{t('washing.edit.historyNone')}</p>
              ) : (
                <EnterpriseTable
                  columns={correctionColumns(t, NA)}
                  data={corrections}
                  getRowId={(c) => String(c.id)}
                  enableGlobalFilter={false}
                  enableColumnFilters={false}
                  enableColumnVisibility={false}
                  enableExport={false}
                  initialPageSize={25}
                  maxHeight={320}
                  emptyMessage={t('washing.edit.historyNone')}
                />
              )}
            </div>
          </div>
        )}
      </Modal>

      {/* Delete confirm. Modal's backdrop click calls onClose, which keeps the same
          "a save in flight cannot be dismissed" guard the hand-rolled overlay had. */}
      {confirmDelete && (
        <Modal
          open
          onClose={() => { if (!deleting) setConfirmDelete(null) }}
          size="sm"
          title={t('washing.delete.title')}
          footer={(
            <>
              <button onClick={() => setConfirmDelete(null)} disabled={deleting} className="px-3 py-1.5 text-sm rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] text-[var(--text-secondary)]">{t('washing.common.cancel')}</button>
              <button onClick={doDelete} disabled={deleting} className="px-3 py-1.5 text-sm rounded-lg bg-red-600 hover:bg-red-500 text-white inline-flex items-center gap-1.5 disabled:opacity-60">
                {deleting ? <Loader2 size={14} className="animate-spin" /> : <Trash2 size={14} />} {t('washing.common.delete')}
              </button>
            </>
          )}
        >
          <div className="flex items-start gap-2">
            <AlertTriangle size={18} className="text-red-400 mt-0.5 shrink-0" />
            <p className="text-sm text-[var(--text-muted)]">
              {t('washing.delete.confirm', { asset: confirmDelete.asset_no || t('washing.common.thisAsset'), date: fmtDate(confirmDelete.wash_date, NA) })}
            </p>
          </div>
        </Modal>
      )}
    </div>
  )
}

const correctionColumns = (t, na) => [
  { id: 'field', header: t('washing.edit.colField'), accessorFn: (c) => (EDIT_LABEL[c.field] ? t(`washing.edit.${EDIT_LABEL[c.field]}`) : c.field), size: 130 },
  { id: 'old_value', header: t('washing.edit.colWas'), accessorFn: (c) => fmtWas(c.old_value, t('washing.common.blank')), size: 140,
    cell: ({ getValue }) => <span className="text-[var(--text-muted)] line-through">{getValue()}</span> },
  { id: 'new_value', header: t('washing.edit.colNow'), accessorFn: (c) => fmtWas(c.new_value, t('washing.common.blank')), size: 140,
    cell: ({ getValue }) => <span className="text-[var(--text-primary)]">{getValue()}</span> },
  { id: 'reason', header: t('washing.edit.colReason'), accessorFn: (c) => c.reason || t('washing.edit.noReason'), size: 180 },
  { id: 'corrected_at', header: t('washing.edit.colWhen'), accessorFn: (c) => c.corrected_at || '', size: 150, cell: ({ row }) => fmtStamp(row.original.corrected_at, na) },
]

/**
 * One list of scheduled washes. Used twice: what was scheduled and never done,
 * and what is still ahead. Marking one completed routes through the same
 * correction RPC as any other edit, so there is no second write path.
 */
function SchedulePanel({ title, rows, emptyText, loading, lateColumn = false, canWrite, onComplete, onEdit, tone = 'default' }) {
  const { t } = useLanguage()
  const NA = t('washing.common.na')
  // Paged, not capped. This list used to render rows.slice(0, 200).
  const pager = usePagedRows(rows)
  // Bay is no longer asked; the column appears only when an older plan has one.
  const anyBay = rows.some((r) => r.bay !== null && r.bay !== undefined && String(r.bay).trim() !== '')
  const columns = [
    { id: 'wash_date', header: t('washing.schedule.colPlanned'), accessorFn: (r) => r.wash_date || '', size: 130, cell: ({ row }) => fmtDate(row.original.wash_date, NA) },
    { id: 'asset_no', header: t('washing.schedule.colAsset'), accessorFn: (r) => r.asset_no || '', size: 120,
      cell: ({ row }) => (row.original.asset_no
        ? <Link to={`/asset-management/${encodeURIComponent(row.original.asset_no)}`} className="text-blue-400 hover:text-blue-300" dir="ltr">{row.original.asset_no}</Link>
        : <span className="text-[var(--text-muted)]">{NA}</span>) },
    { id: 'wash_type', header: t('washing.schedule.colType'), accessorFn: (r) => washLabel(t, 'types', r.wash_type) || NA, size: 120 },
    { id: 'site', header: t('washing.schedule.colSite'), accessorFn: (r) => r.site || NA, size: 120 },
    ...(anyBay ? [{ id: 'bay', header: t('washing.schedule.colBay'), accessorFn: (r) => r.bay || NA, size: 90 }] : []),
    ...(lateColumn ? [{ id: 'days_late', header: t('washing.schedule.colDaysLate'), accessorFn: (r) => r.days_late, size: 100, meta: { align: 'right' }, cell: ({ row }) => fmtNum(row.original.days_late, NA) }] : []),
    ...(canWrite ? [{
      id: 'actions', header: t('washing.schedule.colActions'), size: 190, enableSorting: false, enableHiding: false, meta: { align: 'right', export: false },
      cell: ({ row }) => (
        <div className="flex items-center justify-end gap-1 whitespace-nowrap">
          <button
            type="button"
            onClick={() => onComplete?.(row.original)}
            className="px-2 py-1 text-[11px] rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] text-[var(--text-secondary)] hover:text-emerald-300"
            title={t('washing.schedule.markCompletedTitle')}
          >
            {t('washing.schedule.markCompleted')}
          </button>
          <button type="button" onClick={() => onEdit?.(row.original)} className="p-1.5 rounded hover:bg-blue-500/10 text-[var(--text-muted)] hover:text-blue-300" title={t('washing.schedule.editTitle')} aria-label={t('washing.schedule.editAria', { asset: row.original.asset_no || '' }).trim()}>
            <Pencil size={14} />
          </button>
        </div>
      ),
    }] : []),
  ]
  return (
    // `tone` used to be a border class the caller passed in. On Card that class is
    // dead - the border is set inline - so it is a Card tone token now, and the
    // "scheduled and not done" list keeps its amber edge.
    <Card tone={tone}>
      <CardHeader
        icon={CalendarClock}
        title={title}
        actions={<span className="text-[11px] text-[var(--text-muted)]">{rows.length}</span>}
      />
      {loading ? (
        <div className="space-y-2">{[0, 1].map((i) => <div key={i} className="h-9 bg-[var(--input-bg)] rounded animate-pulse" />)}</div>
      ) : rows.length === 0 ? (
        <p className="text-sm text-[var(--text-muted)] py-3">{emptyText}</p>
      ) : (
        <div className="space-y-2">
          <EnterpriseTable
            columns={columns}
            data={pager.pageRows}
            getRowId={(r) => String(r.id)}
            enableGlobalFilter={false}
            enableColumnFilters={false}
            enableExport={false}
            virtual
            maxHeight={480}
            emptyMessage={emptyText}
          />
          <TablePagination {...pager} />
        </div>
      )}
    </Card>
  )
}

function EmptyChart({ hint }) {
  return (
    <div className="h-full flex flex-col items-center justify-center text-[var(--text-muted)]">
      <Droplets size={26} className="opacity-40 mb-2" />
      <p className="text-xs">{hint}</p>
    </div>
  )
}
