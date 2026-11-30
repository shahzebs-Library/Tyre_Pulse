/**
 * Repair Requests (RFR) - route /repair-requests
 *
 * An RFR is the document a driver or operator raises BEFORE a job card exists.
 * The chain the workshop actually runs is
 *   RFR  ->  Job Card (work_orders)  ->  MIS store issue  ->  parts lines,
 * and until now only the last three links were in the system. `work_orders.rfr_no`
 * has carried the reference all along (measured live: 57,192 of 90,535 cards name
 * one, and all 57,192 are distinct), but the REQUEST itself, the hours before
 * somebody carded it, and the requests nobody ever carded were invisible.
 *
 * THREE TABS, ANSWERING THREE DIFFERENT QUESTIONS:
 *   1. Requests            the live queue: what is waiting on the workshop now
 *   2. RFR on job cards    the history already in the system, useful on day one
 *   3. Analytics           where the time goes between raising and carding
 *
 * ALL ARITHMETIC LIVES IN THE PURE ENGINE `src/lib/repairRequests.js`. The
 * tiles, the table, the charts and both exports read the same functions, so a
 * figure on screen and the same figure in Excel cannot drift.
 *
 * THE HONESTY RULES THIS PAGE ENFORCES:
 *  - An unmeasurable figure renders "Not measurable", never 0. A median over a
 *    set where nothing converted is not zero hours; zero reads as instant.
 *  - Tab 1 degrades to a stated "not provisioned yet" panel when the backing
 *    table is absent, rather than an empty list that reads as "no requests".
 *  - Time to acknowledge is reported as "Not recorded" because the schema
 *    carries no acknowledged_at. It is NOT approximated from updated_at, which
 *    any later edit would move.
 */
import ActionMenu from '../components/ui/ActionMenu'
import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import {
  Chart as ChartJS, CategoryScale, LinearScale, BarElement, LineElement,
  PointElement, ArcElement, Filler, Tooltip, Legend,
} from 'chart.js'
import { Bar, Line, Doughnut } from 'react-chartjs-2'
import {
  ClipboardList, RefreshCw, Filter, X, Search, Download, FileText, Plus,
  CheckCircle2, XCircle, Ban, ArrowRight, Clock, AlertTriangle, TrendingUp,
  Inbox, Wrench, Link2, ChevronRight, Hash, User, Camera, ListChecks,
} from 'lucide-react'
import PageHeader from '../components/ui/PageHeader'
import Card, { CardHeader } from '../components/ui/Card'
import Modal from '../components/ui/Modal'
import SideDrawer from '../components/ui/SideDrawer'
import EmptyState from '../components/EmptyState'
import EnterpriseTable from '../components/ui/EnterpriseTable'
import { useSettings } from '../contexts/SettingsContext'
import { useAuth } from '../contexts/AuthContext'
import { useLanguage } from '../contexts/LanguageContext'
import {
  listRepairRequests, listRfrJobCards, countRfrCoverage,
  createRepairRequest, setRepairRequestStatus, convertToJobCard,
} from '../lib/api/repairRequests'
import {
  RFR_STATUSES, RFR_PRIORITIES, RFR_FAULT_CATEGORIES, RFR_TARGET_HOURS,
  RFR_STATUS_META, EMPTY_RFR_FILTERS,
  canonRfrPriority, normalizeRfrStatus, rfrStatusMeta,
  nextRfrStatuses, rfrAgeHours, hoursToConvert, isRfrOverdue,
  filterRfrs, filterJobCardRfrs, summarizeRfrs, summarizeJobCardRfrs,
  rfrConversionFunnel, byRfrGroup, timeToConvertBands, rfrMonthlyTrend,
  jobCardRfrView, rfrExportRows, jobCardRfrExportRows, rfrFindings, dayKey,
  RFR_PERIODS, RFR_DEFAULT_PERIOD, RFR_PERIOD_MAX_ROWS, RFR_PAGE_SIZE, rfrPeriodRange,
  rfrExportScope, rfrScopeKey, RFR_QUEUE_FILTER_KEYS, RFR_CARD_FILTER_KEYS,
} from '../lib/repairRequests'
import { colorAt, categorical, withAlpha } from '../lib/reportColors'
import useLatestRequest from '../lib/useLatestRequest'
import { exportToExcel, exportToPdf, reportFileName } from '../lib/exportUtils'
import { toUserMessage } from '../lib/safeError'
import { safeImageSrc } from '../lib/safeUrl'
import { compareValues } from '../lib/consoleTable'
import NumberInput from '../components/ui/NumberInput'

ChartJS.register(
  CategoryScale, LinearScale, BarElement, LineElement, PointElement, ArcElement,
  Filler, Tooltip, Legend,
)

const WRITE_ROLES = new Set(['Admin', 'Manager', 'Director'])

// One sort rule for every table column: consoleTable's number/date aware
// comparison, with blank cells pushed to the end whatever the direction.
const SORT = {
  sortingFn: (a, b, id) => compareValues(a.getValue(id), b.getValue(id)),
  sortUndefined: 'last',
}
const blankToUndef = (v) => (v == null || v === '' ? undefined : v)

const TONE = {
  // `cls` carries the ink as a Tailwind class, because index.css remaps the
  // -300 text tier to a saturated ink under html.light. An inline hex cannot be
  // remapped and read as near-invisible pale text on the light theme.
  danger: { bg: 'rgba(239,68,68,0.10)', border: 'rgba(239,68,68,0.30)', cls: 'text-red-300' },
  warning: { bg: 'rgba(245,158,11,0.10)', border: 'rgba(245,158,11,0.30)', cls: 'text-amber-300' },
  info: { bg: 'rgba(59,130,246,0.10)', border: 'rgba(59,130,246,0.30)', cls: 'text-blue-300' },
  good: { bg: 'rgba(22,163,74,0.10)', border: 'rgba(22,163,74,0.30)', cls: 'text-emerald-300' },
  quiet: { bg: 'rgba(148,163,184,0.10)', border: 'rgba(148,163,184,0.25)', cls: 'text-[var(--text-secondary)]' },
}

const inputCls =
  'w-full rounded-lg bg-[var(--input-bg)] border border-[var(--input-border)] px-3 py-2 '
  + 'text-sm text-[var(--text-primary)] focus:outline-none focus:border-[var(--accent)]'

const chartOpts = (extra = {}) => ({
  responsive: true,
  maintainAspectRatio: false,
  plugins: { legend: { display: false }, ...(extra.plugins || {}) },
  ...extra,
})

/** Hours rendered for a person. Null is stated, never printed as a zero. */
function hours(n, t) {
  if (n === null || n === undefined) return t('repairrequests.common.notMeasurable')
  if (n < 1) return t('repairrequests.common.minutes', { n: Math.round(n * 60) })
  if (n < 48) return t('repairrequests.common.hoursShort', { n: Math.round(n * 10) / 10 })
  return t('repairrequests.common.daysShort', { n: Math.round(n / 24) })
}

// Display labels only. The stored tokens (status, priority, fault category)
// stay exactly as they are in the database; only what a person reads changes.
function statusLabel(raw, t) {
  const s = normalizeRfrStatus(raw)
  return s ? t(`repairrequests.status.${s}`) : t('repairrequests.common.notRecorded')
}

function priorityLabel(p, t) {
  const c = canonRfrPriority(p)
  return c ? t(`repairrequests.priority.${c.toLowerCase()}`) : t('repairrequests.common.notSet')
}

const FAULT_KEY = {
  Engine: 'engine', Transmission: 'transmission', Brakes: 'brakes', Tyres: 'tyres',
  Hydraulics: 'hydraulics', Electrical: 'electrical', Body: 'body',
  'Drum / Mixer': 'drumMixer', Pump: 'pump', 'Air System': 'airSystem',
  Cooling: 'cooling', Other: 'other',
}

/** A recognised category is translated; free text is shown verbatim. */
function faultLabel(c, t) {
  const k = FAULT_KEY[c]
  return k ? t(`repairrequests.fault.${k}`) : c
}

function Tile({ label, value, sub, icon: Icon, tone, active, onClick }) {
  const { t } = useLanguage()
  return (
    <Card
      as={onClick ? 'button' : 'div'}
      pad="tight"
      // `interactive` replaces the hand-rolled hover border and, unlike it,
      // also carries a focus-visible ring - and it is only set when the WHOLE
      // tile is genuinely a button.
      interactive={!!onClick}
      onClick={onClick}
      aria-pressed={onClick ? !!active : undefined}
      className="text-left w-full"
      // Card spreads `style` last, so the active accent still wins over the
      // borderColor Card sets from its tone.
      style={active ? { borderColor: 'var(--accent)' } : undefined}
    >
      <div className="flex items-center justify-between mb-1">
        <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{label}</span>
        {Icon && <Icon aria-hidden="true" className={`w-4 h-4 ${tone || ''}`} style={tone ? undefined : { color: 'var(--text-dim)' }} />}
      </div>
      {(() => {
        const shown = value === null || value === undefined ? t('repairrequests.common.na') : value
        // A word state (N/A, "Not recorded") is small and muted, not a big
        // coloured number.
        return typeof shown === 'string' && !/\d/.test(shown)
          ? <div className="text-sm font-semibold" style={{ color: 'var(--text-muted)' }}>{shown}</div>
          : <div className={`text-2xl font-semibold tabular-nums ${tone || ''}`} style={tone ? undefined : { color: 'var(--text-primary)' }}>{shown}</div>
      })()}
      {sub && <div className="text-[11px] mt-0.5" style={{ color: 'var(--text-dim)' }}>{sub}</div>}
    </Card>
  )
}

