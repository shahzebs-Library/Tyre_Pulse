/**
 * TyreServiceEvents (route /tyre-service-events) - the operational fit / remove /
 * rotate / repair lifecycle log behind CPK and rotation. Full CRUD on the
 * `tyre_service_events` table (V151) plus a deep analytics layer: 6 KPI tiles
 * (total, this period, top type, distinct assets serviced, documented-removal
 * data quality, mean interval between interventions), an event-type doughnut, a
 * 12-month trend bar, most-active assets / positions and a by-site breakdown -
 * every metric derived from real rows via src/lib/tyreServiceEventsAnalytics.js
 * with honest empty / null states (NEVER fabricated). Filterable, searchable,
 * sortable table with date-range + site + position + type filters and Excel/PDF
 * export. Loading / error+Retry / empty states throughout.
 */
import { useState, useEffect, useMemo, useCallback, useRef } from 'react'
import { useSearchParams } from 'react-router-dom'
import {
  Chart as ChartJS, ArcElement, CategoryScale, LinearScale, BarElement,
  Tooltip, Legend,
} from 'chart.js'
import { Doughnut, Bar } from 'react-chartjs-2'
import {
  Wrench, Activity, RotateCcw, Gauge, Plus, Pencil, Trash2, Search, X, Filter,
  Save, Loader2, AlertTriangle, FileSpreadsheet, FileText, CircleDot,
  Building2, MapPin, TrendingUp, ClipboardCheck, Timer, RefreshCw,
  LayoutGrid, ListChecks,
} from 'lucide-react'
import PageHeader from '../components/ui/PageHeader'
import Card, { CardHeader } from '../components/ui/Card'
import Modal from '../components/ui/Modal'
import { useSettings } from '../contexts/SettingsContext'
import { formatCurrencyCompact } from '../lib/formatters'
import {
  listServiceEvents, createServiceEvent, updateServiceEvent, deleteServiceEvent,
} from '../lib/api/tyreServiceEvents'
import { EVENT_TYPES, EVENT_TYPE_META } from '../lib/tyreServiceEvents'
import {
  analyzeServiceEvents, filterEvents, distinctValues,
  serviceEventRow, serviceEventExportRow,
  SERVICE_EVENT_EXPORT_COLS, SERVICE_EVENT_EXPORT_HEADERS,
} from '../lib/tyreServiceEventsAnalytics'
import { exportToExcel, exportToPdf, reportFileName, reportDateLabel } from '../lib/exportUtils'
import { toUserMessage } from '../lib/safeError'
import { compareValues, sortRows } from '../lib/consoleTable'
import { colorAt, withAlpha } from '../lib/reportColors'
import EnterpriseTable from '../components/ui/EnterpriseTable'
import { isMissingRelation } from '../lib/api/_client'
import useAssetPositionCodes from '../hooks/useAssetPositionCodes'
import NumberInput from '../components/ui/NumberInput'
import CodeSearchInput from '../components/ui/CodeSearchInput'

ChartJS.register(ArcElement, CategoryScale, LinearScale, BarElement, Tooltip, Legend)

const EVENT_ICON = {
  rotation: RotateCcw,
  repair: Wrench,
  inflation: Gauge,
  inspection: Activity,
  replacement: CircleDot,
  other: CircleDot,
}
const BADGE_STYLES = {
  rotation:    'bg-blue-900/40 text-blue-300 border border-blue-700/50',
  repair:      'bg-red-900/40 text-red-300 border border-red-700/50',
  inflation:   'bg-green-900/40 text-green-300 border border-green-700/50',
  inspection:  'bg-teal-900/40 text-teal-300 border border-teal-700/50',
  replacement: 'bg-amber-900/40 text-amber-300 border border-amber-700/50',
  other:       'bg-[var(--input-bg)] text-[var(--text-dim)] border border-[var(--input-border)]',
}

const valueSort = (a, b, id) => compareValues(a.getValue(id), b.getValue(id))
const blankToUndef = (v) => (v === null || v === undefined || v === '' ? undefined : v)

const TABS = [
  { id: 'overview', label: 'Overview', icon: LayoutGrid },
  { id: 'register', label: 'Event register', icon: ListChecks },
]
const TAB_IDS = TABS.map((t) => t.id)

/**
 * Accessible tab strip synced to ?tab= so a view can be bookmarked and the
 * back button restores it. Arrow keys move between tabs (WAI-ARIA tabs).
 */
function PageTabs({ tab, onChange }) {
  const refs = useRef([])
  const onKey = (e, i) => {
    let next = null
    if (e.key === 'ArrowRight') next = (i + 1) % TABS.length
    else if (e.key === 'ArrowLeft') next = (i - 1 + TABS.length) % TABS.length
    else if (e.key === 'Home') next = 0
    else if (e.key === 'End') next = TABS.length - 1
    if (next == null) return
    e.preventDefault()
    onChange(TABS[next].id)
    refs.current[next]?.focus()
  }
  return (
    <div role="tablist" aria-label="Service event views" className="flex flex-wrap gap-1 border-b border-[var(--border-bright)]">
      {TABS.map((t, i) => {
        const Icon = t.icon
        const active = tab === t.id
        return (
          <button
            key={t.id}
            ref={(el) => { refs.current[i] = el }}
            type="button"
            role="tab"
            id={`tse-tab-${t.id}`}
            aria-selected={active}
            aria-controls={`tse-panel-${t.id}`}
            tabIndex={active ? 0 : -1}
            onClick={() => onChange(t.id)}
            onKeyDown={(e) => onKey(e, i)}
            className={`inline-flex items-center gap-1.5 px-4 min-h-[44px] text-sm font-medium border-b-2 -mb-px rounded-t-lg focus:outline-none focus-visible:ring-2 focus-visible:ring-[var(--accent,#16a34a)] ${active ? 'border-[var(--accent,#16a34a)] text-[var(--text-primary)]' : 'border-transparent text-[var(--text-muted)] hover:text-[var(--text-secondary)]'}`}
          >
            <Icon size={15} aria-hidden="true" /> {t.label}
          </button>
        )
      })}
    </div>
  )
}

const fmtDate = (v) => (v ? String(v).slice(0, 10) : 'N/A')
const cssVar = (name, fallback) => {
  try { return (getComputedStyle(document.documentElement).getPropertyValue(name) || '').trim() || fallback }
  catch { return fallback }
}

const EMPTY_FORM = {
  tyre_serial: '', asset_no: '', position: '', event_type: 'inspection',
  event_date: new Date().toISOString().slice(0, 10),
  tread_depth: '', pressure: '', cost: '', technician: '', site: '', notes: '',
}