function StatusPill({ status }) {
  const { t } = useLanguage()
  const meta = rfrStatusMeta(status)
  const tone = meta ? TONE[meta.tone] : TONE.quiet
  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 rounded-full text-[11px] whitespace-nowrap ${tone.cls}`}
      style={{ background: tone.bg, border: `1px solid ${tone.border}` }}
    >
      {statusLabel(status, t)}
    </span>
  )
}

function PriorityPill({ priority }) {
  const { t } = useLanguage()
  const p = canonRfrPriority(priority)
  if (!p) return <span className="text-xs" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.common.notSet')}</span>
  const tone = p === 'Critical' ? TONE.danger : p === 'High' ? TONE.warning
    : p === 'Medium' ? TONE.info : TONE.good
  return (
    <span
      className={`inline-flex items-center px-2 py-0.5 rounded-full text-[11px] whitespace-nowrap ${tone.cls}`}
      style={{ background: tone.bg, border: `1px solid ${tone.border}` }}
    >
      {priorityLabel(p, t)}
    </span>
  )
}

const TABS = [
  { key: 'requests', icon: Inbox },
  { key: 'jobcards', icon: Wrench },
  { key: 'analytics', icon: TrendingUp },
]

const BLANK_FORM = {
  rfr_no: '', asset_no: '', plate_no: '', site: '', fault_category: '',
  priority: 'Medium', description: '', reported_by_name: '', odometer: '',
  engine_hours: '',
}

/** The read hit the row cap: every total and chart below covers only a part. */
function CappedNotice({ t }) {
  return (
    <Card pad="tight" style={{ background: TONE.warning.bg, borderColor: TONE.warning.border }}>
      <p role="status" className={`text-sm ${TONE.warning.cls}`}>
        {t('repairrequests.period.capped', { max: RFR_PERIOD_MAX_ROWS })}
      </p>
    </Card>
  )
}

/** A save that failed, said wherever the person is looking. */
function ActionError({ message, onDismiss, t }) {
  return (
    <div role="alert" className={`text-sm rounded-lg px-3 py-2 flex items-start justify-between gap-3 ${TONE.danger.cls}`}
      style={{ background: TONE.danger.bg, border: `1px solid ${TONE.danger.border}` }}>
      <span>{message}</span>
      <button type="button" onClick={onDismiss} className="btn-secondary text-xs">
        {t('repairrequests.common.dismiss')}
      </button>
    </div>
  )
}

export default function RepairRequests() {
  const { activeCountry } = useSettings()
  const { profile, isSuperAdmin } = useAuth()
  const { t } = useLanguage()
  const canWrite = isSuperAdmin === true || WRITE_ROLES.has(profile?.role)

  const [tab, setTab] = useState('requests')

  // Live queue
  const [queue, setQueue] = useState(null)      // { ok, reason, rows, truncated }
  const [queueLoading, setQueueLoading] = useState(true)
  const [queueError, setQueueError] = useState('')

  // History (job cards that name an RFR)
  const [cards, setCards] = useState(null)
  const [cardsLoading, setCardsLoading] = useState(true)
  const [cardsError, setCardsError] = useState('')

  // THE SERVER WINDOW. Every read (queue, job cards, analytics) asks the
  // server for one period only, default this month: reading the whole RFR
  // history (~57k job cards with custom_data) is what timed out.
  const [period, setPeriod] = useState(RFR_DEFAULT_PERIOD)
  const [custom, setCustom] = useState({ from: '', to: '' })
  const range = useMemo(
    () => rfrPeriodRange(period, new Date(), custom),
    [period, custom],
  )

  const [filters, setFilters] = useState(EMPTY_RFR_FILTERS)
  const [showFilters, setShowFilters] = useState(false)
  const [open, setOpen] = useState(null)         // request in the drawer
  const [form, setForm] = useState(null)
  const [formError, setFormError] = useState('')
  const [busy, setBusy] = useState(false)
  const [rejecting, setRejecting] = useState(null)
  const [converting, setConverting] = useState(null)
  const [notice, setNotice] = useState('')
  const [exportError, setExportError] = useState('')
  // A save that failed after its dialog had gone: said on the page.
  const [actionError, setActionError] = useState('')

  // ONE clock for the whole render, so every age on screen is measured from the
  // same instant rather than drifting row by row as the render walks the list.
  const [now, setNow] = useState(() => Date.now())

  // A slower answer for an earlier period or country must change nothing: each
  // load takes a ticket, and only the newest one may write. Every result keeps
  // the scope it was read for, so it is never shown or exported under another.
  const queueRequest = useLatestRequest()
  const cardsRequest = useLatestRequest()
  const scopeKey = rfrScopeKey(activeCountry, range)

  const loadQueue = useCallback(async () => {
    const stale = queueRequest.begin()
    const key = rfrScopeKey(activeCountry, range)
    setQueueLoading(true); setQueueError('')
    try {
      const res = await listRepairRequests({
        country: activeCountry, from: range.from, to: range.to, max: RFR_PERIOD_MAX_ROWS,
      })
      if (stale()) return
      setQueue({ ...res, scopeKey: key })
      setNow(Date.now())
    } catch (e) {
      if (stale()) return
      setQueue((prev) => (prev?.scopeKey === key ? prev : null))
      setQueueError(toUserMessage(e, t('repairrequests.errors.loadQueue')))
    } finally { if (!stale()) setQueueLoading(false) }
  }, [activeCountry, range, t, queueRequest])

  const loadCards = useCallback(async () => {
    const stale = cardsRequest.begin()
    const key = rfrScopeKey(activeCountry, range)
    setCardsLoading(true); setCardsError('')
    try {
      const [res, cov] = await Promise.all([
        listRfrJobCards({
          country: activeCountry, from: range.from, to: range.to, max: RFR_PERIOD_MAX_ROWS,
        }),
        countRfrCoverage({ country: activeCountry, from: range.from, to: range.to })
          .catch(() => null),
      ])
      if (stale()) return
      setCards({ ...res, coverage: cov, scopeKey: key })
    } catch (e) {
      if (stale()) return
      setCards((prev) => (prev?.scopeKey === key ? prev : null))
      setCardsError(toUserMessage(e, t('repairrequests.errors.loadCards')))
    } finally { if (!stale()) setCardsLoading(false) }
  }, [activeCountry, range, t, cardsRequest])

  useEffect(() => { loadQueue() }, [loadQueue])
  useEffect(() => { loadCards() }, [loadCards])
  // A save can outlive the period or country it started under. It refreshes
  // with the loaders for the scope on screen NOW: its own captured loader would
  // take the newest ticket for an old scope and leave the page loading forever.
  const latestLoad = useRef({ queue: loadQueue, cards: loadCards })
  useEffect(() => { latestLoad.current = { queue: loadQueue, cards: loadCards } }, [loadQueue, loadCards])
  // A request opened under one country or period closes with it, together with
  // its reject and convert dialogs.
  useEffect(() => { setOpen(null); setRejecting(null); setConverting(null) }, [scopeKey])
  // Which dialogs are open NOW. A save is slow enough for its dialog to close
  // and another to open, so a finished save may only touch its own.
  const formSession = useRef(0)
  const openDialogs = useRef({ form: null, converting: null })
  useEffect(() => {
    openDialogs.current = {
      form: form?.session ?? null,
      converting: converting?.row?.id ?? null,
    }
  }, [form, converting])
  // A new request is saved under the selected country, so one typed under
  // another country closes. A period change leaves it open.
  useEffect(() => { setForm(null) }, [activeCountry])

  const refreshAll = () => { loadQueue(); loadCards() }

  // ── derived: live queue ───────────────────────────────────────────────────
  // Memoised rather than computed inline: the `[]` fallback would be a NEW array
  // on every render, so every memo keyed on it would recompute the whole filter,
  // summary and chart chain on each keystroke in the search box.
  const queueCurrent = queue?.scopeKey === scopeKey
  const cardsCurrent = cards?.scopeKey === scopeKey
  const queuePending = queueLoading || (!!queue && !queueCurrent)
  const cardsPending = cardsLoading || (!!cards && !cardsCurrent)
  const coverage = cardsCurrent ? cards.coverage : null
  const queueRows = useMemo(
    () => (queue?.ok && queueCurrent ? queue.rows : []),
    [queue, queueCurrent],
  )
  const filteredQueue = useMemo(() => filterRfrs(queueRows, filters), [queueRows, filters])
  const summary = useMemo(() => summarizeRfrs(filteredQueue, now), [filteredQueue, now])
  const findings = useMemo(
    () => rfrFindings(filteredQueue, summary, now),
    [filteredQueue, summary, now],
  )

  const sortedQueue = useMemo(() => {
    // Oldest waiting first: the queue exists to be worked from the top, and a
    // request whose age is unknown sorts last rather than being treated as new.
    return [...filteredQueue].sort((a, b) => {
      const ao = isRfrOverdue(a, now) ? 1 : 0
      const bo = isRfrOverdue(b, now) ? 1 : 0
      if (ao !== bo) return bo - ao
      const ax = rfrAgeHours(a, now)
      const bx = rfrAgeHours(b, now)
      if (ax === null && bx === null) return 0
      if (ax === null) return 1
      if (bx === null) return -1
      return bx - ax
    })
  }, [filteredQueue, now])

  // ── derived: history ──────────────────────────────────────────────────────
  const cardViews = useMemo(
    () => (cards?.ok && cardsCurrent ? cards.rows.map(jobCardRfrView).filter(Boolean) : []),
    [cards, cardsCurrent],
  )
  const filteredCards = useMemo(
    () => filterJobCardRfrs(cardViews, filters),
    [cardViews, filters],
  )
  // ── table columns: one sort rule (consoleTable.compareValues, blanks last) ─
  const queueColumns = useMemo(() => [
    {
      id: 'rfr_no', header: t('repairrequests.cols.rfr'), accessorFn: (r) => blankToUndef(r.rfr_no), size: 160, ...SORT,
      cell: ({ row }) => <span className="whitespace-nowrap" style={{ color: 'var(--text-primary)' }}>{row.original.rfr_no || t('repairrequests.common.na')}</span>,
    },
    { id: 'asset_no', header: t('repairrequests.cols.asset'), accessorFn: (r) => blankToUndef(r.asset_no), size: 110, ...SORT,
      cell: ({ row }) => row.original.asset_no || t('repairrequests.common.na') },
    {
      id: 'fault_category', header: t('repairrequests.cols.fault'), accessorFn: (r) => blankToUndef(r.fault_category), size: 200, ...SORT,
      cell: ({ row }) => (
        <span className="block max-w-[22rem] truncate" title={row.original.description || ''}>
          {row.original.fault_category ? faultLabel(row.original.fault_category, t) : t('repairrequests.common.notRecorded')}
        </span>
      ),
    },
    { id: 'site', header: t('repairrequests.cols.site'), accessorFn: (r) => blankToUndef(r.site), size: 120, ...SORT,
      cell: ({ row }) => row.original.site || t('repairrequests.common.notRecorded') },
    {
      id: 'priority', header: t('repairrequests.cols.priority'), size: 110, ...SORT,
      accessorFn: (r) => {
        const i = RFR_PRIORITIES.indexOf(canonRfrPriority(r.priority))
        return i < 0 ? undefined : RFR_PRIORITIES.length - i
      },
      cell: ({ row }) => <PriorityPill priority={row.original.priority} />,
      meta: { exportValue: (r) => priorityLabel(r.priority, t) },
    },
    {
      id: 'status', header: t('repairrequests.cols.status'), accessorFn: (r) => statusLabel(r.status, t), size: 150, ...SORT,
      cell: ({ row }) => <StatusPill status={row.original.status} />,
    },
    {
      id: 'waiting', header: t('repairrequests.cols.waiting'), size: 110, ...SORT, meta: { align: 'right' },
      accessorFn: (r) => blankToUndef(rfrAgeHours(r, now)),
      cell: ({ row }) => {
        const overdue = isRfrOverdue(row.original, now)
        return (
          <span className={`whitespace-nowrap tabular-nums ${overdue ? 'text-red-300 font-semibold' : ''}`}>
            {overdue && <AlertTriangle aria-label={t('repairrequests.queue.pastTargetAria')} className="w-3 h-3 inline mr-1" />}
            {hours(rfrAgeHours(row.original, now), t)}
          </span>
        )
      },
    },
    { id: 'work_order_no', header: t('repairrequests.cols.jobCard'), accessorFn: (r) => blankToUndef(r.work_order_no), size: 150, ...SORT,
      cell: ({ row }) => row.original.work_order_no || '' },
    {
      id: 'open', header: '', enableSorting: false, size: 40, meta: { export: false },
      cell: () => <ChevronRight aria-hidden="true" className="w-4 h-4 inline" style={{ color: 'var(--text-dim)' }} />,
    },
  ], [now, t])

  const cardColumns = useMemo(() => [
    { id: 'rfr_no', header: t('repairrequests.cols.rfr'), accessorFn: (r) => blankToUndef(r.rfr_no), size: 160, ...SORT,
      cell: ({ row }) => <span style={{ color: 'var(--text-primary)' }}>{row.original.rfr_no || t('repairrequests.common.na')}</span> },
    { id: 'rfr_period', header: t('repairrequests.cols.period'), accessorFn: (r) => blankToUndef(r.rfr_period), size: 90, ...SORT,
      cell: ({ row }) => row.original.rfr_period || t('repairrequests.common.na') },
    { id: 'raised_by', header: t('repairrequests.cols.raisedBy'), accessorFn: (r) => blankToUndef(r.raised_by), size: 130, ...SORT,
      cell: ({ row }) => row.original.raised_by || t('repairrequests.common.notRecorded') },
    { id: 'raised_at', header: t('repairrequests.cols.raisedOn'), accessorFn: (r) => blankToUndef(r.raised_at), size: 140, ...SORT,
      cell: ({ row }) => row.original.raised_at || t('repairrequests.common.notRecorded') },
    { id: 'work_order_no', header: t('repairrequests.cols.jobCard'), accessorFn: (r) => blankToUndef(r.work_order_no), size: 160, ...SORT,
      cell: ({ row }) => row.original.work_order_no || t('repairrequests.common.na') },
    { id: 'asset_no', header: t('repairrequests.cols.asset'), accessorFn: (r) => blankToUndef(r.asset_no), size: 110, ...SORT,
      cell: ({ row }) => row.original.asset_no || t('repairrequests.common.na') },
    { id: 'site', header: t('repairrequests.cols.site'), accessorFn: (r) => blankToUndef(r.site), size: 120, ...SORT,
      cell: ({ row }) => row.original.site || t('repairrequests.common.notRecorded') },
    { id: 'work_type', header: t('repairrequests.cols.type'), accessorFn: (r) => blankToUndef(r.work_type), size: 110, ...SORT,
      cell: ({ row }) => row.original.work_type || t('repairrequests.common.na') },
    { id: 'status', header: t('repairrequests.cols.cardStatus'), accessorFn: (r) => blankToUndef(r.status), size: 120, ...SORT,
      cell: ({ row }) => row.original.status || t('repairrequests.common.na') },
  ], [t])
  const cardSummary = useMemo(() => summarizeJobCardRfrs(filteredCards), [filteredCards])
  // The server counts the whole period with no filters. It is shown only beside
  // a tile describing that same set: not when the read was capped, and not when
  // any filter this tab applies is set, even one that keeps every loaded row.
  const showCoverage = !cards?.truncated
    && !RFR_CARD_FILTER_KEYS.some((k) => String(filters[k] ?? '').trim())

  // ── derived: analytics (over whichever tab's set is in view) ──────────────
  const funnel = useMemo(() => rfrConversionFunnel(filteredQueue), [filteredQueue])
  const convertBands = useMemo(() => timeToConvertBands(filteredQueue), [filteredQueue])
  const byFault = useMemo(() => byRfrGroup(filteredQueue, 'fault_category'), [filteredQueue])
  const bySiteQueue = useMemo(() => byRfrGroup(filteredQueue, 'site', { limit: 12 }), [filteredQueue])
  const bySiteCards = useMemo(() => byRfrGroup(filteredCards, 'site', { limit: 12 }), [filteredCards])
  const trend = useMemo(() => rfrMonthlyTrend(filteredQueue, { months: 12, now }), [filteredQueue, now])
  const cardTrend = useMemo(
    () => rfrMonthlyTrend(filteredCards, { months: 12, now, dateField: 'opened_at' }),
    [filteredCards, now],
  )

  // ── options derived from what is loaded, never invented ───────────────────
  const siteOptions = useMemo(() => {
    const set = new Set()
    for (const r of queueRows) if (r?.site) set.add(r.site)
    for (const r of cardViews) if (r?.site) set.add(r.site)
    return [...set].sort()
  }, [queueRows, cardViews])

  const activeFilterCount = useMemo(
    () => Object.entries(filters).filter(([, v]) => !!String(v || '').trim()).length,
    [filters],
  )
  const setFilter = (k, v) => setFilters((f) => ({ ...f, [k]: v }))

  // ── exports ───────────────────────────────────────────────────────────────
  // Stored tokens read as the same words the screen shows.
  const filterText = (key, value) => {
    if (key === 'status') return statusLabel(value, t)
    if (key === 'priority') return priorityLabel(value, t)
    if (key === 'faultCategory') return faultLabel(value, t)
    return value
  }

  // Period, country, filters and any cap, written into the file itself.
  const exportScopeFor = (result, keys) => {
    const scope = rfrExportScope({
      from: range.from, to: range.to, country: activeCountry,
      filters, keys, truncated: result?.truncated,
    })
    const meta = {
      [t('repairrequests.period.label')]: t('repairrequests.period.window', { from: scope.from, to: scope.to }),
      [t('repairrequests.export.country')]: scope.country || t('repairrequests.export.allCountries'),
      [t('repairrequests.export.filters')]: scope.filters.length
        ? scope.filters.map(([k, v]) => `${t(`repairrequests.export.filter.${k}`)}: ${filterText(k, v)}`).join(', ')
        : t('repairrequests.export.noFilters'),
      [t('repairrequests.export.coverage')]: scope.partial
        ? t('repairrequests.export.partial', { max: RFR_PERIOD_MAX_ROWS })
        : t('repairrequests.export.complete'),
    }
    // The PDF header is ONE unwrapped line, so it carries only the window and
    // the cap warning. Everything, however long, goes in a wrapping table.
    const note = [
      t('repairrequests.period.window', { from: scope.from, to: scope.to }),
      scope.partial ? t('repairrequests.export.partialShort', { max: RFR_PERIOD_MAX_ROWS }) : null,
    ].filter(Boolean).join(' | ')
    const table = {
      title: t('repairrequests.export.scopeTitle'),
      columns: [
        { key: 'item', header: t('repairrequests.export.scopeItem') },
        { key: 'value', header: t('repairrequests.export.scopeValue') },
      ],
      rows: Object.entries(meta).map(([item, value]) => ({ item, value })),
    }
    return { meta, note, table, partial: scope.partial }
  }

  const writeExport = (kind, { rows, columns, headers, title, file, scope }) => {
    const name = scope.partial ? reportFileName(file, 'partial') : reportFileName(file)
    if (kind === 'excel') {
      return exportToExcel(rows, columns, headers, name, 'Data', { title, meta: scope.meta })
    }
    return exportToPdf(
      rows,
      columns.map((k, i) => ({ key: k, header: headers[i] })),
      title,
      name,
      'landscape',
      '',
      { subtitleNote: scope.note, extraTable: scope.table },
    )
  }

  const exportQueue = (kind) => writeExport(kind, {
    ...rfrExportRows(sortedQueue, now),
    title: 'Repair Requests (RFR)',
    file: 'TyrePulse Repair Requests',
    scope: exportScopeFor(queue, RFR_QUEUE_FILTER_KEYS),
  })

  const exportCards = (kind) => writeExport(kind, {
    ...jobCardRfrExportRows(filteredCards),
    title: 'RFR references on job cards',
    file: 'TyrePulse RFR Job Cards',
    scope: exportScopeFor(cards, RFR_CARD_FILTER_KEYS),
  })

  const exportAnalytics = (kind) => {
    // The analytics export is the numbers behind the charts, not a picture of
    // them: a sheet somebody can reconcile beats an image they cannot.
    const rows = [
      ...funnel.map((s) => ({
        section: 'Conversion funnel', label: s.label, value: s.count,
        share: s.pct === null ? 'Not measurable' : `${s.pct}%`,
      })),
      ...convertBands.bands.map((b) => ({
        section: 'Time to job card', label: b.label, value: b.count, share: '',
      })),
      { section: 'Time to job card', label: 'Never converted', value: convertBands.unconverted, share: '' },
      ...byFault.map((g) => ({ section: 'Fault category', label: g.label, value: g.count, share: '' })),
      ...bySiteQueue.map((g) => ({ section: 'Site', label: g.label, value: g.count, share: '' })),
      ...trend.points.map((p) => ({
        section: 'Monthly', label: p.month, value: p.count, share: `${p.converted} converted`,
      })),
    ]
    const columns = ['section', 'label', 'value', 'share']
    const headers = ['Section', 'Item', 'Count', 'Detail']
    return writeExport(kind, {
      rows,
      columns,
      headers,
      title: 'Repair request analytics',
      file: 'TyrePulse RFR Analytics',
      scope: exportScopeFor(queue, RFR_QUEUE_FILTER_KEYS),
    })
  }

  const exportForTab = async (kind) => {
    setExportError('')
    try {
      if (tab === 'jobcards') await exportCards(kind)
      else if (tab === 'analytics') await exportAnalytics(kind)
      else await exportQueue(kind)
    } catch (e) {
      setExportError(toUserMessage(e, t('repairrequests.errors.export')))
    }
  }

  const exportDisabled = tab === 'jobcards'
    ? cardsPending || !filteredCards.length
    : tab === 'analytics'
      ? queuePending || !filteredQueue.length
      : queuePending || !sortedQueue.length

  // ── actions ───────────────────────────────────────────────────────────────
  // Every opening is its own session, so a save closes only what it started
  // from, even when the same request has since been opened again.
  const dialogSession = useRef(0)
  const openRow = (r) => { dialogSession.current += 1; setOpen(r) }
  const startReject = (row) => { dialogSession.current += 1; setRejecting({ row, reason: '' }) }
  const startConvert = (row) => {
    dialogSession.current += 1; setFormError(''); setConverting({ row, workOrderNo: '' })
  }
  const closeSession = (session) => {
    if (dialogSession.current !== session) return
    setRejecting(null); setConverting(null); setOpen(null)
  }

  // A failure can surface beside another request, so it names its own.
  const failedFor = (ref, message) => [ref, message].filter(Boolean).join(': ')

  const move = async (row, status, reason) => {
    const session = dialogSession.current
    setBusy(true); setNotice(''); setActionError('')
    try {
      await setRepairRequestStatus(row.id, status, { reason })
      closeSession(session)
      await latestLoad.current.queue()
    } catch (e) {
      setActionError(failedFor(row.rfr_no, toUserMessage(e, t('repairrequests.errors.update'))))
    } finally { setBusy(false) }
  }

  const doConvert = async () => {
    if (!converting) return
    const { id } = converting.row
    const session = dialogSession.current
    const fail = (message) => (dialogSession.current === session
      && openDialogs.current.converting === id
      ? setFormError(message)
      : setActionError(failedFor(converting.row.rfr_no, message)))
    setBusy(true); setNotice(''); setActionError('')
    try {
      const res = await convertToJobCard(id, {
        workOrderNo: converting.workOrderNo,
      })
      if (!res.ok) {
        fail(res.detail || t('repairrequests.errors.convertUnavailable'))
        return
      }
      const jc = (res.row && (res.row.work_order_no || res.row.workOrderNo))
        || converting.workOrderNo
      const rfr = converting.row.rfr_no
      setNotice(jc
        ? (rfr
          ? t('repairrequests.notice.convertedWithRfr', { rfr, jc })
          : t('repairrequests.notice.convertedNoRfr', { jc }))
        : t('repairrequests.notice.convertedGeneric'))
      closeSession(session)
      await Promise.all([latestLoad.current.queue(), latestLoad.current.cards()])
    } catch (e) {
      fail(toUserMessage(e, t('repairrequests.errors.convert')))
    } finally { setBusy(false) }
  }

  const openForm = () => {
    setFormError('')
    // The RFR number is minted by the database when the request is saved
    // (trigger repair_request_mint_rfr on insert, per-country per-month
    // sequence). It is NOT previewed here: next_rfr_no advances the counter,
    // so a preview would burn a number every time the form is opened.
    formSession.current += 1
    setForm({ ...BLANK_FORM, site: filters.site || '', session: formSession.current })
  }

  const submitForm = async (e) => {
    e.preventDefault()
    if (!form?.asset_no?.trim()) { setFormError(t('repairrequests.errors.assetRequired')); return }
    if (!form?.description?.trim()) { setFormError(t('repairrequests.errors.descriptionRequired')); return }
    const { session, ...fields } = form
    setBusy(true); setFormError(''); setActionError('')
    try {
      await createRepairRequest({
        ...fields,
        country: activeCountry && activeCountry !== 'All' ? activeCountry : null,
        reported_at: new Date().toISOString(),
      })
      setForm((cur) => (cur?.session === session ? null : cur))
      await latestLoad.current.queue()
    } catch (err) {
      const message = toUserMessage(err, t('repairrequests.errors.raise'))
      if (openDialogs.current.form === session) setFormError(message)
      else setActionError(failedFor(fields.asset_no.trim(), message))
    } finally { setBusy(false) }
  }

  // Shown once, in the topmost surface: a dialog opened after the save started
  // would otherwise cover the report of its failure.
  const errorSurface = form ? 'form'
    : converting ? 'convert'
      : rejecting ? 'reject'
        : open ? 'drawer' : 'page'
  const actionErrorAt = (surface) => (actionError && errorSurface === surface
    ? <ActionError message={actionError} onDismiss={() => setActionError('')} t={t} />
    : null)

  // ── stable dialog close handlers ──────────────────────────────────────────
  // `useDialogBehavior` still lists `onClose` in its effect deps, so an inline
  // arrow is a fresh identity on every render. All three of these dialogs keep
  // their form state HERE in the page, so each keystroke would tear the effect
  // down and re-focus the panel, making the field untypeable. A stable callback
  // is what keeps the effect running exactly once per open/close.
  const closeReject = useCallback(() => setRejecting(null), [])
  const closeConvert = useCallback(() => setConverting(null), [])
  const closeForm = useCallback(() => setForm(null), [])

  // ── chart data (palette follows the shared report theme) ──────────────────
  const funnelData = useMemo(() => {
    const steps = funnel.filter((s) => s.key !== 'rejected' && s.key !== 'cancelled')
    return {
      labels: steps.map((s) => t(`repairrequests.funnel.${s.key}`)),
      datasets: [{
        label: t('repairrequests.analytics.requests'),
        data: steps.map((s) => s.count),
        backgroundColor: steps.map((_, i) => withAlpha(colorAt(i), 0.75)),
        borderColor: steps.map((_, i) => colorAt(i)),
        borderWidth: 1,
      }],
    }
  }, [funnel, t])

  const bandData = useMemo(() => ({
    labels: convertBands.bands.map((b) => t(`repairrequests.bands.${b.key}`)),
    datasets: [{
      label: t('repairrequests.analytics.requests'),
      data: convertBands.bands.map((b) => b.count),
      backgroundColor: convertBands.bands.map((_, i) => withAlpha(colorAt(i), 0.75)),
      borderColor: convertBands.bands.map((_, i) => colorAt(i)),
      borderWidth: 1,
    }],
  }), [convertBands, t])

  const faultData = useMemo(() => ({
    labels: byFault.map((g) => faultLabel(g.label, t)),
    datasets: [{ data: byFault.map((g) => g.count), backgroundColor: categorical(byFault.length), borderWidth: 0 }],
  }), [byFault, t])

  const siteData = useMemo(() => ({
    labels: bySiteQueue.map((g) => g.label),
    datasets: [{
      label: t('repairrequests.analytics.requests'),
      data: bySiteQueue.map((g) => g.count),
      backgroundColor: bySiteQueue.map((_, i) => withAlpha(colorAt(i), 0.75)),
      borderColor: bySiteQueue.map((_, i) => colorAt(i)),
      borderWidth: 1,
    }],
  }), [bySiteQueue, t])

  const trendData = useMemo(() => ({
    labels: trend.points.map((p) => p.month),
    datasets: [
      {
        label: t('repairrequests.analytics.raised'),
        data: trend.points.map((p) => p.count),
        borderColor: colorAt(0),
        backgroundColor: withAlpha(colorAt(0), 0.18),
        fill: true,
        tension: 0.3,
      },
      {
        label: t('repairrequests.analytics.converted'),
        data: trend.points.map((p) => p.converted),
        borderColor: colorAt(1),
        backgroundColor: withAlpha(colorAt(1), 0.18),
        fill: true,
        tension: 0.3,
      },
    ],
  }), [trend, t])

  const cardTrendData = useMemo(() => ({
    labels: cardTrend.points.map((p) => p.month),
    datasets: [{
      label: t('repairrequests.cards.trendDataset'),
      data: cardTrend.points.map((p) => p.count),
      borderColor: colorAt(2),
      backgroundColor: withAlpha(colorAt(2), 0.18),
      fill: true,
      tension: 0.3,
    }],
  }), [cardTrend, t])

  const legendOpts = {
    plugins: {
      legend: {
        display: true, position: 'bottom',
        labels: { color: 'var(--text-secondary)', boxWidth: 12 },
      },
    },
  }

  // ── render helpers ────────────────────────────────────────────────────────
  const notProvisioned = queue && !queue.ok

  const filterPanel = (
    // Deliberately NOT `clip`: every control in here is a native <select> or a
    // date input, and overflow:hidden on the surface is the clipping bug Card
    // exists to end.
    <Card pad="tight">
      <div className="grid gap-[var(--space-3)] md:grid-cols-2 lg:grid-cols-4">
        <label className="block">
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.search')}</span>
          <div className="relative mt-1">
            <Search className="w-4 h-4 absolute left-2.5 top-2.5" style={{ color: 'var(--text-dim)' }} />
            <input
              value={filters.search}
              onChange={(e) => setFilter('search', e.target.value)}
              placeholder={t('repairrequests.filters.searchPlaceholder')}
              className={`${inputCls} pl-8`}
            />
          </div>
        </label>
        {tab === 'requests' && (
          <label className="block">
            <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.status')}</span>
            <select value={filters.status} onChange={(e) => setFilter('status', e.target.value)} className={`${inputCls} mt-1`}>
              <option value="">{t('repairrequests.filters.anyStatus')}</option>
              {RFR_STATUSES.map((s) => (
                <option key={s} value={s}>{t(`repairrequests.status.${s}`)}</option>
              ))}
            </select>
          </label>
        )}
        <label className="block">
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.priority')}</span>
          <select value={filters.priority} onChange={(e) => setFilter('priority', e.target.value)} className={`${inputCls} mt-1`}>
            <option value="">{t('repairrequests.filters.anyPriority')}</option>
            {RFR_PRIORITIES.map((p) => <option key={p} value={p}>{priorityLabel(p, t)}</option>)}
          </select>
        </label>
        <label className="block">
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.site')}</span>
          <select value={filters.site} onChange={(e) => setFilter('site', e.target.value)} className={`${inputCls} mt-1`}>
            <option value="">{t('repairrequests.filters.allSites')}</option>
            {siteOptions.map((s) => <option key={s} value={s}>{s}</option>)}
          </select>
        </label>
        {tab === 'requests' && (
          <label className="block">
            <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.fault')}</span>
            <select value={filters.faultCategory} onChange={(e) => setFilter('faultCategory', e.target.value)} className={`${inputCls} mt-1`}>
              <option value="">{t('repairrequests.filters.anyFault')}</option>
              {RFR_FAULT_CATEGORIES.map((c) => <option key={c} value={c}>{faultLabel(c, t)}</option>)}
            </select>
          </label>
        )}
        <label className="block">
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.filters.assetCode')}</span>
          <input value={filters.assetNo} onChange={(e) => setFilter('assetNo', e.target.value)} placeholder="TM514" className={`${inputCls} mt-1`} />
        </label>
      </div>
      <div className="flex items-center justify-between mt-3">
        <p className="text-[11px]" style={{ color: 'var(--text-dim)' }}>
          {tab === 'jobcards'
            ? t('repairrequests.filters.showingCards', { shown: filteredCards.length, total: cardViews.length })
            : t('repairrequests.filters.showingRequests', { shown: filteredQueue.length, total: queueRows.length })}
        </p>
        <button onClick={() => setFilters(EMPTY_RFR_FILTERS)} className="btn-secondary text-xs inline-flex items-center gap-1">
          <X className="w-3 h-3" /> {t('repairrequests.common.clearFilters')}
        </button>
      </div>
    </Card>
  )

  return (
    <div className="space-y-6">
      <PageHeader
        title={t('repairrequests.header.title')}
        subtitle={t('repairrequests.header.subtitle')}
        icon={ClipboardList}
        actions={(
          <div className="flex flex-wrap items-center gap-2">
            <button onClick={refreshAll} className="btn-secondary text-sm inline-flex items-center gap-1.5">
              <RefreshCw className="w-4 h-4" /> {t('repairrequests.header.refresh')}
            </button>
            {tab !== 'analytics' && (
              <button onClick={() => setShowFilters((s) => !s)} aria-expanded={showFilters} className="btn-secondary text-sm inline-flex items-center gap-1.5">
                <Filter className="w-4 h-4" />
                {activeFilterCount ? t('repairrequests.header.filtersCount', { count: activeFilterCount }) : t('repairrequests.header.filters')}
              </button>
            )}
            <ActionMenu
              label={t('common.export')}
              icon={Download}
              disabled={exportDisabled}
              items={[
                { label: t('repairrequests.header.excel'), icon: Download, onClick: () => exportForTab('excel') },
                { label: t('repairrequests.header.pdf'), icon: FileText, onClick: () => exportForTab('pdf') },
              ]}
            />
            {canWrite && !notProvisioned && (
              <button onClick={openForm} className="btn-primary text-sm inline-flex items-center gap-1.5">
                <Plus className="w-4 h-4" /> {t('repairrequests.header.raise')}
              </button>
            )}
          </div>
        )}
      />

      {actionErrorAt('page')}

      {/* Tabs */}
      {exportError && (
        <p role="alert" className={`text-sm rounded-lg px-3 py-2 ${TONE.danger.cls}`}
          style={{ background: TONE.danger.bg, border: `1px solid ${TONE.danger.border}` }}>
          {exportError}
        </p>
      )}

      <div className="flex flex-wrap gap-2" role="tablist" aria-label={t('repairrequests.tabs.aria')}>
        {TABS.map((tb) => {
          const Icon = tb.icon
          const on = tab === tb.key
          return (
            <button
              key={tb.key}
              type="button"
              role="tab"
              aria-selected={on}
              onClick={() => setTab(tb.key)}
              className="min-h-[40px] px-3 py-2 rounded-lg text-sm inline-flex items-center gap-1.5 border transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-[var(--accent)]"
              style={{
                background: on ? 'var(--brand-subtle, rgba(22,163,74,0.12))' : 'transparent',
                borderColor: on ? 'var(--accent)' : 'var(--border-subtle, rgba(255,255,255,0.08))',
                color: on ? 'var(--text-primary)' : 'var(--text-secondary)',
              }}
            >
              <Icon className="w-4 h-4" /> {t(`repairrequests.tabs.${tb.key}`)}
            </button>
          )
        })}
      </div>

      {/* The period read from the server, shared by all three tabs. */}
      <div className="flex flex-wrap items-end gap-2" role="group" aria-label={t('repairrequests.period.label')}>
        {RFR_PERIODS.map((p) => {
          const on = period === p
          return (
            <button
              key={p}
              type="button"
              aria-pressed={on}
              onClick={() => setPeriod(p)}
              className="min-h-[36px] px-3 py-1.5 rounded-full text-sm border transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-[var(--accent)]"
              style={{
                background: on ? 'var(--brand-subtle, rgba(22,163,74,0.12))' : 'transparent',
                borderColor: on ? 'var(--accent)' : 'var(--border-subtle, rgba(255,255,255,0.08))',
                color: on ? 'var(--text-primary)' : 'var(--text-secondary)',
              }}
            >
              {t(`repairrequests.period.${p}`)}
            </button>
          )
        })}
        {period === 'custom' && (
          <>
            <label className="block">
              <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.period.from')}</span>
              <input type="date" value={custom.from} max={custom.to || undefined}
                onChange={(e) => setCustom((c) => ({ ...c, from: e.target.value }))}
                className={`${inputCls} mt-1`} />
            </label>
            <label className="block">
              <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.period.to')}</span>
              <input type="date" value={custom.to} min={custom.from || undefined}
                onChange={(e) => setCustom((c) => ({ ...c, to: e.target.value }))}
                className={`${inputCls} mt-1`} />
            </label>
          </>
        )}
        <span className="text-xs ms-auto" style={{ color: 'var(--text-dim)' }}>
          {/* Each date isolated (LRI..PDI) so it reads left to right inside Arabic. */}
          {t('repairrequests.period.window', { from: `\u2066${range.from}\u2069`, to: `\u2066${range.to}\u2069` })}
        </span>
      </div>

      {/* Card is `flex flex-col` and Tailwind emits .flex-col after .flex-row, so
          a `flex-row` class would silently lose. The direction goes in `style`,
          which Card spreads last - which is also why the tone colours below
          still override the surface and border Card sets inline. */}
      {notice && (
        <Card pad="tight" className="items-start justify-between gap-[var(--space-3)]"
          style={{ flexDirection: 'row', background: TONE.good.bg, borderColor: TONE.good.border }}>
          <p className={`text-sm ${TONE.good.cls}`}>{notice}</p>
          <button onClick={() => setNotice('')} className="btn-secondary text-xs">{t('repairrequests.common.dismiss')}</button>
        </Card>
      )}

      {showFilters && tab !== 'analytics' && filterPanel}

      {/* ── Tab 1: the live queue ─────────────────────────────────────────── */}
      {tab === 'requests' && (
        <>
          {queueError && (
            <Card pad="tight" className="items-start justify-between gap-[var(--space-3)]"
              style={{ flexDirection: 'row', background: TONE.danger.bg, borderColor: TONE.danger.border }}>
              <p className={`text-sm ${TONE.danger.cls}`}>{queueError}</p>
              <button onClick={loadQueue} className="btn-secondary text-xs">{t('repairrequests.common.retry')}</button>
            </Card>
          )}

          {queuePending ? (
            // `p-10` on a Card would be dead, so the extra breathing room moves
            // onto the content: 20px from the card plus 20px here reproduces it.
            <Card>
              <div className="text-center text-sm"
                style={{ color: 'var(--text-secondary)', paddingTop: 'var(--space-5)', paddingBottom: 'var(--space-5)' }}>
                {t('repairrequests.queue.loading')}
              </div>
            </Card>
          ) : notProvisioned ? (
            <EmptyState
              icon={ClipboardList}
              title={queue.reason === 'schema_mismatch'
                ? t('repairrequests.queue.schemaTitle')
                : t('repairrequests.queue.notSetUpTitle')}
              description={queue.reason === 'schema_mismatch'
                ? t('repairrequests.queue.schemaDetail')
                : t('repairrequests.queue.notSetUpDesc')}
              action={{ label: t('repairrequests.common.checkAgain'), onClick: loadQueue }}
            />
          ) : !queue ? (
            // The read failed: the error card above carries Retry. Never render
            // a failed read as an empty register of zeros.
            null
          ) : (
            <>
              {queue?.truncated && <CappedNotice t={t} />}

              <div className="grid gap-3 grid-cols-2 lg:grid-cols-3 xl:grid-cols-6">
                <Tile label={t('repairrequests.tiles.open')} value={summary.open} icon={Inbox}
                  sub={summary.assets ? t('repairrequests.tiles.distinctAssets', { count: summary.assets }) : null}
                  tone={summary.open ? 'text-orange-400' : undefined} />
                <Tile label={t('repairrequests.tiles.awaiting')} value={summary.awaitingAcknowledgement} icon={Clock}
                  active={filters.status === 'submitted'}
                  onClick={() => setFilter('status', filters.status === 'submitted' ? '' : 'submitted')} />
                <Tile label={t('repairrequests.tiles.pastTarget')} value={summary.overdue} icon={AlertTriangle}
                  tone={summary.overdue ? 'text-red-400' : undefined}
                  sub={t('repairrequests.tiles.targetsSub', { critical: RFR_TARGET_HOURS.Critical, high: RFR_TARGET_HOURS.High, medium: RFR_TARGET_HOURS.Medium, low: RFR_TARGET_HOURS.Low })} />
                <Tile label={t('repairrequests.tiles.converted')} value={summary.converted} icon={CheckCircle2}
                  sub={summary.conversionRate === null ? t('repairrequests.tiles.rateNotMeasurable') : t('repairrequests.tiles.rateOf', { rate: summary.conversionRate })}
                  active={filters.status === 'converted'}
                  onClick={() => setFilter('status', filters.status === 'converted' ? '' : 'converted')} />
                <Tile label={t('repairrequests.tiles.medianConvert')} value={hours(summary.medianHoursToConvert, t)} icon={ArrowRight}
                  sub={summary.convertMeasured
                    ? (summary.convertMeasured === 1
                      ? t('repairrequests.tiles.measuredOnOne')
                      : t('repairrequests.tiles.measuredOnMany', { count: summary.convertMeasured }))
                    : t('repairrequests.tiles.nothingConverted')} />
                <Tile label={t('repairrequests.tiles.medianAck')}
                  value={summary.acknowledgeMeasured ? hours(summary.medianHoursToAcknowledge, t) : t('repairrequests.common.notRecorded')}
                  icon={ListChecks}
                  sub={summary.acknowledgeMeasured
                    ? t('repairrequests.tiles.measuredOn', { count: summary.acknowledgeMeasured })
                    : t('repairrequests.tiles.noAck')} />
              </div>

              {findings.length > 0 && (
                <Card pad="tight">
                  <CardHeader title={t('repairrequests.queue.attentionTitle')} level={2} />
                  <div className="space-y-2">
                    {findings.map((f, i) => (
                      <div key={i} className={`rounded-lg px-3 py-2 text-sm ${TONE[f.tone]?.cls || ''}`}
                        style={{ background: TONE[f.tone]?.bg, border: `1px solid ${TONE[f.tone]?.border}` }}>
                        {f.text}
                      </div>
                    ))}
                  </div>
                </Card>
              )}

              {/* `pad="none"` lets the table sit flush. It does NOT take `clip`:
                  TablePagination carries a native <select>, and rule one of this
                  kit is that a card holding a dropdown never gets overflow:hidden. */}
              <Card pad="none">
                {!sortedQueue.length ? (
                  <EmptyState
                    icon={Inbox}
                    title={queueRows.length ? t('repairrequests.queue.emptyFilteredTitle') : t('repairrequests.queue.emptyTitle')}
                    description={queueRows.length
                      ? t('repairrequests.common.clearFilterHint')
                      : t('repairrequests.queue.emptyDesc')}
                    action={queueRows.length ? { label: t('repairrequests.common.clearFilters'), onClick: () => setFilters(EMPTY_RFR_FILTERS) } : null}
                  />
                ) : (
                  <EnterpriseTable
                    columns={queueColumns}
                    data={sortedQueue}
                    getRowId={(r) => String(r.id)}
                    enableColumnFilters={false}
                    enableGlobalFilter={false}
                    enableExport={false}
                    initialPageSize={RFR_PAGE_SIZE}
                    onRowClick={openRow}
                    emptyMessage={t('repairrequests.queue.tableEmpty')}
                  />
                )}
              </Card>
            </>
          )}
        </>
      )}

      {/* ── Tab 2: RFR references already on job cards ────────────────────── */}
      {tab === 'jobcards' && (
        <>
          {cardsError && (
            <Card pad="tight" className="items-start justify-between gap-[var(--space-3)]"
              style={{ flexDirection: 'row', background: TONE.danger.bg, borderColor: TONE.danger.border }}>
              <p className={`text-sm ${TONE.danger.cls}`}>{cardsError}</p>
              <button onClick={loadCards} className="btn-secondary text-xs">{t('repairrequests.common.retry')}</button>
            </Card>
          )}

          {cardsPending ? (
            <Card>
              <div className="text-center text-sm"
                style={{ color: 'var(--text-secondary)', paddingTop: 'var(--space-5)', paddingBottom: 'var(--space-5)' }}>
                {t('repairrequests.cards.loading')}
              </div>
            </Card>
          ) : !cards ? (
            // The read failed: the error card above carries Retry. Never show
            // a failed read as zero job cards.
            null
          ) : !cards.ok ? (
            <EmptyState
              icon={Wrench}
              title={t('repairrequests.cards.unreadableTitle')}
              description={t('repairrequests.cards.unreadableDesc')}
              action={{ label: t('repairrequests.common.checkAgain'), onClick: loadCards }}
            />
          ) : (
            <>
              {cards.truncated && <CappedNotice t={t} />}

              <div className="grid gap-3 grid-cols-2 lg:grid-cols-3 xl:grid-cols-5">
                <Tile label={t('repairrequests.cards.withRfr')} value={cardSummary.total} icon={Wrench}
                  sub={!showCoverage
                    ? null
                    : coverage?.pct === null || coverage?.pct === undefined
                      ? t('repairrequests.cards.coverageNotMeasurable')
                      : t('repairrequests.cards.pctOfAll', { pct: coverage.pct })} />
                <Tile label={t('repairrequests.cards.distinct')} value={cardSummary.distinctRfrNumbers} icon={Hash}
                  sub={cardSummary.duplicateRfrNumbers
                    ? t('repairrequests.cards.reused', { count: cardSummary.duplicateRfrNumbers })
                    : t('repairrequests.cards.unique')}
                  tone={cardSummary.duplicateRfrNumbers ? 'text-orange-400' : undefined} />
                <Tile label={t('repairrequests.cards.people')} value={cardSummary.distinctRaisers} icon={User}
                  sub={cardSummary.raisedByCoveragePct === null
                    ? t('repairrequests.cards.coverageNotMeasurable')
                    : t('repairrequests.cards.recordedOn', { pct: cardSummary.raisedByCoveragePct })} />
                <Tile label={t('repairrequests.cards.sites')} value={cardSummary.sites} icon={ClipboardList} />
                <Tile label={t('repairrequests.cards.readable')} value={cardSummary.parseableRfrNumbers} icon={ListChecks}
                  sub={cardSummary.unparseableRfrNumbers
                    ? t('repairrequests.cards.unparseable', { count: cardSummary.unparseableRfrNumbers })
                    : t('repairrequests.cards.allMatch')} />
              </div>

              {/* No `clip` on any chart card: a tooltip that overflows its well
                  must not be cut off. */}
              <Card pad="tight">
                <CardHeader title={t('repairrequests.cards.trendTitle')} level={2} />
                {cardTrend.points.some((p) => p.count) ? (
                  <div className="h-56"><Line data={cardTrendData} options={chartOpts(legendOpts)} /></div>
                ) : (
                  <p className="text-sm" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.common.nothingToChart')}</p>
                )}
                {cardTrend.anchor && (
                  <p className="text-[11px] mt-2" style={{ color: 'var(--text-dim)' }}>
                    {cardTrend.anchoredToData
                      ? t('repairrequests.cards.twelveMonthsData', { month: cardTrend.anchor })
                      : t('repairrequests.cards.twelveMonths', { month: cardTrend.anchor })}
                  </p>
                )}
              </Card>

              <Card pad="none">
                {!filteredCards.length ? (
                  <EmptyState
                    icon={Wrench}
                    title={cardViews.length ? t('repairrequests.cards.emptyFilteredTitle') : t('repairrequests.cards.emptyTitle')}
                    description={cardViews.length
                      ? t('repairrequests.common.clearFilterHint')
                      : t('repairrequests.cards.emptyDesc')}
                    action={cardViews.length ? { label: t('repairrequests.common.clearFilters'), onClick: () => setFilters(EMPTY_RFR_FILTERS) } : null}
                  />
                ) : (
                  <EnterpriseTable
                    columns={cardColumns}
                    data={filteredCards}
                    getRowId={(r) => String(r.id)}
                    enableColumnFilters={false}
                    enableGlobalFilter={false}
                    enableExport={false}
                    initialPageSize={RFR_PAGE_SIZE}
                    emptyMessage={t('repairrequests.cards.tableEmpty')}
                  />
                )}
              </Card>

              <Card pad="tight">
                <CardHeader title={t('repairrequests.cards.sourcesTitle')} level={2} />
                {bySiteCards.length ? (
                  <div className="space-y-1.5">
                    {bySiteCards.map((g, i) => {
                      const max = bySiteCards[0].count || 1
                      return (
                        <div key={g.label} className="flex items-center gap-3">
                          <span className="text-xs w-40 truncate" style={{ color: 'var(--text-secondary)' }}>{g.label}</span>
                          <div className="flex-1 h-2 rounded-full overflow-hidden" style={{ background: 'var(--panel-2, rgba(255,255,255,0.06))' }}>
                            <div className="h-full rounded-full" style={{ width: `${(g.count / max) * 100}%`, background: colorAt(i) }} />
                          </div>
                          <span className="text-xs w-14 text-right" style={{ color: 'var(--text-primary)' }}>{g.count}</span>
                        </div>
                      )
                    })}
                  </div>
                ) : (
                  <p className="text-sm" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.common.nothingToShow')}</p>
                )}
              </Card>
            </>
          )}
        </>
      )}

      {/* ── Tab 3: analytics ──────────────────────────────────────────────── */}
      {tab === 'analytics' && (
        <>
          {queueError && (
            <Card pad="tight" className="items-start justify-between gap-[var(--space-3)]"
              style={{ flexDirection: 'row', background: TONE.danger.bg, borderColor: TONE.danger.border }}>
              <p className={`text-sm ${TONE.danger.cls}`}>{queueError}</p>
              <button onClick={loadQueue} className="btn-secondary text-xs">{t('repairrequests.common.retry')}</button>
            </Card>
          )}
          {!queuePending && queue?.truncated && <CappedNotice t={t} />}
          {queuePending ? (
            <Card>
              <div className="text-center text-sm"
                style={{ color: 'var(--text-secondary)', paddingTop: 'var(--space-5)', paddingBottom: 'var(--space-5)' }}>
                {t('repairrequests.queue.loading')}
              </div>
            </Card>
          ) : !queue ? (
            null
          ) : notProvisioned ? (
            <EmptyState
              icon={TrendingUp}
              title={t('repairrequests.analytics.notProvisionedTitle')}
              description={t('repairrequests.analytics.notProvisionedDesc')}
            />
          ) : !filteredQueue.length ? (
            <EmptyState
              icon={TrendingUp}
              title={t('repairrequests.analytics.emptyTitle')}
              description={t('repairrequests.analytics.emptyDesc')}
            />
          ) : (
            <>
              {/* No `clip` on any of these: a chart tooltip that overflows its
                  well must not be cut off. */}
              <div className="grid gap-[var(--gap-grid)] lg:grid-cols-2">
                <Card pad="tight">
                  <CardHeader
                    title={t('repairrequests.analytics.funnelTitle')}
                    level={2}
                    description={t('repairrequests.analytics.funnelDesc')}
                  />
                  <div className="h-64"><Bar data={funnelData} options={chartOpts({ indexAxis: 'y' })} /></div>
                  <div className="mt-3 space-y-1">
                    {funnel.map((s) => (
                      <div key={s.key} className="flex items-center justify-between text-xs">
                        <span style={{ color: 'var(--text-secondary)' }}>{t(`repairrequests.funnel.${s.key}`)}</span>
                        <span style={{ color: 'var(--text-primary)' }}>
                          {s.count}
                          {s.pct === null ? '' : ` (${s.pct}%)`}
                        </span>
                      </div>
                    ))}
                  </div>
                </Card>

                <Card pad="tight">
                  <CardHeader
                    title={t('repairrequests.analytics.bandsTitle')}
                    level={2}
                    description={convertBands.unconverted
                      ? (convertBands.unconverted === 1
                        ? t('repairrequests.analytics.bandsUnconvertedOne')
                        : t('repairrequests.analytics.bandsUnconvertedMany', { count: convertBands.unconverted }))
                      : t('repairrequests.analytics.bandsAllConverted')}
                  />
                  <div className="h-64"><Bar data={bandData} options={chartOpts()} /></div>
                </Card>

                <Card pad="tight">
                  <CardHeader title={t('repairrequests.analytics.faultTitle')} level={2} />
                  {byFault.length ? (
                    <div className="h-64"><Doughnut data={faultData} options={chartOpts(legendOpts)} /></div>
                  ) : (
                    <p className="text-sm" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.common.nothingToChart')}</p>
                  )}
                </Card>

                <Card pad="tight">
                  <CardHeader title={t('repairrequests.analytics.siteTitle')} level={2} />
                  {bySiteQueue.length ? (
                    <div className="h-64"><Bar data={siteData} options={chartOpts()} /></div>
                  ) : (
                    <p className="text-sm" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.common.nothingToChart')}</p>
                  )}
                </Card>
              </div>

              <Card pad="tight">
                <CardHeader title={t('repairrequests.analytics.trendTitle')} level={2} />
                <div className="h-64"><Line data={trendData} options={chartOpts(legendOpts)} /></div>
                {trend.anchor && (
                  <p className="text-[11px] mt-2" style={{ color: 'var(--text-dim)' }}>
                    {trend.anchoredToData
                      ? t('repairrequests.analytics.twelveMonthsData', { month: trend.anchor })
                      : t('repairrequests.analytics.twelveMonths', { month: trend.anchor })}
                  </p>
                )}
              </Card>
            </>
          )}
        </>
      )}

      {/* ── Drawer: one request ───────────────────────────────────────────────
          SideDrawer is the full-height rail Modal could not be: it keeps the
          right-hand layout this page always had and adds the focus trap,
          Escape, focus return and busy lock that were missing. The three
          dialogs below are Modals opened on TOP of it; the shared dialog
          stack makes only the topmost one answer Escape and Tab. */}
      <SideDrawer
        open={!!open}
        onClose={() => setOpen(null)}
        size="lg"
        busy={busy}
        closeLabel={t('repairrequests.drawer.close')}
        title={open ? (open.rfr_no || t('repairrequests.drawer.fallbackTitle')) : null}
        subtitle={open ? (
          <span className="flex items-center gap-2 mt-1">
            <StatusPill status={open.status} />
            <PriorityPill priority={open.priority} />
          </span>
        ) : null}
        bodyClassName="space-y-4"
      >
        {open && (
          <>
            <div className="grid grid-cols-2 gap-3 text-sm">
              {[
                [t('repairrequests.cols.asset'), open.asset_no],
                [t('repairrequests.drawer.plate'), open.plate_no],
                [t('repairrequests.drawer.description'), open.asset_description],
                [t('repairrequests.cols.site'), open.site],
                [t('repairrequests.cols.fault'), open.fault_category ? faultLabel(open.fault_category, t) : null],
                [t('repairrequests.cols.raisedBy'), open.reported_by_name],
                [t('repairrequests.cols.raisedOn'), dayKey(open.reported_at)],
                [t('repairrequests.cols.waiting'), hours(rfrAgeHours(open, now), t)],
                [t('repairrequests.drawer.odometer'), open.odometer],
                [t('repairrequests.drawer.hourMeter'), open.engine_hours],
                [t('repairrequests.drawer.timeToJobCard'), hours(hoursToConvert(open), t)],
              ].map(([label, value]) => (
                <div key={label}>
                  <div className="text-[11px]" style={{ color: 'var(--text-dim)' }}>{label}</div>
                  <div style={{ color: 'var(--text-primary)' }}>
                    {value === null || value === undefined || value === '' ? t('repairrequests.common.notRecorded') : String(value)}
                  </div>
                </div>
              ))}
            </div>

            <div>
              <div className="text-[11px] mb-1" style={{ color: 'var(--text-dim)' }}>{t('repairrequests.drawer.reportedFault')}</div>
              <p className="text-sm whitespace-pre-wrap" style={{ color: 'var(--text-secondary)' }}>
                {open.description || t('repairrequests.common.notRecorded')}
              </p>
            </div>

            {open.rejected_reason && (
              <div className={`rounded-lg px-3 py-2 text-sm ${TONE.danger.cls}`}
                style={{ background: TONE.danger.bg, border: `1px solid ${TONE.danger.border}` }}>
                {t('repairrequests.drawer.rejected', { reason: open.rejected_reason })}
              </div>
            )}

            {open.work_order_no && (
              <div className={`rounded-lg px-3 py-2 text-sm flex items-center gap-2 ${TONE.good.cls}`}
                style={{ background: TONE.good.bg, border: `1px solid ${TONE.good.border}` }}>
                <Link2 className="w-4 h-4" />
                {t('repairrequests.drawer.convertedTo', { jc: open.work_order_no })}
              </div>
            )}

            {Array.isArray(open.photos) && open.photos.length > 0 && (
              <div>
                <div className="text-[11px] mb-1 flex items-center gap-1" style={{ color: 'var(--text-dim)' }}>
                  <Camera className="w-3 h-3" /> {t('repairrequests.drawer.photos')}
                </div>
                <div className="grid grid-cols-3 gap-2">
                  {open.photos.map((p, i) => {
                    const src = safeImageSrc(typeof p === 'string' ? p : p?.url || p?.uri)
                    if (!src) return null
                    return (
                      <img key={i} src={src} alt={t('repairrequests.drawer.photoAlt', { n: i + 1 })}
                        className="w-full h-24 object-cover rounded-lg border"
                        style={{ borderColor: 'var(--border-subtle, rgba(255,255,255,0.08))' }} />
                    )
                  })}
                </div>
              </div>
            )}

            {actionErrorAt('drawer')}

            {canWrite && (
              <div className="flex flex-wrap gap-2 pt-2">
                {nextRfrStatuses(open.status).includes('acknowledged') && (
                  <button disabled={busy} onClick={() => move(open, 'acknowledged')}
                    className="btn-secondary text-sm inline-flex items-center gap-1.5">
                    <CheckCircle2 className="w-4 h-4" /> {t('repairrequests.drawer.acknowledge')}
                  </button>
                )}
                {nextRfrStatuses(open.status).includes('converted') && (
                  <button disabled={busy}
                    onClick={() => startConvert(open)}
                    className="btn-primary text-sm inline-flex items-center gap-1.5">
                    <ArrowRight className="w-4 h-4" /> {t('repairrequests.drawer.convert')}
                  </button>
                )}
                {nextRfrStatuses(open.status).includes('rejected') && (
                  <button disabled={busy} onClick={() => startReject(open)}
                    className="btn-secondary text-sm inline-flex items-center gap-1.5">
                    <XCircle className="w-4 h-4" /> {t('repairrequests.drawer.reject')}
                  </button>
                )}
                {nextRfrStatuses(open.status).includes('cancelled') && (
                  <button disabled={busy} onClick={() => move(open, 'cancelled')}
                    className="btn-secondary text-sm inline-flex items-center gap-1.5">
                    <Ban className="w-4 h-4" /> {t('repairrequests.drawer.cancelRequest')}
                  </button>
                )}
                {!nextRfrStatuses(open.status).length && (
                  <p className="text-xs" style={{ color: 'var(--text-dim)' }}>
                    {t('repairrequests.drawer.closed')}
                  </p>
                )}
              </div>
            )}
          </>
        )}
      </SideDrawer>

      {/* ── Reject, with a reason ─────────────────────────────────────────────
          Modal owns the backdrop, Escape, the focus trap, the scroll lock and
          the height cap, so the hand-rolled backdrop click, the stopPropagation
          guard and the fixed panel are all gone. */}
      <Modal
        open={!!rejecting}
        onClose={closeReject}
        size="sm"
        title={t('repairrequests.reject.title')}
        subtitle={t('repairrequests.reject.subtitle')}
        footer={(
          <>
            <button className="btn-secondary text-sm" onClick={closeReject}>{t('repairrequests.common.cancel')}</button>
            <button className="btn-primary text-sm" disabled={busy || !rejecting?.reason?.trim()}
              onClick={() => move(rejecting.row, 'rejected', rejecting.reason.trim())}>
              {t('repairrequests.reject.submit')}
            </button>
          </>
        )}
      >
        {actionErrorAt('reject')}
        <textarea rows={3} className={inputCls} value={rejecting?.reason || ''}
          placeholder={t('repairrequests.reject.placeholder')}
          onChange={(e) => setRejecting((r) => ({ ...r, reason: e.target.value }))} />
      </Modal>

      {/* ── Convert to a job card ─────────────────────────────────────────── */}
      <Modal
        open={!!converting}
        onClose={closeConvert}
        size="sm"
        title={t('repairrequests.convert.title')}
        subtitle={t('repairrequests.convert.subtitle')}
        footer={(
          <>
            <button className="btn-secondary text-sm" onClick={closeConvert}>{t('repairrequests.common.cancel')}</button>
            <button className="btn-primary text-sm" disabled={busy} onClick={doConvert}>{t('repairrequests.convert.submit')}</button>
          </>
        )}
      >
        <label className="block">
          <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.convert.label')}</span>
          <input className={`${inputCls} mt-1`} value={converting?.workOrderNo || ''}
            placeholder={t('repairrequests.convert.placeholder')}
            onChange={(e) => setConverting((c) => ({ ...c, workOrderNo: e.target.value }))} />
        </label>
        {formError && <p role="alert" className={`text-sm mt-3 ${TONE.danger.cls}`}>{formError}</p>}
        {actionErrorAt('convert')}
      </Modal>

      {/* ── Raise a request ───────────────────────────────────────────────────
          Mounted conditionally rather than driven by `open`, because every field
          below reads `form.x` and Modal's props are built by this component
          before Modal can check `open`. The submit button stays INSIDE the form
          rather than moving to Modal's footer: out there it would need a
          `form="..."` association to keep submitting, which is a behaviour
          change, not a layout one. */}
      {form && (
        <Modal open onClose={closeForm} size="md" title={t('repairrequests.form.title')}>
          <form onSubmit={submitForm} className="space-y-3">
            {actionErrorAt('form')}
            <div className="grid gap-[var(--space-3)] md:grid-cols-2">
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.rfrNo')}</span>
                <input className={`${inputCls} mt-1`} value={form.rfr_no}
                  placeholder={t('repairrequests.form.rfrPlaceholder')}
                  onChange={(e) => setForm((f) => ({ ...f, rfr_no: e.target.value }))} />
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.assetCode')}</span>
                <input className={`${inputCls} mt-1`} value={form.asset_no} required placeholder="TM514"
                  onChange={(e) => setForm((f) => ({ ...f, asset_no: e.target.value }))} />
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.plate')}</span>
                <input className={`${inputCls} mt-1`} value={form.plate_no}
                  onChange={(e) => setForm((f) => ({ ...f, plate_no: e.target.value }))} />
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.site')}</span>
                <input className={`${inputCls} mt-1`} value={form.site} list="rfr-site-options"
                  onChange={(e) => setForm((f) => ({ ...f, site: e.target.value }))} />
                <datalist id="rfr-site-options">
                  {siteOptions.map((s) => <option key={s} value={s} />)}
                </datalist>
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.fault')}</span>
                <select className={`${inputCls} mt-1`} value={form.fault_category}
                  onChange={(e) => setForm((f) => ({ ...f, fault_category: e.target.value }))}>
                  <option value="">{t('repairrequests.form.notCategorised')}</option>
                  {RFR_FAULT_CATEGORIES.map((c) => <option key={c} value={c}>{faultLabel(c, t)}</option>)}
                </select>
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.priority')}</span>
                <select className={`${inputCls} mt-1`} value={form.priority}
                  onChange={(e) => setForm((f) => ({ ...f, priority: e.target.value }))}>
                  {RFR_PRIORITIES.map((p) => <option key={p} value={p}>{priorityLabel(p, t)}</option>)}
                </select>
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.odometer')}</span>
                <NumberInput type="number" className={`${inputCls} mt-1`} value={form.odometer}
                  onChange={(e) => setForm((f) => ({ ...f, odometer: e.target.value }))} />
              </label>
              <label className="block">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.hourMeter')}</span>
                <NumberInput decimal type="number" className={`${inputCls} mt-1`} value={form.engine_hours}
                  onChange={(e) => setForm((f) => ({ ...f, engine_hours: e.target.value }))} />
              </label>
              <label className="block md:col-span-2">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.raisedBy')}</span>
                <input className={`${inputCls} mt-1`} value={form.reported_by_name}
                  onChange={(e) => setForm((f) => ({ ...f, reported_by_name: e.target.value }))} />
              </label>
              <label className="block md:col-span-2">
                <span className="text-xs" style={{ color: 'var(--text-secondary)' }}>{t('repairrequests.form.whatIsWrong')}</span>
                <textarea rows={3} className={`${inputCls} mt-1`} value={form.description} required
                  placeholder={t('repairrequests.form.descPlaceholder')}
                  onChange={(e) => setForm((f) => ({ ...f, description: e.target.value }))} />
              </label>
            </div>
            {formError && <p className={`text-sm ${TONE.danger.cls}`}>{formError}</p>}
            <div className="flex justify-end gap-2">
              <button type="button" className="btn-secondary text-sm" onClick={closeForm}>{t('repairrequests.common.cancel')}</button>
              <button type="submit" className="btn-primary text-sm" disabled={busy}>{t('repairrequests.form.submit')}</button>
            </div>
          </form>
        </Modal>
      )}
    </div>
  )
}