// ─── Create / edit modal ──────────────────────────────────────────────────────
function EventModal({ open, initial, onClose, onSaved }) {
  const { activeCountry } = useSettings()
  const [form, setForm] = useState(EMPTY_FORM)
  const [busy, setBusy] = useState(false)
  const [error, setError] = useState('')
  const editing = Boolean(initial?.id)

  useEffect(() => {
    if (!open) return
    setError('')
    setForm(initial ? { ...EMPTY_FORM, ...initial, event_date: initial.event_date || EMPTY_FORM.event_date } : EMPTY_FORM)
  }, [open, initial])

  const set = (k, v) => setForm((f) => ({ ...f, [k]: v }))
  const positionCodes = useAssetPositionCodes(open ? form.asset_no : '', activeCountry)
  const isRemoval = form.event_type === 'replacement' || form.event_type === 'repair'

  // ONE guarded close for every dismissal path. The hand-rolled overlay guarded
  // NONE of them - the backdrop, the X and Cancel all closed straight through a
  // save in flight, and only the submit button was disabled. Modal adds Escape,
  // so a shared guard is what keeps that from being a fourth unguarded path.
  // `busy` always clears in submit's `finally`, so this can never wedge shut.
  const close = useCallback(() => { if (!busy) onClose?.() }, [busy, onClose])

  const submit = useCallback(async (e) => {
    e?.preventDefault?.()
    setError('')
    if (!form.tyre_serial.trim() && !form.asset_no.trim()) {
      setError('Provide a tyre serial or an asset number.'); return
    }
    setBusy(true)
    try {
      if (editing) await updateServiceEvent(initial.id, form)
      else await createServiceEvent(form)
      onSaved?.()
      onClose?.()
    } catch (err) {
      setError(toUserMessage(err, 'Could not save the service event.'))
    } finally {
      setBusy(false)
    }
  }, [form, editing, initial, onSaved, onClose])

  return (
    // `size="lg"`, not the nominal "form" md: the hand-rolled panel was max-w-2xl
    // (42rem, widened to 56rem past 1280px by index.css), and md would narrow a
    // two-column ten-field form by a quarter. lg tracks the width it already had.
    <Modal
      open={open}
      onClose={close}
      title={editing ? 'Edit service event' : 'Log service event'}
      size="lg"
    >
      {/* The submit button stays INSIDE the form rather than moving to Modal's
          `footer` slot, which would need a form="id" association - a behaviour
          change, not a styling one. */}
      <form onSubmit={submit} className="space-y-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div>
            <label className="label">Tyre serial</label>
            <input className="input w-full font-mono" placeholder="e.g. SN-00123" value={form.tyre_serial} onChange={(e) => set('tyre_serial', e.target.value)} />
          </div>
          <div>
            <label className="label">Asset no.</label>
            <input className="input w-full font-mono" placeholder="e.g. TRK-42" value={form.asset_no} onChange={(e) => set('asset_no', e.target.value)} />
          </div>
          <div>
            <label className="label">Event type</label>
            <select className="input w-full" value={form.event_type} onChange={(e) => set('event_type', e.target.value)}>
              {EVENT_TYPES.map((t) => <option key={t} value={t}>{EVENT_TYPE_META[t]?.label || t}</option>)}
            </select>
          </div>
          <div>
            <label className="label">Event date</label>
            <input type="date" className="input w-full" value={form.event_date || ''} onChange={(e) => set('event_date', e.target.value)} />
          </div>
          <div>
            <label className="label">Position</label>
            {/* Offered from this asset's own wheel map (GCC codes, as tyre_records stores them). */}
            <input className="input w-full" list="tse-positions" placeholder={positionCodes.length ? `e.g. ${positionCodes[0]}` : 'e.g. LHF1, RHCO'} value={form.position} onChange={(e) => set('position', e.target.value)} />
            <datalist id="tse-positions">{positionCodes.map((p) => <option key={p} value={p} />)}</datalist>
          </div>
          <div>
            <label className="label">Site</label>
            <input className="input w-full" placeholder="Workshop / depot" value={form.site} onChange={(e) => set('site', e.target.value)} />
          </div>
          <div>
            <label className="label">Tread depth (mm)</label>
            <NumberInput type="number" step="0.1" min="0" className="input w-full" value={form.tread_depth} onChange={(e) => set('tread_depth', e.target.value)} />
          </div>
          <div>
            <label className="label">Pressure (PSI)</label>
            <NumberInput type="number" step="0.1" min="0" className="input w-full" value={form.pressure} onChange={(e) => set('pressure', e.target.value)} />
          </div>
          <div>
            <label className="label">Cost</label>
            <NumberInput type="number" step="0.01" min="0" className="input w-full" value={form.cost} onChange={(e) => set('cost', e.target.value)} />
          </div>
          <div>
            <label className="label">Technician</label>
            <input className="input w-full" placeholder="Name / ID" value={form.technician} onChange={(e) => set('technician', e.target.value)} />
          </div>
        </div>
        <div>
          <label className="label">
            Notes {isRemoval && <span className="text-amber-400">(reason recommended for this removal)</span>}
          </label>
          <textarea className="input w-full min-h-[90px] resize-y" placeholder="Observations, root cause, actions taken..." value={form.notes} maxLength={4000} onChange={(e) => set('notes', e.target.value)} />
        </div>

        {error && (
          <div className="flex items-start gap-2 text-sm text-red-300 bg-red-900/20 border border-red-800/50 rounded-lg px-3 py-2">
            <AlertTriangle size={15} className="mt-0.5 shrink-0" /> {error}
          </div>
        )}

        <div className="flex items-center gap-3">
          <button type="submit" disabled={busy} className="btn-primary inline-flex items-center gap-2 disabled:opacity-60">
            {busy ? <Loader2 size={15} className="animate-spin" /> : <Save size={15} />}
            {busy ? 'Saving...' : editing ? 'Save changes' : 'Log event'}
          </button>
          <button type="button" onClick={close} className="btn-secondary text-sm">Cancel</button>
        </div>
      </form>
    </Modal>
  )
}

// ─── Delete confirm ───────────────────────────────────────────────────────────
function ConfirmDelete({ open, onCancel, onConfirm, busy }) {
  // Same unguarded-dismissal story as the event form: the backdrop and Cancel
  // both closed through a delete in flight. `deleting` clears in the caller's
  // `finally`, so guarding every path here cannot leave the dialog stuck open.
  const close = () => { if (!busy) onCancel?.() }
  return (
    <Modal
      open={open}
      onClose={close}
      title="Delete this service event?"
      size="sm"
      // No form here, so the action row belongs in the footer slot.
      footer={(
        <>
          <button onClick={close} className="btn-secondary text-sm">Cancel</button>
          <button onClick={onConfirm} disabled={busy} className="btn-danger text-sm inline-flex items-center gap-2 disabled:opacity-60">
            {busy ? <Loader2 size={14} className="animate-spin" /> : <Trash2 size={14} />} Delete
          </button>
        </>
      )}
    >
      <div className="flex items-start gap-3">
        <AlertTriangle size={20} className="text-red-400 mt-0.5 shrink-0" />
        <p className="text-sm text-[var(--text-muted)]">This action cannot be undone.</p>
      </div>
    </Modal>
  )
}

// ─── Small ranking list card ────────────────────────────────────────────────
function RankCard({ title, icon: Icon, rows, labelKey, currency, empty }) {
  const max = rows.reduce((m, r) => Math.max(m, r.count), 0) || 1
  return (
    <Card>
      {/* CardHeader is safe for these: the titles are short, so `truncate` has
          nothing to cut, and its muted icon slot reproduces the hand-rolled
          inline-flex heading exactly - which as a DIRECT child of a flex-col
          Card would have stretched to full width instead of hugging its text. */}
      <CardHeader title={title} icon={Icon} />
      {rows.length === 0 ? (
        <p className="text-sm text-[var(--text-muted)] py-6 text-center">{empty}</p>
      ) : (
        <ul className="space-y-2">
          {rows.map((r) => (
            <li key={r[labelKey] || 'x'} className="text-sm" aria-label={`${r[labelKey]}: ${r.count} ${r.count === 1 ? 'event' : 'events'}`}>
              <div className="flex items-center justify-between gap-2">
                <span className="font-mono text-xs text-[var(--text-primary)] truncate" title={r[labelKey]}>{r[labelKey]}</span>
                <span className="text-[var(--text-muted)] text-xs shrink-0">
                  {r.count} {r.count === 1 ? 'event' : 'events'}
                  {r.totalCost > 0 && <span className="ml-2 text-amber-400">{formatCurrencyCompact(r.totalCost, currency)}</span>}
                </span>
              </div>
              <div className="mt-1 h-1.5 rounded bg-[var(--input-bg)] overflow-hidden">
                <div className="h-full rounded" style={{ width: `${(r.count / max) * 100}%`, background: withAlpha(colorAt(0), 0.75) }} />
              </div>
            </li>
          ))}
        </ul>
      )}
    </Card>
  )
}

// ─── Page ─────────────────────────────────────────────────────────────────────
export default function TyreServiceEvents() {
  const { activeCountry, activeCurrency } = useSettings()
  const [rows, setRows] = useState(null)
  const [error, setError] = useState('')
  const [refreshing, setRefreshing] = useState(false)
  const [updatedAt, setUpdatedAt] = useState(null)

  const [typeFilter, setTypeFilter] = useState('all')
  const [siteFilter, setSiteFilter] = useState('all')
  const [positionFilter, setPositionFilter] = useState('all')
  const [from, setFrom] = useState('')
  const [to, setTo] = useState('')
  const [search, setSearch] = useState('')
  const [searchParams, setSearchParams] = useSearchParams()
  const tab = TAB_IDS.includes(searchParams.get('tab')) ? searchParams.get('tab') : 'overview'
  const setTab = useCallback((id) => {
    setSearchParams((prev) => {
      const next = new URLSearchParams(prev)
      if (id === 'overview') next.delete('tab'); else next.set('tab', id)
      return next
    }, { replace: true })
  }, [setSearchParams])

  const [modalOpen, setModalOpen] = useState(false)
  const [editRow, setEditRow] = useState(null)
  const [deleteRow, setDeleteRow] = useState(null)
  const [deleting, setDeleting] = useState(false)

  const load = useCallback(async () => {
    setRefreshing(true); setError('')
    try {
      const data = await listServiceEvents({ country: activeCountry })
      setRows(Array.isArray(data) ? data : [])
      setUpdatedAt(new Date())
    } catch (err) {
      setError(isMissingRelation(err) ? 'missing' : (toUserMessage(err, 'Could not load service events.')))
      setRows([])
    } finally {
      setRefreshing(false)
    }
  }, [activeCountry])

  useEffect(() => { load() }, [load])

  // Whole-dataset analytics (KPIs, breakdown, trend, rankings). Honest on [].
  const analysis = useMemo(() => analyzeServiceEvents(rows || [], { periodDays: 30, months: 12 }), [rows])
  const siteOptions = useMemo(() => distinctValues(rows || [], 'site'), [rows])
  const positionOptions = useMemo(() => distinctValues(rows || [], 'position'), [rows])

  // Newest first by default; EnterpriseTable re-sorts on any header click and
  // pages the WHOLE filtered set (no 500-row cap, no slice).
  const filtered = useMemo(() => {
    const list = filterEvents(rows || [], { type: typeFilter, site: siteFilter, position: positionFilter, from, to, search })
    return sortRows(list.map(serviceEventRow), { key: 'day', dir: 'desc' })
  }, [rows, typeFilter, siteFilter, positionFilter, from, to, search])

  const chartText = cssVar('--text-muted', '#9ca3af')
  const gridColor = cssVar('--panel-2', 'rgba(148,163,184,0.15)')

  const donutData = {
    labels: analysis.breakdown.items.map((i) => i.label),
    datasets: [{
      data: analysis.breakdown.items.map((i) => i.count),
      backgroundColor: analysis.breakdown.items.map((i) => i.color),
      borderWidth: 0,
    }],
  }
  const donutOpts = {
    responsive: true, maintainAspectRatio: false,
    plugins: { legend: { position: 'right', labels: { color: chartText, boxWidth: 12 } } },
  }

  const trendData = {
    labels: analysis.trend.map((b) => b.label),
    datasets: [{
      label: 'Events',
      data: analysis.trend.map((b) => b.total),
      backgroundColor: withAlpha(colorAt(0), 0.8),
      borderRadius: 4,
      maxBarThickness: 28,
    }],
  }
  const barOpts = {
    responsive: true, maintainAspectRatio: false,
    plugins: { legend: { display: false } },
    scales: {
      x: { ticks: { color: chartText, maxRotation: 0, autoSkip: true }, grid: { display: false } },
      y: { beginAtZero: true, ticks: { color: chartText, precision: 0 }, grid: { color: gridColor } },
    },
  }

  const siteChart = {
    labels: analysis.bySite.map((s) => s.site),
    datasets: [{
      label: 'Events',
      data: analysis.bySite.map((s) => s.count),
      backgroundColor: withAlpha(colorAt(1), 0.8),
      borderRadius: 4,
      maxBarThickness: 22,
    }],
  }
  const siteBarOpts = {
    ...barOpts,
    indexAxis: 'y',
    scales: {
      x: { beginAtZero: true, ticks: { color: chartText, precision: 0 }, grid: { color: gridColor } },
      y: { ticks: { color: chartText }, grid: { display: false } },
    },
  }

  const exportRows = useMemo(() => filtered.map(serviceEventExportRow), [filtered])
  const fileName = reportFileName('TyrePulse Tyre Service Events', activeCountry && activeCountry !== 'All' ? activeCountry : null, reportDateLabel())
  const doExport = async (kind) => {
    try {
      if (kind === 'excel') await exportToExcel(exportRows, SERVICE_EVENT_EXPORT_COLS, SERVICE_EVENT_EXPORT_HEADERS, fileName, 'Service events', { currency: activeCurrency })
      else await exportToPdf(exportRows, SERVICE_EVENT_EXPORT_COLS.map((c, i) => ({ key: c, header: SERVICE_EVENT_EXPORT_HEADERS[i] })), 'Tyre Service Events', fileName, 'landscape', '', { currency: activeCurrency })
    } catch (err) {
      setError(toUserMessage(err, 'Could not export. Try again.'))
    }
  }

  const k = analysis.kpis
  const kpis = [
    { label: 'Total events', value: k.total, icon: Activity, tone: 'text-[var(--text-primary)]',
      sub: `${analysis.breakdown.items.length} event ${analysis.breakdown.items.length === 1 ? 'type' : 'types'}` },
    { label: `Last ${k.periodDays} days`, value: k.thisPeriod, icon: TrendingUp, tone: 'text-sky-400',
      sub: 'recent activity' },
    { label: 'Top event type', value: k.topType ? k.topType.label : 'N/A', icon: Gauge, tone: 'text-green-400',
      sub: k.topType ? `${k.topType.count} logged` : 'no events yet' },
    { label: 'Assets serviced', value: k.distinctAssets, icon: Building2, tone: 'text-blue-400',
      sub: `${k.distinctTyres} distinct tyres` },
    { label: 'Removals documented', value: k.removalEvents ? `${k.removalDocumentedPct}%` : 'N/A', icon: ClipboardCheck, tone: 'text-amber-400',
      sub: k.removalEvents ? `${k.removalBlank} of ${k.removalEvents} missing reason` : 'no removals' },
    { label: 'Mean interval', value: k.meanDaysBetween == null ? 'N/A' : `${k.meanDaysBetween}d`, icon: Timer, tone: 'text-teal-400',
      sub: k.meanDaysBetween == null ? 'need 2+ events / tyre' : 'between events per tyre' },
  ]

  const clearFilters = () => { setTypeFilter('all'); setSiteFilter('all'); setPositionFilter('all'); setFrom(''); setTo(''); setSearch('') }
  const hasFilters = typeFilter !== 'all' || siteFilter !== 'all' || positionFilter !== 'all' || from || to || search
  const openCreate = () => { setEditRow(null); setModalOpen(true) }
  const openEdit = useCallback((r) => { setEditRow(r); setModalOpen(true) }, [])

  const columns = useMemo(() => [
    { id: 'day', header: 'Date', accessorFn: (r) => blankToUndef(r.day), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => <span className="whitespace-nowrap tabular-nums text-[var(--text-secondary)]">{getValue() || 'N/A'}</span> },
    { id: 'type', header: 'Type', accessorFn: (r) => r.typeLabel, sortingFn: valueSort,
      cell: ({ row }) => {
        const r = row.original
        const Icon = EVENT_ICON[r.event_type] || CircleDot
        return (
          <span className={`badge text-[11px] px-2 py-0.5 rounded inline-flex items-center gap-1 ${BADGE_STYLES[r.event_type] || BADGE_STYLES.other}`}>
            <Icon size={11} aria-hidden="true" /> {r.typeLabel}
          </span>
        )
      } },
    { id: 'tyre_serial', header: 'Serial', accessorFn: (r) => blankToUndef(r.tyre_serial), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => <span className="font-mono text-xs text-[var(--text-primary)]">{getValue() || 'N/A'}</span> },
    { id: 'asset_no', header: 'Asset', accessorFn: (r) => blankToUndef(r.asset_no), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => <span className="font-mono text-xs text-[var(--text-secondary)]">{getValue() || 'N/A'}</span> },
    { id: 'position', header: 'Position', accessorFn: (r) => blankToUndef(r.position), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => getValue() || 'N/A' },
    { id: 'tread', header: 'Tread (mm)', accessorFn: (r) => r.treadValue ?? undefined, sortingFn: valueSort, sortUndefined: 'last', meta: { align: 'right' },
      cell: ({ getValue }) => <span className="tabular-nums">{getValue() ?? 'N/A'}</span> },
    { id: 'pressure', header: 'PSI', accessorFn: (r) => r.pressureValue ?? undefined, sortingFn: valueSort, sortUndefined: 'last', meta: { align: 'right' },
      cell: ({ getValue }) => <span className="tabular-nums">{getValue() ?? 'N/A'}</span> },
    { id: 'cost', header: 'Cost', accessorFn: (r) => r.costValue ?? undefined, sortingFn: valueSort, sortUndefined: 'last', meta: { align: 'right' },
      cell: ({ getValue }) => <span className="tabular-nums">{getValue() == null ? 'N/A' : formatCurrencyCompact(getValue(), activeCurrency)}</span> },
    { id: 'technician', header: 'Technician', accessorFn: (r) => blankToUndef(r.technician), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => getValue() || 'N/A' },
    { id: 'site', header: 'Site', accessorFn: (r) => blankToUndef(r.site), sortingFn: valueSort, sortUndefined: 'last',
      cell: ({ getValue }) => getValue() || 'N/A' },
    { id: 'actions', header: () => <span className="sr-only">Actions</span>, enableSorting: false, meta: { export: false },
      cell: ({ row }) => {
        const r = row.original
        const label = r.tyre_serial || r.asset_no || 'event'
        return (
          <div className="flex items-center gap-1 justify-end">
            <button type="button" onClick={(e) => { e.stopPropagation(); openEdit(r) }} aria-label={`Edit service event ${label}`} title="Edit" className="w-9 h-9 inline-flex items-center justify-center rounded-lg hover:bg-[var(--input-bg)] text-[var(--text-muted)] hover:text-[var(--text-primary)] focus:outline-none focus-visible:ring-2 focus-visible:ring-[var(--accent,#16a34a)]"><Pencil size={14} aria-hidden="true" /></button>
            <button type="button" onClick={(e) => { e.stopPropagation(); setDeleteRow(r) }} aria-label={`Delete service event ${label}`} title="Delete" className="w-9 h-9 inline-flex items-center justify-center rounded-lg hover:bg-red-900/30 text-[var(--text-muted)] hover:text-red-400 focus:outline-none focus-visible:ring-2 focus-visible:ring-red-500"><Trash2 size={14} aria-hidden="true" /></button>
          </div>
        )
      } },
  ], [activeCurrency, openEdit])

  const confirmDelete = useCallback(async () => {
    if (!deleteRow) return
    setDeleting(true)
    try {
      await deleteServiceEvent(deleteRow.id)
      setDeleteRow(null)
      await load()
    } catch (err) {
      setError(toUserMessage(err, 'Could not delete the service event.'))
    } finally {
      setDeleting(false)
    }
  }, [deleteRow, load])

  const hasData = rows && rows.length > 0
  // A failed read must never render as "no events" or a row of zeros.
  const loadFailed = Boolean(error && error !== 'missing')

  return (
    <div className="space-y-6">
      <PageHeader
        title="Tyre Service Events"
        subtitle="Operational fit, remove, rotate, repair and inflation log per tyre - the lifecycle history behind CPK and rotation, with tread, pressure, cost and technician."
        icon={Wrench}
        onRefresh={load}
        refreshing={refreshing}
        updatedAt={updatedAt}
        actions={
          <div className="flex flex-wrap items-center gap-2">
            <button type="button" onClick={() => doExport('excel')} className="btn-secondary text-sm inline-flex items-center gap-1.5 min-h-[44px]" disabled={!filtered.length} title="Exports the events matching the register filters">
              <FileSpreadsheet size={14} aria-hidden="true" /> Excel
            </button>
            <button type="button" onClick={() => doExport('pdf')} className="btn-secondary text-sm inline-flex items-center gap-1.5 min-h-[44px]" disabled={!filtered.length} title="Exports the events matching the register filters">
              <FileText size={14} aria-hidden="true" /> PDF
            </button>
            <button type="button" onClick={openCreate} className="btn-primary text-sm inline-flex items-center gap-1.5 min-h-[44px]" disabled={error === 'missing'}>
              <Plus size={14} aria-hidden="true" /> Log event
            </button>
          </div>
        }
      />

      {/* Both banners carried a DEAD `border border-<colour>` class - Card sets
          `border` inline and wins - so the amber and red edges they depend on to
          read as a warning at all are now the `tone` prop. Row direction is
          inline for the same reason: `.flex-col` is emitted after `.flex-row`. */}
      {error === 'missing' && (
        <Card tone="warn" className="items-start gap-3" style={{ flexDirection: 'row' }}>
          <AlertTriangle size={18} className="text-amber-400 mt-0.5 shrink-0" />
          <div>
            <p className="text-amber-300 font-medium">Tyre service events are not enabled on this database yet.</p>
            <p className="text-[var(--text-muted)] text-sm mt-1">
              Apply <span className="font-mono text-[var(--text-primary)]">MIGRATIONS_V151_TYRE_SERVICE_EVENTS.sql</span>, then reload.
            </p>
          </div>
        </Card>
      )}
      {error && error !== 'missing' && (
        <Card tone="crit" role="alert" className="items-start justify-between gap-3" style={{ flexDirection: 'row' }}>
          <div className="flex items-start gap-3">
            <AlertTriangle size={18} className="text-red-400 mt-0.5 shrink-0" />
            <div><p className="text-red-300 font-medium">Could not load service events.</p><p className="text-[var(--text-muted)] text-sm mt-1">{error}</p></div>
          </div>
          <button type="button" onClick={load} className="btn-secondary text-sm inline-flex items-center gap-1.5 shrink-0 min-h-[44px]"><RefreshCw size={14} aria-hidden="true" /> Retry</button>
        </Card>
      )}

      {/* KPI tiles */}
      <div className="grid grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-3">
        {kpis.map((kp) => {
          const Icon = kp.icon
          return (
            // `kp.tone` is a text-colour class and stays on the icon and the
            // value line; it is NOT Card's `tone`, which tints the border.
            <Card key={kp.label}>
              <div className="flex items-center justify-between">
                <p className="text-xs text-[var(--text-muted)]">{kp.label}</p>
                <Icon size={16} className={kp.tone} />
              </div>
              <p className={`text-2xl font-bold mt-1 tabular-nums ${kp.tone}`}>{rows === null || loadFailed ? 'N/A' : kp.value}</p>
              <p className="text-[11px] text-[var(--text-dim)] mt-0.5">{rows === null ? '' : loadFailed ? 'not loaded' : kp.sub}</p>
            </Card>
          )
        })}
      </div>

      <PageTabs tab={tab} onChange={setTab} />

      {tab === 'overview' && (
        <div role="tabpanel" id="tse-panel-overview" aria-labelledby="tse-tab-overview" className="space-y-6">
          {loadFailed ? (
            <Card><div className="py-12 text-center text-sm text-[var(--text-muted)]">
              Analytics are unavailable because the service events could not be loaded. Use Retry above.
            </div></Card>
          ) : (<>
          {/* Charts row: type doughnut + monthly trend */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
            {/* The chart wells keep their own h-64 / h-52: that is the definite
                height chart.js needs under maintainAspectRatio:false, and it was
                never on the card, so moving to Card cannot collapse it. */}
            <Card className="lg:col-span-1">
              <CardHeader title="Events by type" />
              <div className="h-64">
                {rows === null
                  ? <div className="w-full h-full bg-[var(--input-bg)] rounded animate-pulse" />
                  : hasData && analysis.breakdown.items.length
                    ? <Doughnut data={donutData} options={donutOpts} />
                    : <div className="h-full flex items-center justify-center text-sm text-[var(--text-muted)]">No service events yet.</div>}
              </div>
            </Card>

            <Card className="lg:col-span-2">
              <CardHeader title="Events over the last 12 months" />
              <div className="h-64">
                {rows === null
                  ? <div className="w-full h-full bg-[var(--input-bg)] rounded animate-pulse" />
                  : hasData
                    ? <Bar data={trendData} options={barOpts} />
                    : <div className="h-full flex items-center justify-center text-sm text-[var(--text-muted)]">No dated events to trend.</div>}
              </div>
            </Card>
          </div>

          {/* Rankings + site breakdown */}
          <div className="grid grid-cols-1 lg:grid-cols-3 gap-4">
            <RankCard title="Most-serviced assets" icon={Building2} rows={analysis.topAssets} labelKey="asset_no" currency={activeCurrency} empty={rows === null ? 'Loading...' : 'No asset-linked events.'} />
            <RankCard title="Most-serviced positions" icon={MapPin} rows={analysis.topPositions} labelKey="position" currency={activeCurrency} empty={rows === null ? 'Loading...' : 'No position data recorded.'} />
            <Card>
              <CardHeader title="Events by site" icon={Building2} />
              <div className="h-52">
                {analysis.bySite.length
                  ? <Bar data={siteChart} options={siteBarOpts} />
                  : <div className="h-full flex items-center justify-center text-sm text-[var(--text-muted)]">{rows === null ? 'Loading...' : 'No site data recorded.'}</div>}
              </div>
            </Card>
          </div>
          </>)}
        </div>
      )}

      {tab === 'register' && (
        <div role="tabpanel" id="tse-panel-register" aria-labelledby="tse-tab-register" className="space-y-4">
          {/* Filters. No `clip`: everything out of flow in here is a native <select>
              or a native date input, which the browser paints outside the page's
              overflow context, so there is nothing for a clipped card to cut. */}
          <Card className="space-y-3">
            <div className="flex flex-wrap items-center gap-2">
              <div className="relative flex-1 min-w-[200px]">
                <Search size={15} aria-hidden="true" className="pointer-events-none absolute start-3 top-1/2 -translate-y-1/2 text-[var(--text-muted)]" />
                <CodeSearchInput pad="mixed" type="search" aria-label="Search service events" className="input ps-9 w-full" placeholder="Search serial, asset, position, technician, notes..." value={search} onChange={(e) => setSearch(e.target.value)} />
              </div>
              <select className="input" value={typeFilter} onChange={(e) => setTypeFilter(e.target.value)} aria-label="Event type">
                <option value="all">All types</option>
                {EVENT_TYPES.map((t) => <option key={t} value={t}>{EVENT_TYPE_META[t].label}</option>)}
              </select>
              <select className="input" value={siteFilter} onChange={(e) => setSiteFilter(e.target.value)} aria-label="Site" disabled={!siteOptions.length}>
                <option value="all">All sites</option>
                {siteOptions.map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
              <select className="input" value={positionFilter} onChange={(e) => setPositionFilter(e.target.value)} aria-label="Position" disabled={!positionOptions.length}>
                <option value="all">All positions</option>
                {positionOptions.map((p) => <option key={p} value={p}>{p}</option>)}
              </select>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <label htmlFor="tse-from" className="text-xs text-[var(--text-muted)]">From</label>
              <input id="tse-from" type="date" className="input" value={from} max={to || undefined} onChange={(e) => setFrom(e.target.value)} />
              <label htmlFor="tse-to" className="text-xs text-[var(--text-muted)]">To</label>
              <input id="tse-to" type="date" className="input" value={to} min={from || undefined} onChange={(e) => setTo(e.target.value)} />
              {hasFilters && <button type="button" onClick={clearFilters} className="btn-secondary text-sm inline-flex items-center gap-1.5 min-h-[44px]"><X size={14} aria-hidden="true" /> Clear filters</button>}
              <span className="text-xs text-[var(--text-muted)] ml-auto" aria-live="polite">{filtered.length} of {k.total} events</span>
            </div>
            <div className="flex flex-wrap gap-2 pt-1">
              {analysis.breakdown.items.length === 0 ? (
                <span className="text-xs text-[var(--text-dim)]">No events logged yet.</span>
              ) : EVENT_TYPES.filter((t) => analysis.breakdown.byType[t] > 0).map((t) => (
                <button
                  key={t}
                  type="button"
                  aria-pressed={typeFilter === t}
                  onClick={() => setTypeFilter((cur) => (cur === t ? 'all' : t))}
                  className={`badge text-xs px-3 min-h-[36px] rounded-lg inline-flex items-center gap-1 focus:outline-none focus-visible:ring-2 focus-visible:ring-[var(--accent,#16a34a)] ${BADGE_STYLES[t]} ${typeFilter === t ? 'ring-2 ring-[var(--text-secondary)]' : ''}`}
                >
                  {EVENT_TYPE_META[t].label}: <span className="font-semibold">{analysis.breakdown.byType[t]}</span>
                </button>
              ))}
            </div>
          </Card>

          <Card pad="none" clip>
            <EnterpriseTable
              columns={columns}
              data={filtered}
              getRowId={(r) => String(r.id)}
              loading={rows === null}
              error={error && error !== 'missing' ? error : null}
              onRetry={load}
              enableGlobalFilter={false}
              enableColumnFilters={false}
              enableExport={false}
              viewKey="tyre-service-events"
              initialPageSize={50}
              pageSizeOptions={[25, 50, 100, 250]}
              emptyMessage={rows && rows.length === 0 ? 'No service events logged yet. Use "Log event" to add the first.' : 'No events match these filters.'}
              emptyIcon={<Filter size={22} className="opacity-60" aria-hidden="true" />}
            />
          </Card>
        </div>
      )}

      <EventModal open={modalOpen} initial={editRow} onClose={() => setModalOpen(false)} onSaved={load} />
      <ConfirmDelete open={Boolean(deleteRow)} busy={deleting} onCancel={() => setDeleteRow(null)} onConfirm={confirmDelete} />
    </div>
  )
}
