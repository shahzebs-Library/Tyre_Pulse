/**
 * BoardOverview (route /board-overview) - the single management report.
 *
 * ONE colourful, trend-led report that consolidates every module: headline
 * KPIs first, then 12-month TRENDS, then breakdown CHARTS, then honest
 * RECOMMENDATIONS. Each section has an on/off toggle (persisted). All numbers
 * come from the shared engines (kpiEngine, claimsAnalytics) via boardOverview.js
 * - nothing is fabricated; an empty module renders an honest "N/A" / empty state.
 * Colours use the single shared palette (reportColors) so it reads as one system.
 *
 * REPORTING SCOPE (not the working context). A board report legitimately spans
 * countries, so this page reports on the set of countries chosen in the
 * ReportingScopeBar rather than on the one operational country in the top bar.
 * `activeCountry` is deliberately NOT read here, and nothing on this page writes
 * the working context: a cross-country report must not re-point the operational
 * selection of every other screen.
 *
 * The scope drives the QUERIES, not just the display. Every read is passed the
 * resolved country list (`countries`), which the service layer turns into ONE
 * bounded `country in (...)` read per table - not one read per country, which
 * would multiply each read's row ceiling behind the page's back. The countries
 * come from `scopeRequestCountries`, which drops anything the profile may not
 * aggregate over, so the scope can never widen access. A scope that resolves to
 * nothing issues ZERO requests and says so; it never falls back to "All".
 *
 * CURRENCY IS THE HARD RULE. KSA=SAR, UAE=AED, Egypt=EGP, and this page never
 * adds them - a blended SAR+AED+EGP total was a real shipped defect here. When
 * the scope spans one currency every money figure reads exactly as it always
 * did. When it spans more, every money figure is reported PER COUNTRY (tiles,
 * trend series, cost panel, PDF) and a scalar that cannot be split reads "N/A"
 * with the reason. Counts, rates and percentages carry no currency, so those
 * still aggregate across the whole scope. The split lives in the pure
 * `src/lib/boardScope.js` engine.
 */
import { useState, useEffect, useMemo, useCallback, useRef } from 'react'
import useLatestRequest from '../lib/useLatestRequest'
import {
  Chart as ChartJS, CategoryScale, LinearScale, BarElement, LineElement,
  PointElement, ArcElement, Filler, Title, Tooltip, Legend,
} from 'chart.js'
import { Bar, Line, Doughnut } from 'react-chartjs-2'
import {
  LayoutDashboard, TrendingUp, PieChart, Lightbulb, Download, RefreshCw, Eye, EyeOff, Wallet, BarChart3,
  Gauge, Clock, Layers, AlertTriangle, FileSpreadsheet,
} from 'lucide-react'
import PageHeader from '../components/ui/PageHeader'
import Card, { CardHeader } from '../components/ui/Card'
import EnterpriseTable from '../components/ui/EnterpriseTable'
import DateField from '../components/ui/DateField'
import ReportingScopeBar from '../components/shell/ReportingScopeBar'
import YearlyTrendPanel from '../components/expense/YearlyTrendPanel'
import { useSettings } from '../contexts/SettingsContext'
import { useLanguage } from '../contexts/LanguageContext'
import { formatCurrency } from '../lib/formatters'
import { fetchAllPages } from '../lib/fetchAll'
import {
  listKpiTyreRecords, listKpiInspections, listKpiCorrectiveActions, listKpiFleet,
} from '../lib/api/engineeringKpi'
import { listAllAccidentsForPage } from '../lib/api/accidents'
import { listWorkOrdersForPage } from '../lib/api/workOrders'
import { listStockRecords } from '../lib/api/stock'
import {
  buildBoardKpis, buildTrends, buildBreakdowns, buildBoardRecommendations,
} from '../lib/boardOverview'
import { COST_MODES, pickCost, pickMonthly, splitTotals, costModeLabel } from '../lib/costSources'
import { loadGovernedCostSplit } from '../lib/api/governedCost'
import CostValue from '../components/cost/CostValue'
import { getFleetCpk } from '../lib/api/fleetCpk'
import {
  fmtCpkValue, fmtDistance, fmtCoverage, unitSuffix, sortByTypeWorstFirst, fleetTiles, tileCells, tileBasis,
} from '../lib/fleetCpkView'
import { scopeLabel } from '../lib/reportingScope'
import { scopeRequestCountries, scopeQueryKey } from '../lib/reportingScopeQuery'
import {
  scopeCurrency, isMixedCurrencyScope, currencyScopeNote, scopeCurrencies, splitRowsByCountry,
  perCountryMoney, perCountryMonthlySeries, mergeCostSplits, mergeFleetCpk,
  formatPerCountryMoney,
} from '../lib/boardScope'
import { stylize, ACCENTS } from '../lib/reportColors'
import { reportFileName, reportDateLabel, exportToExcel } from '../lib/exportUtils'
import {
  SECTION_DEFAULTS, mergeSections, visibleSectionCount, applyBoardDateRange, cpkTypeRows, tileExportRows,
} from '../lib/boardOverviewAnalytics'
import EmailPdfButton from '../components/EmailPdfButton'
import PresentationStudio from '../components/present/PresentationStudio'
import StudioBoundary from '../components/present/StudioBoundary'
import { toUserMessage } from '../lib/safeError'

ChartJS.register(
  CategoryScale, LinearScale, BarElement, LineElement, PointElement,
  ArcElement, Filler, Title, Tooltip, Legend,
)

// Hard row ceilings for the bounded client reads behind the board KPIs/charts.
// The event tables (tyre_records / inspections / corrective_actions) can grow to
// millions of rows, so the reads that feed the client-side engines are capped and
// a truncated read is surfaced as an honest "capped view" note. The fleet register
// read uses a tighter ceiling.
const ROW_CAP = 50000
const FLEET_CAP = 20000

const LS_KEY = 'boardOverview.sections.v1'
const SECTIONS = [
  ['kpis', 'KPIs', LayoutDashboard],
  ['trends', 'Trends', TrendingUp],
  ['yearlyTrend', 'Yearly Expense', TrendingUp],
  ['charts', 'Charts', PieChart],
  ['costSplit', 'Tyres vs Maintenance', Wallet],
  ['fleetCpk', 'Fleet CPK', Gauge],
  ['builder', 'Chart Builder', BarChart3],
  ['recommendations', 'Recommendations', Lightbulb],
]

/** 'YYYY-MM' -> 'Mon YY' month label (passthrough for non date keys). */
const monthLabel = (key) => {
  const s = String(key || '')
  if (!/^\d{4}-\d{2}/.test(s)) return s
  const [y, m] = s.split('-')
  const d = new Date(Number(y), Number(m) - 1, 1)
  return d.toLocaleDateString('en', { month: 'short', year: '2-digit' })
}

const num = (v) => (v == null || !Number.isFinite(Number(v)) ? 'N/A' : Number(v).toLocaleString('en-US'))
// Takes the ACTIVE currency: the fleet spans countries with different currencies
// (KSA SAR, UAE AED, Egypt EGP), so omitting it silently labelled every figure SAR.
const money = (v, currency) => (
  v == null || !Number.isFinite(Number(v)) ? 'N/A' : formatCurrency(Number(v), currency)
)
const pct = (v) => (v == null || !Number.isFinite(Number(v)) ? 'N/A' : `${Number(v)}%`)

const chartBase = (legend = false) => ({
  responsive: true,
  maintainAspectRatio: false,
  layout: { padding: { top: 8 } },
  plugins: {
    legend: { display: legend, labels: { color: 'var(--text-secondary)', boxWidth: 12, font: { size: 11 } } },
    tooltip: { backgroundColor: 'var(--panel-2)', titleColor: 'var(--panel-ink)', bodyColor: 'var(--text-secondary)', borderColor: 'var(--hairline)', borderWidth: 1 },
  },
  scales: {
    x: { ticks: { color: 'var(--text-muted)', font: { size: 10 } }, grid: { color: 'rgba(148,163,184,0.12)' } },
    y: { ticks: { color: 'var(--text-muted)', font: { size: 10 } }, grid: { color: 'rgba(148,163,184,0.12)' }, beginAtZero: true },
  },
})
const DOUGHNUT_OPTS = {
  responsive: true, maintainAspectRatio: false, cutout: '58%',
  plugins: { legend: { position: 'right', labels: { color: 'var(--text-secondary)', boxWidth: 12, font: { size: 11 } } } },
}

/** Colourful KPI tile. */
function Kpi({ label, value, accent = ACCENTS.primary, sub }) {
  return (
    // The coloured top edge is passed through `style`, which Card spreads LAST -
    // so it wins over the primitive's own borderTop. Card's boolean `accent`
    // prop is a different thing from this colour prop and is deliberately unused.
    <Card style={{ borderTop: `3px solid ${accent}` }}>
      <p className="text-2xl font-bold" style={{ color: accent }}>{value}</p>
      <p className="text-xs text-[var(--text-muted)] mt-1">{label}</p>
      {sub ? <p className="text-[11px] text-[var(--text-dim)] mt-0.5">{sub}</p> : null}
    </Card>
  )
}

function ChartCard({ title, children, refCb }) {
  return (
    <Card>
      <CardHeader title={title} />
      {/* The ref MUST stay on this inner div: the PDF export reads
          chartRefs.current[key].querySelector('canvas'), and the 240px height is
          what makes maintainAspectRatio:false render at all. CardBody forwards
          no ref, so it is deliberately not used here. */}
      <div style={{ height: 240 }} ref={refCb}>{children}</div>
    </Card>
  )
}

/**
 * A money figure under the reporting scope.
 *
 * One currency in scope: exactly the single figure this page always rendered.
 * More than one: one line per country in its own currency, because that IS the
 * answer - there is no single number to show. Never a blend, and 'N/A' when
 * nothing in scope reported a usable figure (which is a different statement from
 * a country reporting zero).
 */
function ScopeMoney({ mixed, value, currency, entries, pick }) {
  if (!mixed) return <>{value == null || !Number.isFinite(Number(value)) ? 'N/A' : formatCurrency(Number(value), currency)}</>
  const rows = perCountryMoney(entries, pick).filter((r) => r.value != null)
  if (!rows.length) return <>N/A</>
  return (
    <span style={{ display: 'inline-flex', flexDirection: 'column', gap: 2 }}>
      {rows.map((r) => (
        <span key={r.country} style={{ whiteSpace: 'nowrap', fontSize: '0.62em', lineHeight: 1.35 }}>
          <span style={{ opacity: 0.65, marginRight: 6 }}>{r.country}</span>
          {formatCurrency(r.value, r.currency)}
        </span>
      ))}
    </span>
  )
}

export default function BoardOverview() {
  // REPORTING SCOPE, not the working context: this report aggregates the set of
  // countries the reader picked. `activeCountry` / `activeCurrency` are
  // deliberately NOT read - the currency of this report follows its scope.
  const { appSettings, reportingScope, allowedScopeCountries } = useSettings()
  const { t } = useLanguage()
  const SECTION_LABEL = {
    kpis: t('boardoverview.sections.kpis'), trends: t('boardoverview.sections.trends'), yearlyTrend: t('boardoverview.sections.yearlyTrend'), charts: t('boardoverview.sections.charts'),
    costSplit: t('boardoverview.sections.costSplit'), fleetCpk: t('boardoverview.sections.fleetCpk'), builder: t('boardoverview.sections.builder'), recommendations: t('boardoverview.sections.recommendations'),
  }
  const MODE_LABEL = useMemo(() => ({ combined: t('boardoverview.mode.combined'), tyres: t('boardoverview.mode.tyres'), maintenance: t('boardoverview.mode.maintenance') }), [t])
  const LEVEL_LABEL = { high: t('boardoverview.level.high'), medium: t('boardoverview.level.medium'), low: t('boardoverview.level.low') }
  const SOURCE_LABEL = { 'work orders': t('boardoverview.source.workOrders'), stock: t('boardoverview.source.stock') }

  // Every country this page will request. Permission-filtered by
  // `scopeRequestCountries`, so a persisted or stale scope can never ask for a
  // country this profile may not aggregate over. Resolved through a stable
  // string key so an equal-but-newly-built array cannot retrigger the fetches.
  const scopeKey = useMemo(
    () => scopeQueryKey(scopeRequestCountries(reportingScope, allowedScopeCountries)),
    [reportingScope, allowedScopeCountries],
  )
  const scopeCountryList = useMemo(() => (scopeKey ? scopeKey.split('|') : []), [scopeKey])
  const scopeTitle = scopeLabel(reportingScope, allowedScopeCountries)
  const hasScope = scopeCountryList.length > 0
  // The single currency this report is denominated in, or null when the scope
  // spans several - which is the signal to report every money figure per country.
  const scopeCur = useMemo(() => scopeCurrency(scopeCountryList), [scopeCountryList])
  const mixedCurrency = useMemo(() => isMixedCurrencyScope(scopeCountryList), [scopeCountryList])
  const currencyNote = useMemo(() => currencyScopeNote(scopeCountryList), [scopeCountryList])

  const [raw, setRaw] = useState(null)
  const [loading, setLoading] = useState(true)
  // Client-side date range (calendar from/to). Empty = existing behavior.
  const [fromDate, setFromDate] = useState('')
  const [toDate, setToDate] = useState('')
  const [error, setError] = useState('')
  const [refreshing, setRefreshing] = useState(false)
  const [updatedAt, setUpdatedAt] = useState(null)
  const [exporting, setExporting] = useState(false)
  const [truncated, setTruncated] = useState(false)
  // Sources that failed to load. The board still renders from the rest, but it
  // must say which figures are missing rather than show them as zero.
  const [failedSources, setFailedSources] = useState([])

  const [sections, setSections] = useState(() => {
    try {
      return mergeSections(JSON.parse(localStorage.getItem(LS_KEY) || 'null'))
    } catch { return { ...SECTION_DEFAULTS } }
  })
  useEffect(() => { try { localStorage.setItem(LS_KEY, JSON.stringify(sections)) } catch { /* ignore */ } }, [sections])
  const toggle = (key) => setSections((s) => ({ ...s, [key]: !s[key] }))

  const chartRefs = useRef({})
  const setRef = (key) => (el) => { chartRefs.current[key] = el }

  // A scope change starts a new load without waiting for the old one; a slower
  // earlier answer must not paint the previous scope's figures.
  const latestLoad = useLatestRequest()
  const load = useCallback(async () => {
    const stale = latestLoad.begin()
    // A scope that resolves to no country reports on nothing, and asks the
    // server for nothing. Falling back to an unscoped read here would silently
    // report on every country the reader did not select.
    if (!hasScope) {
      setRaw(null); setTruncated(false); setError('')
      setLoading(false); setRefreshing(false)
      return
    }
    setRefreshing(true); setError('')
    try {
      // `countries` is the reporting scope. Each service turns it into ONE
      // bounded `country in (...)` read, so the row ceilings below still cap the
      // whole read rather than being applied once per country.
      const countries = scopeCountryList
      const [tyresRes, inspRes, actionsQ, fleetQ, accRes, workOrders, stock] = await Promise.all([
        fetchAllPages((from, to) => listKpiTyreRecords({ countries, from, to }), { max: ROW_CAP }),
        fetchAllPages((from, to) => listKpiInspections({ countries, from, to }), { max: ROW_CAP }),
        fetchAllPages((from, to) => listKpiCorrectiveActions({ countries, from, to }), { max: ROW_CAP }),
        fetchAllPages((from, to) => listKpiFleet({ countries, from, to }), { max: FLEET_CAP }),
        listAllAccidentsForPage({ countries }),
        // `lean` drops custom_data / notes / parts_used from the select. The
        // board reads the whole table on purpose - its KPIs are all-time - but
        // it only ever counts statuses and dates, so shipping the raw ERP jsonb
        // for every job card was the expensive half of that and bought nothing.
        // The window stays unbounded deliberately; narrowing it would change
        // what the executive KPIs mean, which is the owner's call, not a
        // performance fix.
        listWorkOrdersForPage({ countries, lean: true, openOnly: true }).catch(() => null),
        listStockRecords({ countries }).catch(() => null),
      ])
      if (stale()) return
      const tyres = tyresRes.data ?? []
      const inspections = inspRes.data ?? []
      const actions = actionsQ?.data ?? []
      const fleetSize = (fleetQ?.data ?? []).length
      const accidents = accRes?.data ?? []
      setTruncated(Boolean(tyresRes.truncated || inspRes.truncated || actionsQ.truncated || fleetQ.truncated))
      setFailedSources([workOrders == null && 'work orders', stock == null && 'stock'].filter(Boolean))
      setRaw({
        tyres, inspections, actions, fleetSize, accidents,
        workOrders: workOrders || [], stock: stock || [],
        workOrdersFailed: workOrders == null, stockFailed: stock == null,
      })
      setUpdatedAt(new Date())
    } catch (e) {
      if (stale()) return
      setError(toUserMessage(e, t('boardoverview.err.load')))
      setTruncated(false)
    } finally {
      if (!stale()) { setLoading(false); setRefreshing(false) }
    }
  }, [hasScope, scopeCountryList, latestLoad, t])

  useEffect(() => { load() }, [load])

  // Recompute the board from the loaded rows with the client-side date range
  // applied to tyres (issue_date), accidents (incident_date), inspections
  // (completed_date, falling back to scheduled_date) and work orders
  // (completed_at, falling back to created_at). Empty range = the raw arrays
  // pass through untouched, so the output is identical to the unfiltered board.
  const rangeActive = Boolean(fromDate || toDate)
  const data = useMemo(() => {
    if (!raw) return null
    const { tyres, accidents, inspections, workOrders } = applyBoardDateRange(raw, fromDate, toDate)
    const now = new Date()
    return {
      rows: { tyres, inspections, accidents, workOrders },
      kpis: (() => {
        const kp = buildBoardKpis({ tyres, inspections, actions: raw.actions, fleetSize: raw.fleetSize, accidents, workOrders, stock: raw.stock, now, workOrdersKnown: !raw.workOrdersFailed })
        // An unread source is unknown, not zero.
        if (raw.workOrdersFailed) { kp.workOrdersOpen = null; kp.workOrdersOverdue = null }
        if (raw.stockFailed) { kp.stockItems = null; kp.lowStock = null }
        return kp
      })(),
      trends: buildTrends({ tyres, accidents, inspections, now }),
      breakdowns: buildBreakdowns({ accidents, tyres }),
    }
  }, [raw, fromDate, toDate])

  /**
   * The same board, computed once PER COUNTRY. Only built when the scope spans
   * currencies, because that is the only case where a blended money figure would
   * be wrong; a single-currency scope keeps using the whole-scope numbers above
   * and pays nothing for this.
   *
   * No extra I/O: every row is already loaded and simply partitioned. Counts are
   * NOT read from here - a count carries no currency, so aggregating it over the
   * whole scope is honest and is what the tiles keep doing.
   */
  const perCountry = useMemo(() => {
    if (!mixedCurrency || !data || !raw) return []
    const now = new Date()
    const tyresBy = splitRowsByCountry(data.rows.tyres, scopeCountryList)
    const inspBy = splitRowsByCountry(data.rows.inspections, scopeCountryList)
    const accBy = splitRowsByCountry(data.rows.accidents, scopeCountryList)
    const woBy = splitRowsByCountry(data.rows.workOrders, scopeCountryList)
    const actBy = splitRowsByCountry(raw.actions, scopeCountryList)
    return scopeCountryList.map((country, i) => ({
      country,
      currency: tyresBy[i].currency,
      kpis: buildBoardKpis({
        tyres: tyresBy[i].rows,
        inspections: inspBy[i].rows,
        actions: actBy[i].rows,
        // The fleet roster is a count, not money, and this page does not hold a
        // per-country roster split - so it is left out of the per-country KPI
        // set rather than guessed. Only the money fields below are read from it.
        fleetSize: 0,
        accidents: accBy[i].rows,
        workOrders: woBy[i].rows,
        workOrdersKnown: !raw.workOrdersFailed,
        stock: [],
        now,
      }),
      trends: buildTrends({ tyres: tyresBy[i].rows, accidents: accBy[i].rows, inspections: inspBy[i].rows, now }),
    }))
  }, [mixedCurrency, data, raw, scopeCountryList])

  /**
   * Recommendations. On a mixed scope they are derived PER COUNTRY and named,
   * because the recovery-rate line divides claimed by recovered - a ratio of two
   * sums that would each be a blend of currencies, and therefore meaningless.
   */
  const recs = useMemo(() => {
    if (!mixedCurrency) return buildBoardRecommendations(data?.kpis)
    return perCountry
      .flatMap((pc) => buildBoardRecommendations(pc.kpis).map((r) => ({ ...r, text: `${pc.country}: ${r.text}` })))
      .slice(0, 8)
  }, [mixedCurrency, data, perCountry])

  // ── Tyres vs Maintenance cost split (own tri-state + cancel guard) ──────────
  const [cost, setCost] = useState(null)      // { tyre, maintenance, byMonth } | null
  const [costLoading, setCostLoading] = useState(true)
  const [costError, setCostError] = useState('')
  const [costMode, setCostMode] = useState('combined')

  useEffect(() => {
    let cancelled = false
    if (!hasScope) { setCost(null); setCostError(''); setCostLoading(false); return undefined }
    setCostLoading(true); setCostError('')
    // ONE governed split per country, merged by the pure engine. Per country and
    // not one blended call, because each country's spend has to stay in its own
    // currency - `loadGovernedCostSplit` is the only reader that knows how to
    // denominate a total, and it can only do that for a single country.
    Promise.all(
      scopeCountryList.map((country) =>
        loadGovernedCostSplit({ country }).then((split) => ({ country, split })),
      ),
    )
      .then((res) => { if (!cancelled) setCost(mergeCostSplits(res)) })
      .catch((e) => { if (!cancelled) setCostError(toUserMessage(e, t('boardoverview.err.cost'))) })
      .finally(() => { if (!cancelled) setCostLoading(false) })
    return () => { cancelled = true }
  }, [hasScope, scopeCountryList, t])

  // True when the cost panel spans currencies, so it must report per country.
  const costMixed = Boolean(cost?.blended)
  const costPerCountry = useMemo(() => cost?.perCountry || [], [cost])
  const costTotals = useMemo(() => splitTotals(cost?.byMonth || []), [cost])
  const costHeadline = useMemo(() => pickCost(costMode, costTotals), [costMode, costTotals])
  // Is there any spend at all in scope? On a mixed scope `costTotals` is 0 by
  // construction (the merge refuses to add currencies), so asking it would
  // render "no spend recorded" over real money.
  const costHasSpend = costMixed
    ? costPerCountry.some((p) => Number(p.combined) > 0)
    : costTotals.combined > 0

  // ── Unit-aware Fleet CPK (cost per km / hour) ───────────────────────────────
  // Server aggregate get_fleet_cpk chooses km for road assets and engine-hours for
  // plant, and keeps each country in its own currency. Windowed to the last 365
  // days (this page has no date-range control).
  const [fleetCpk, setFleetCpk] = useState({ perVehicle: [], byType: [], fleet: [] })
  const [fleetCpkLoading, setFleetCpkLoading] = useState(true)
  // A failed CPK read is reported as a failure, never rendered as "no CPK data".
  const [fleetCpkError, setFleetCpkError] = useState('')
  const [fleetCpkNonce, setFleetCpkNonce] = useState(0)
  useEffect(() => {
    let cancelled = false
    setFleetCpkError('')
    if (!hasScope) {
      setFleetCpk({ perVehicle: [], byType: [], fleet: [] }); setFleetCpkLoading(false)
      return undefined
    }
    setFleetCpkLoading(true)
    const p = (n) => String(n).padStart(2, '0')
    const today = new Date()
    const start = new Date(); start.setDate(start.getDate() - 365)
    const iso = (d) => `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`
    // One aggregate RPC per country in scope. This one is safe to fan out: it
    // returns a handful of pre-aggregated rows, each already carrying its own
    // country and currency, and the page renders one tile per row rather than
    // adding them - so merging is concatenation, not arithmetic.
    Promise.all(
      scopeCountryList.map((country) => getFleetCpk({ country, from: iso(start), to: iso(today) })),
    )
      .then((res) => { if (!cancelled) setFleetCpk(mergeFleetCpk(res)) })
      .catch((e) => {
        if (cancelled) return
        setFleetCpk({ perVehicle: [], byType: [], fleet: [] })
        setFleetCpkError(toUserMessage(e, t('boardoverview.err.cpk')))
      })
      .finally(() => { if (!cancelled) setFleetCpkLoading(false) })
    return () => { cancelled = true }
  }, [hasScope, scopeCountryList, fleetCpkNonce, t])

  const cpkFleetTiles = useMemo(() => fleetTiles(fleetCpk.fleet), [fleetCpk])
  // Top worst asset-types (highest CPK first). Cap at 6 for a board summary.
  const cpkTopTypes = useMemo(() => cpkTypeRows(sortByTypeWorstFirst(fleetCpk.byType).slice(0, 6)), [fleetCpk])
  const cpkHasData = cpkFleetTiles.length > 0 || cpkTopTypes.length > 0
  const cpkColumns = useMemo(() => [
    {
      id: 'type', header: t('boardoverview.cpk.colType'), accessorFn: (r) => r.vehicle_type, size: 200,
      cell: ({ row }) => (
        <span className="font-medium text-[var(--text-secondary)]">
          {row.original.vehicle_type}
          {row.original.country ? <span className="text-[var(--text-muted)]"> - {row.original.country}</span> : null}
        </span>
      ),
    },
    { id: 'unit', header: t('boardoverview.cpk.colUnit'), accessorFn: (r) => unitSuffix(r.unit).replace('/', ''), size: 80 },
    {
      id: 'distance', header: t('boardoverview.cpk.colDistance'), accessorFn: (r) => r.distance, size: 140, sortUndefined: 'last', meta: { align: 'right' },
      cell: ({ row }) => fmtDistance(row.original.distance, row.original.unit),
    },
    {
      id: 'cpk', header: t('boardoverview.cpk.colRate'), accessorFn: (r) => r.cpk, size: 140, sortUndefined: 'last', meta: { align: 'right' },
      cell: ({ row }) => (
        <span className={row.original.cpk == null ? 'text-[var(--text-muted)]' : 'font-medium text-[var(--text-primary)]'}>
          {fmtCpkValue(row.original.cpk, row.original.currency, row.original.unit)}
        </span>
      ),
    },
  ], [t])

  // AUTHORITATIVE tyre spend = the classified expense grid (loadCostSplit),
  // never a sum of tyre_records.cost_per_tyre: a large share of tyre rows carry
  // no price, so that sum understates real tyre spend several-fold. This page
  // already renders the grid figure in its Tyres-vs-Maintenance panel, so using
  // the engine's cost_per_tyre fallback for the headline KPI put two different
  // numbers for the SAME fact on one screen. Falls back to the engine value only
  // when the grid has nothing for this scope.
  const tyreSpendValue = useMemo(
    () => (costTotals.tyre > 0 ? costTotals.tyre : (data?.kpis?.tyreSpend ?? null)),
    [costTotals, data],
  )
  /**
   * Per-country tyre spend for a mixed scope. Prefers the authoritative expense
   * grid and falls back to the country's own tyre-record total, so each country
   * is measured the same way the single-country headline is.
   */
  const tyreSpendPerCountry = useMemo(() => {
    if (!mixedCurrency) return []
    const grid = new Map(costPerCountry.map((p) => [p.country, p.tyre]))
    return perCountry.map((pc) => ({
      country: pc.country,
      value: Number(grid.get(pc.country)) > 0 ? grid.get(pc.country) : pc.kpis?.tyreSpend ?? null,
    }))
  }, [mixedCurrency, costPerCountry, perCountry])

  const costChart = useMemo(() => {
    // Mixed scope: one series PER COUNTRY, each labelled with its own currency,
    // never one blended line. The caption below the chart says the axis mixes
    // currencies, which a shared y-axis cannot say for itself.
    if (costMixed) {
      const s = perCountryMonthlySeries(costPerCountry, (m) => pickCost(costMode, m))
      return { labels: s.labels.map(monthLabel), datasets: s.datasets }
    }
    const rows = cost?.byMonth || []
    return {
      labels: rows.map((r) => monthLabel(r.month)),
      datasets: [{ label: `${costModeLabel(costMode)} spend`, data: pickMonthly(costMode, rows).map((m) => m.value) }],
    }
  }, [cost, costMode, costMixed, costPerCountry])

  /**
   * The two MONEY trend charts under a mixed scope: one series per country in
   * its own currency instead of a single blended line. The count trends
   * (accidents, inspections) are untouched - they carry no currency.
   */
  const tyreSpendTrend = useMemo(() => {
    // Same source as the headline: the classified expense grid. Summing
    // tyre_records.cost_per_tyre (the old trend) disagreed with the headline
    // because a third of tyres carry no price. Fall back only when the grid is empty.
    if (costTotals.tyre > 0) {
      if (costMixed) {
        const s = perCountryMonthlySeries(costPerCountry, (m) => pickCost('tyres', m))
        return { labels: s.labels.map(monthLabel), datasets: s.datasets }
      }
      const rows = cost?.byMonth || []
      return {
        labels: rows.map((r) => monthLabel(r.month)),
        datasets: [{ label: 'Tyre spend', data: pickMonthly('tyres', rows).map((m) => m.value) }],
      }
    }
    if (!mixedCurrency || !data?.trends) return data?.trends?.tyreSpend
    return {
      labels: data.trends.labels,
      datasets: perCountry.map((pc) => ({
        label: pc.currency ? `${pc.country} (${pc.currency})` : pc.country,
        data: pc.trends.tyreSpend.datasets[0].data,
      })),
    }
  }, [mixedCurrency, data, perCountry, cost, costMixed, costPerCountry, costTotals])

  const claimsTrend = useMemo(() => {
    if (!mixedCurrency || !data?.trends) return data?.trends?.claims
    return {
      labels: data.trends.labels,
      datasets: perCountry.flatMap((pc) => pc.trends.claims.datasets.map((ds) => ({
        ...ds,
        label: pc.currency ? `${pc.country} ${ds.label} (${pc.currency})` : `${pc.country} ${ds.label}`,
      }))),
    }
  }, [mixedCurrency, data, perCountry])

  // Chart Builder catalog: the board's own breakdowns + trends, ready to present.
  const studioCatalog = useMemo(() => {
    const b = data?.breakdowns
    const tr = data?.trends
    const flat = (key, label, chart, valueKind) => {
      const labels = chart?.labels || []
      const d = chart?.datasets?.[0]?.data || []
      return { key, label, kind: 'flat', valueKind, rows: labels.map((l, i) => ({ label: l, value: Number(d[i]) || 0 })) }
    }
    const series = (key, label, chart, valueKind, allowTotal = false) => ({
      key, label, kind: 'series', valueKind, allowTotal,
      labels: chart?.labels || [],
      series: (chart?.datasets || []).map((ds) => ({ name: ds.label || 'Value', data: ds.data || [] })),
    })
    const out = []
    if (b) {
      out.push(flat('acc_site', t('boardoverview.studio.accSite'), b.accidentsBySite, 'count'))
      out.push(flat('tyre_site', t('boardoverview.studio.tyreSite'), b.tyresBySite, 'count'))
      out.push(flat('acc_sev', t('boardoverview.studio.accSev'), b.accidentSeverity, 'count'))
      out.push(flat('claim_status', t('boardoverview.studio.claimStatus'), b.claimStatus, 'count'))
    }
    if (tr) {
      // The money series come from the scope-aware versions, so a deck built
      // from a multi-country scope carries one series per country rather than a
      // blended line. `allowTotal` stays off for them: totalling across
      // currencies is exactly what must not happen.
      out.push(series('m_tyre', t('boardoverview.studio.mTyre'), tyreSpendTrend, 'money'))
      out.push(series('m_acc', t('boardoverview.studio.mAcc'), tr.accidents, 'count'))
      out.push(series('m_insp', t('boardoverview.studio.mInsp'), tr.inspections, 'count'))
      out.push(series('m_claims', t('boardoverview.studio.mClaims'), claimsTrend, 'money', !mixedCurrency))
    }
    if ((costChart.labels || []).length) out.push(series('m_cost', t('boardoverview.studio.mCost', { mode: (MODE_LABEL[costMode] || costModeLabel(costMode)).toLowerCase() }), costChart, 'money'))
    return out.filter((s) => (s.kind === 'series' ? (s.labels || []).length : (s.rows || []).length))
  }, [data, costChart, costMode, tyreSpendTrend, claimsTrend, mixedCurrency, t, MODE_LABEL])

  /**
   * The headline figures as [label, value] strings. Shared by the PDF and the
   * Excel summary so the two copies can never disagree. On a mixed scope each
   * money figure is written out per country; the printed copy must never say
   * something the screen refuses to.
   */
  function summaryTiles() {
    if (!data) return []
    const k = data.kpis
    const perCountryFmt = (pick) => formatPerCountryMoney(
      perCountryMoney(perCountry, pick),
      (v, cur) => formatCurrency(v, cur),
    )
    const scopeMoney = (value, pick) => (
      mixedCurrency ? perCountryFmt(pick) : money(value, scopeCur)
    )
    return [
      ['Fleet vehicles', num(k.fleetSize)], ['Tyres tracked', num(k.tyresTracked)],
      ['Fleet avg CPK', scopeMoney(k.fleetAvgCpk, (e) => e.kpis?.fleetAvgCpk)],
      ['Tyre spend', mixedCurrency
        ? formatPerCountryMoney(
          perCountryMoney(tyreSpendPerCountry, (e) => e.value),
          (v, cur) => formatCurrency(v, cur),
        )
        : money(tyreSpendValue, scopeCur)],
      ['Failure rate', pct(k.failureRatePct)],
      ['Accidents', num(k.accidents)], ['Open accidents', num(k.openAccidents)],
      ['Claims value', scopeMoney(k.claimed, (e) => e.kpis?.claimed)],
      ['Recovered', scopeMoney(k.recovered, (e) => e.kpis?.recovered)],
      ['Net exposure', scopeMoney(k.netExposure, (e) => e.kpis?.netExposure)],
      ['Inspections', num(k.inspections)], ['Inspection compliance', pct(k.inspectionCompliancePct)],
      ['Work orders open', num(k.workOrdersOpen)], ['Work orders overdue', num(k.workOrdersOverdue)],
    ]
  }

  async function exportExcel() {
    if (!data) return
    setExporting(true)
    try {
      const company = appSettings?.company_name || 'TyrePulse'
      const scope = scopeCountryList.join(', ') || scopeTitle
      const tileRows = tileExportRows(summaryTiles(), scope)
      const cpkRows = cpkTopTypes.map((r) => ({
        metric: `Worst CPK: ${r.vehicle_type}${r.country ? ` (${r.country})` : ''}`,
        value: fmtCpkValue(r.cpk, r.currency, r.unit),
        scope: fmtDistance(r.distance, r.unit),
      }))
      await exportToExcel(
        [...tileRows, ...cpkRows],
        ['metric', 'value', 'scope'],
        ['Metric', 'Value', 'Scope / measured'],
        reportFileName(company, 'Board Overview Summary', reportDateLabel()),
      )
    } catch (e) {
      setError(toUserMessage(e, t('boardoverview.err.export')))
    } finally {
      setExporting(false)
    }
  }

  // Build the Board Overview PDF doc. Shared by Download + Email so the emailed
  // report is identical to the downloaded one. Returns { doc, company } or null.
  async function buildBoardDoc() {
    if (!data) return null
    const { captureChartOnPaper } = await import('../lib/chartCapture')
    const { default: jsPDF } = await import('jspdf')
    const doc = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' })
      const W = doc.internal.pageSize.getWidth()
      const M = 12
      const company = appSettings?.company_name || 'TyrePulse'
      const scope = scopeCountryList.join(', ') || scopeTitle
      doc.setFontSize(16); doc.setTextColor(15, 23, 42)
      doc.text(`${company} - Board Overview`, M, 16)
      doc.setFontSize(9); doc.setTextColor(100, 116, 139)
      doc.text(`${scope}  |  ${reportDateLabel(new Date())}`, M, 22)

      const tiles = summaryTiles()
      let y = 30
      doc.setFontSize(8)
      tiles.forEach((t, i) => {
        const col = i % 5, row = Math.floor(i / 5)
        const x = M + col * ((W - 2 * M) / 5)
        const yy = y + row * 16
        doc.setTextColor(15, 23, 42)
        // A per-country money string is far longer than a single figure, so it
        // is set smaller and wrapped inside its column instead of running over
        // the neighbouring tile.
        const value = String(t[1])
        const wide = value.length > 22
        doc.setFontSize(wide ? 7 : 11)
        doc.text(doc.splitTextToSize(value, (W - 2 * M) / 5 - 4).slice(0, 3), x, yy + (wide ? 4 : 6))
        doc.setTextColor(100, 116, 139); doc.setFontSize(7.5); doc.text(String(t[0]), x, yy + 12)
      })
      y += Math.ceil(tiles.length / 5) * 16 + 2
      if (currencyNote) {
        doc.setTextColor(100, 116, 139); doc.setFontSize(7)
        doc.text(doc.splitTextToSize(currencyNote, W - 2 * M), M, y)
        y += 8
      }

      // Fleet CPK summary (text): one line per country tile, each in its own
      // currency. Straightforward text, so it travels with the board PDF.
      if (cpkFleetTiles.length > 0) {
        doc.setTextColor(15, 23, 42); doc.setFontSize(10)
        doc.text('Tyre spend ratio and cost per engine hour (last 365 days)', M, y)
        y += 6
        doc.setFontSize(8)
        cpkFleetTiles.forEach((tile) => {
          const unitLabel = tile.unit === 'engine_hours' ? 'per engine hour' : 'per tyre km'
          doc.setTextColor(71, 85, 105)
          doc.text(
            `${tile.country || 'Fleet'} (${unitLabel}): ${tileCells(tile).map((c) => `${c.label} ${c.value}`).join('  |  ')}`
              + `  |  Coverage ${fmtCoverage(tile.coveragePct)}`,
            M, y,
          )
          y += 5
        })
        y += 4
      }

      const order = ['trendSpend', 'trendAccidents', 'trendClaims', 'trendInspections', 'costSplit', 'sev', 'claimStatus', 'accSite', 'tyreSite']
      let placed = 0
      for (const key of order) {
        const el = chartRefs.current[key]
        const canvas = el?.querySelector?.('canvas')
        if (!canvas) continue
        const img = captureChartOnPaper(canvas) || canvas.toDataURL('image/png', 1)
        if (!img) continue
        const cw = (W - 2 * M - 8) / 2
        const ch = 55
        const col = placed % 2, rowY = y + Math.floor(placed / 2) * (ch + 6)
        if (rowY + ch > doc.internal.pageSize.getHeight() - 10) { doc.addPage('a4', 'landscape'); y = 14; placed = 0 }
        const x = M + col * (cw + 8)
        const yy = y + Math.floor(placed / 2) * (ch + 6)
        doc.addImage(img, 'PNG', x, yy, cw, ch)
        placed += 1
      }
      return { doc, company }
  }

  async function exportPdf() {
    if (!data) return
    setExporting(true)
    try {
      const built = await buildBoardDoc()
      if (built) built.doc.save(`${reportFileName(built.company, 'Board Overview', reportDateLabel())}.pdf`)
    } catch (e) {
      setError(toUserMessage(e, t('boardoverview.err.export')))
    } finally {
      setExporting(false)
    }
  }

  const k = data?.kpis
  const tr = data?.trends
  const b = data?.breakdowns
  const hasAny = k && (k.tyresTracked || k.accidents || k.inspections || k.fleetSize)

  return (
    <div className="space-y-5">
      <PageHeader title={t('boardoverview.title')} subtitle={t('boardoverview.subtitle')} icon={LayoutDashboard} />

      {/* Reporting scope: which countries this report aggregates. Separate from
          the working context in the top bar, and it drives every query below. */}
      <Card pad="tight" className="space-y-2">
        <ReportingScopeBar />
        {currencyNote && <p className="text-[11px] text-[var(--text-muted)]">{t('boardoverview.currencyNote', { currencies: scopeCurrencies(scopeCountryList).join(', ') })}</p>}
      </Card>

      {/* Section toggles + actions */}
      <div className="flex items-center justify-between flex-wrap gap-3">
        <div className="flex items-center gap-2 flex-wrap">
          {SECTIONS.map(([key, label, Icon]) => (
            <button
              type="button"
              key={key}
              onClick={() => toggle(key)}
              aria-pressed={!!sections[key]}
              title={sections[key] ? t('boardoverview.toggle.hide', { label: SECTION_LABEL[key] || label }) : t('boardoverview.toggle.show', { label: SECTION_LABEL[key] || label })}
              className={`inline-flex items-center gap-1.5 text-xs font-semibold px-3 min-h-[44px] rounded-lg border transition-colors focus-visible:outline focus-visible:outline-2 focus-visible:outline-[var(--accent)] ${sections[key] ? 'bg-[var(--accent)]/15 text-[var(--accent)] border-[var(--accent)]/30' : 'bg-[var(--input-bg)] text-[var(--text-muted)] border-[var(--input-border)]'}`}
            >
              <Icon size={13} aria-hidden="true" /> {SECTION_LABEL[key] || label} {sections[key] ? <Eye size={12} aria-hidden="true" /> : <EyeOff size={12} aria-hidden="true" />}
            </button>
          ))}
          <div className="flex items-center gap-2">
            <DateField className="text-sm w-40" value={fromDate} onChange={setFromDate} placeholder={t('boardoverview.dates.from')} ariaLabel={t('boardoverview.dates.from')} />
            <DateField className="text-sm w-40" value={toDate} onChange={setToDate} placeholder={t('boardoverview.dates.to')} ariaLabel={t('boardoverview.dates.to')} min={fromDate || undefined} />
            {rangeActive && (
              <button
                type="button"
                onClick={() => { setFromDate(''); setToDate('') }}
                className="text-xs text-[var(--text-muted)] hover:text-[var(--text-primary)] underline min-h-[44px] px-2"
              >
                {t('boardoverview.dates.clear')}
              </button>
            )}
          </div>
        </div>
        <div className="flex items-center gap-2 flex-wrap">
          {updatedAt && <span className="text-[11px] text-[var(--text-muted)]">{t('boardoverview.updated', { time: updatedAt.toLocaleTimeString() })}</span>}
          <span className="text-[11px] text-[var(--text-muted)]">{t('boardoverview.sectionsShown', { shown: visibleSectionCount(sections), total: SECTIONS.length })}</span>
          <button type="button" onClick={load} disabled={refreshing} className="btn-secondary text-sm px-3 min-h-[44px] inline-flex items-center gap-1.5 disabled:opacity-50">
            <RefreshCw size={14} className={refreshing ? 'animate-spin' : ''} aria-hidden="true" /> {t('boardoverview.refresh')}
          </button>
          <button type="button" onClick={exportExcel} disabled={exporting || !hasAny} className="btn-secondary text-sm px-3 min-h-[44px] inline-flex items-center gap-1.5 disabled:opacity-50">
            <FileSpreadsheet size={14} aria-hidden="true" /> {t('boardoverview.excelSummary')}
          </button>
          <button type="button" onClick={exportPdf} disabled={exporting || !hasAny} className="btn-primary text-sm px-3 min-h-[44px] inline-flex items-center gap-1.5 disabled:opacity-50">
            <Download size={14} aria-hidden="true" /> {exporting ? t('boardoverview.preparing') : t('boardoverview.exportPdf')}
          </button>
          <EmailPdfButton
            disabled={!hasAny}
            className="btn-secondary text-sm px-3 min-h-[44px] inline-flex items-center gap-1.5 disabled:opacity-50"
            getPdf={async () => {
              const built = await buildBoardDoc()
              if (!built) throw new Error('No data to send.')
              return {
                base64: built.doc.output('datauristring').split(',')[1],
                filename: `${reportFileName(built.company, 'Board Overview', reportDateLabel())}.pdf`,
                subject: `${built.company} - Board Overview`,
                bodyHtml: `<p>Attached is the ${built.company} Board Overview report.</p>`,
              }
            }}
          />
        </div>
      </div>

      {rangeActive && (
        <p className="text-[11px] text-[var(--text-muted)]">
          {t('boardoverview.rangeNote')}
        </p>
      )}

      {/* tone="crit" rather than a border-* class: Card sets its border inline,
          so `border border-red-700/50` would have been silently dead here. The
          roomy py-10 of the three states below moves to an inner div for the
          same reason - a padding utility on a Card cannot win. */}
      {error && (
        <Card tone="crit" className="items-start justify-between gap-3 flex-wrap" style={{ flexDirection: 'row' }}>
          <div role="alert" className="text-sm">
            <p className="font-medium text-red-300">{t('boardoverview.err.load')}</p>
            <p className="text-[var(--text-muted)] mt-0.5">{error}</p>
          </div>
          <button type="button" onClick={load} disabled={refreshing} className="btn-secondary text-sm min-h-[44px]">{t('boardoverview.retry')}</button>
        </Card>
      )}
      {!hasScope ? (
        <Card className="text-center text-[var(--text-muted)]">
          <div className="py-10">{t('boardoverview.noScope')}</div>
        </Card>
      ) : loading ? (
        <Card className="text-center text-[var(--text-muted)]"><div className="py-10">{t('boardoverview.loading')}</div></Card>
      ) : !data && error ? (
        <Card className="text-center text-[var(--text-muted)]"><div className="py-10">{t('boardoverview.notBuilt')}</div></Card>
      ) : !hasAny ? (
        <Card className="text-center text-[var(--text-muted)]"><div className="py-10">{t('boardoverview.noData', { scope: scopeTitle === 'All countries' ? t('dashboard.commandCenter.map.allCountries') : scopeTitle })}</div></Card>
      ) : (
        <>
          {failedSources.length > 0 && (
            <div role="alert" className="flex items-center gap-2 text-amber-400 text-xs bg-amber-400/10 border border-amber-400/20 rounded-xl px-4 py-2.5">
              <AlertTriangle size={13} />
              {t('boardoverview.failedSources', { sources: failedSources.map((s) => SOURCE_LABEL[s] || s).join(t('boardoverview.source.and')) })}
            </div>
          )}
          {truncated && (
            <div className="flex items-center gap-2 text-amber-400 text-xs bg-amber-400/10 border border-amber-400/20 rounded-xl px-4 py-2.5">
              <AlertTriangle size={13} />
              {t('boardoverview.capped', { count: ROW_CAP.toLocaleString('en-US'), scope: scopeTitle })}
            </div>
          )}

          {/* KPIs */}
          {sections.kpis && k && (
            <section className="space-y-3">
              <div className="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-3">
                {/* Counts and rates carry no currency, so they aggregate across
                    the whole scope. Every MONEY tile goes through ScopeMoney,
                    which reports per country the moment the scope spans more
                    than one currency. */}
                <Kpi label={t('boardoverview.kpi.fleetVehicles')} value={num(k.fleetSize)} accent={ACCENTS.primary} />
                <Kpi label={t('boardoverview.kpi.tyresTracked')} value={num(k.tyresTracked)} accent={ACCENTS.info} />
                <Kpi label={t('boardoverview.kpi.fleetAvgCpk')} accent={ACCENTS.good}
                  value={<ScopeMoney mixed={mixedCurrency} value={k.fleetAvgCpk} currency={scopeCur}
                    entries={perCountry} pick={(e) => e.kpis?.fleetAvgCpk} />} />
                {/* GOVERNED: renders one figure per currency when the scope
                    spans countries, instead of labelling a blend as SAR. */}
                <Kpi label={t('boardoverview.kpi.tyreSpend')}
                  value={costHasSpend && (costMixed || costTotals.tyre > 0)
                    ? <CostValue split={cost} mode="tyres" />
                    : <ScopeMoney mixed={mixedCurrency} value={tyreSpendValue} currency={scopeCur}
                      entries={tyreSpendPerCountry} pick={(e) => e.value} />}
                  accent={ACCENTS.watch}
                  sub={costHasSpend && (costMixed || costTotals.tyre > 0) ? t('boardoverview.kpi.tyreSpendGrid') : t('boardoverview.kpi.tyreSpendRecords')} />
                <Kpi label={t('boardoverview.kpi.failureRate')} value={pct(k.failureRatePct)} accent={ACCENTS.risk} />
                <Kpi label={t('boardoverview.kpi.accidents')} value={num(k.accidents)} accent={ACCENTS.risk} sub={t('boardoverview.kpi.open', { count: num(k.openAccidents) })} />
                <Kpi label={t('boardoverview.kpi.claimsValue')} accent={ACCENTS.primary}
                  value={<ScopeMoney mixed={mixedCurrency} value={k.claimed} currency={scopeCur}
                    entries={perCountry} pick={(e) => e.kpis?.claimed} />}
                  sub={mixedCurrency
                    ? t('boardoverview.kpi.recovered', { amount: formatPerCountryMoney(perCountryMoney(perCountry, (e) => e.kpis?.recovered), (v, cur) => formatCurrency(v, cur)) })
                    : t('boardoverview.kpi.recovered', { amount: money(k.recovered, scopeCur) })} />
                <Kpi label={t('boardoverview.kpi.netExposure')} accent={ACCENTS.watch}
                  value={<ScopeMoney mixed={mixedCurrency} value={k.netExposure} currency={scopeCur}
                    entries={perCountry} pick={(e) => e.kpis?.netExposure} />} />
                <Kpi label={t('boardoverview.kpi.inspections')} value={num(k.inspections)} accent={ACCENTS.info} sub={k.inspectionCompliancePct != null ? t('boardoverview.kpi.compliant', { pct: pct(k.inspectionCompliancePct) }) : undefined} />
                <Kpi label={t('boardoverview.kpi.workOrdersOpen')} value={num(k.workOrdersOpen)} accent={ACCENTS.good} sub={t('boardoverview.kpi.overdue', { count: num(k.workOrdersOverdue) })} />
              </div>
            </section>
          )}

          {/* Trends */}
          {sections.trends && tr && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2"><TrendingUp size={15} /> {t('boardoverview.trends.title')}</h2>
              {mixedCurrency && (
                <p className="text-[11px] text-[var(--text-muted)]">
                  {t('boardoverview.trends.mixedNote')}
                </p>
              )}
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
                <ChartCard title={t('boardoverview.trends.tyreSpend')} refCb={setRef('trendSpend')}><Line data={stylize(tyreSpendTrend, mixedCurrency ? 'line' : 'area')} options={chartBase(mixedCurrency)} /></ChartCard>
                <ChartCard title={t('boardoverview.trends.accidents')} refCb={setRef('trendAccidents')}><Line data={stylize(tr.accidents, 'area')} options={chartBase(false)} /></ChartCard>
                <ChartCard title={t('boardoverview.trends.claims')} refCb={setRef('trendClaims')}><Line data={stylize(claimsTrend, 'line')} options={chartBase(true)} /></ChartCard>
                <ChartCard title={t('boardoverview.trends.inspections')} refCb={setRef('trendInspections')}><Line data={stylize(tr.inspections, 'area')} options={chartBase(false)} /></ChartCard>
              </div>
            </section>
          )}

          {/* Yearly expense trend + forecast */}
          {sections.yearlyTrend && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2"><TrendingUp size={15} /> {t('boardoverview.yearly.title')}</h2>
              <YearlyTrendPanel title={t('boardoverview.yearly.panel')} />
            </section>
          )}

          {/* Charts */}
          {sections.charts && b && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2"><PieChart size={15} /> {t('boardoverview.charts.title')}</h2>
              <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
                <ChartCard title={t('boardoverview.charts.sev')} refCb={setRef('sev')}><Doughnut data={stylize(b.accidentSeverity, 'doughnut')} options={DOUGHNUT_OPTS} /></ChartCard>
                <ChartCard title={t('boardoverview.charts.claimStatus')} refCb={setRef('claimStatus')}><Doughnut data={stylize(b.claimStatus, 'doughnut')} options={DOUGHNUT_OPTS} /></ChartCard>
                <ChartCard title={t('boardoverview.charts.accSite')} refCb={setRef('accSite')}><Bar data={stylize(b.accidentsBySite, 'bar')} options={chartBase(false)} /></ChartCard>
                <ChartCard title={t('boardoverview.charts.tyreSite')} refCb={setRef('tyreSite')}><Bar data={stylize(b.tyresBySite, 'bar')} options={chartBase(false)} /></ChartCard>
              </div>
            </section>
          )}

          {/* Tyres vs Maintenance cost split */}
          {sections.costSplit && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2"><Wallet size={15} /> {t('boardoverview.cost.title')}</h2>
              <Card>
                {costLoading ? (
                  <div className="text-center text-[var(--text-muted)] py-8">{t('boardoverview.cost.loading')}</div>
                ) : costError ? (
                  <div className="text-sm text-red-300" role="alert">{t('boardoverview.cost.unavailable', { error: costError })}</div>
                ) : !costHasSpend ? (
                  <div className="text-center text-[var(--text-muted)] py-8">{t('boardoverview.cost.none', { scope: scopeTitle })}</div>
                ) : (
                  <>
                    <div className="flex items-start justify-between flex-wrap gap-3 mb-4">
                      <div>
                        {/* A mixed scope has no single headline: the figure would
                            be a blend. It reads N/A and every country reports its
                            own three totals underneath. */}
                        <p className="text-3xl font-bold" style={{ color: ACCENTS.primary }}>
                          {costMixed ? 'N/A' : formatCurrency(costHeadline, scopeCur, 0)}
                        </p>
                        <p className="text-xs text-[var(--text-muted)] mt-1">{t('boardoverview.cost.headline', { mode: MODE_LABEL[costMode] || costModeLabel(costMode) })}</p>
                        {costMixed ? (
                          <div className="mt-2 space-y-1 text-[11px] text-[var(--text-dim)]">
                            {costPerCountry.map((p) => (
                              <div key={p.country} className="flex items-center gap-3 flex-wrap">
                                <span className="text-[var(--text-secondary)] font-medium">{p.country}</span>
                                <span>{t('boardoverview.cost.tyres', { amount: formatCurrency(p.tyre, p.currency, 0) })}</span>
                                <span>{t('boardoverview.cost.maintenance', { amount: formatCurrency(p.maintenance, p.currency, 0) })}</span>
                                <span>{t('boardoverview.cost.combined', { amount: formatCurrency(p.combined, p.currency, 0) })}</span>
                              </div>
                            ))}
                            <p className="text-[var(--text-muted)]">
                              {t('boardoverview.cost.perCountryNote')}
                            </p>
                          </div>
                        ) : (
                          <div className="flex items-center gap-4 mt-2 text-[11px] text-[var(--text-dim)]">
                            <span>{t('boardoverview.cost.tyres', { amount: formatCurrency(costTotals.tyre, scopeCur, 0) })}</span>
                            <span>{t('boardoverview.cost.maintenance', { amount: formatCurrency(costTotals.maintenance, scopeCur, 0) })}</span>
                            <span>{t('boardoverview.cost.combined', { amount: formatCurrency(costTotals.combined, scopeCur, 0) })}</span>
                          </div>
                        )}
                      </div>
                      <div className="inline-flex rounded-lg border border-[var(--input-border)] overflow-hidden self-start">
                        {COST_MODES.map((m) => (
                          <button
                            type="button"
                            key={m.key}
                            onClick={() => setCostMode(m.key)}
                            aria-pressed={costMode === m.key}
                            className={`text-xs font-semibold px-3 min-h-[44px] transition-colors ${costMode === m.key ? 'bg-[var(--accent)] text-white' : 'bg-[var(--input-bg)] text-[var(--text-muted)] hover:text-[var(--text-secondary)]'}`}
                          >
                            {MODE_LABEL[m.key] || m.label}
                          </button>
                        ))}
                      </div>
                    </div>
                    {/* Definite height + the PDF capture ref, both unchanged. */}
                    <div style={{ height: 240 }} ref={setRef('costSplit')}>
                      <Bar data={stylize(costChart, 'bar')} options={chartBase(costMixed)} />
                    </div>
                  </>
                )}
              </Card>
            </section>
          )}

          {/* Fleet CPK (cost per km / hour). Currency-safe per country. */}
          {sections.fleetCpk && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2">
                <Gauge size={15} /> {t('boardoverview.cpk.title')}
              </h2>
              <p className="text-xs text-[var(--text-muted)]">
                {t('boardoverview.cpk.note')}
              </p>
              {fleetCpkLoading ? (
                <Card className="text-center text-[var(--text-muted)]"><div className="py-8">{t('boardoverview.cpk.computing')}</div></Card>
              ) : fleetCpkError ? (
                <Card tone="crit" className="items-start justify-between gap-3 flex-wrap" style={{ flexDirection: 'row' }}>
                  <p className="text-sm text-red-300" role="alert">{t('boardoverview.cpk.unavailable', { error: fleetCpkError })}</p>
                  <button type="button" onClick={() => setFleetCpkNonce((n) => n + 1)} className="btn-secondary text-sm min-h-[44px]">{t('boardoverview.retry')}</button>
                </Card>
              ) : !cpkHasData ? (
                <Card className="text-center text-[var(--text-muted)]">
                  <div className="py-8">{t('boardoverview.cpk.none')}</div>
                </Card>
              ) : (
                <>
                  <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
                    {cpkFleetTiles.map((tile, i) => {
                      const isHours = tile.unit === 'engine_hours'
                      return (
                        // Card is already `flex flex-col` and owns its border, so
                        // the old `border border-[var(--input-border)] flex
                        // flex-col` would have been dead weight - only the gap
                        // is carried over.
                        <Card key={`${tile.country}-${tile.unit}-${i}`} className="gap-2">
                          <div className="flex items-center justify-between">
                            <div className="flex items-center gap-1.5 min-w-0">
                              {isHours ? <Clock size={14} className="text-amber-400 shrink-0" /> : <Gauge size={14} className="text-[var(--accent)] shrink-0" />}
                              <span className="text-xs text-[var(--text-secondary)] font-medium truncate">
                                {tile.country || t('boardoverview.cpk.fleet')} - {isHours ? t('boardoverview.cpk.perHour') : t('boardoverview.cpk.perKm')}
                              </span>
                            </div>
                            <span className="text-[10px] text-[var(--text-muted)] uppercase">{tile.currency}</span>
                          </div>
                          <div className="grid grid-cols-2 gap-2">
                            {tileCells(tile).map((c) => (
                              <div key={c.label}>
                                <p className="text-[10px] text-[var(--text-muted)]">{c.label}</p>
                                <p className={`text-base font-bold leading-tight ${c.primary ? 'text-[var(--text-primary)]' : 'text-[var(--text-secondary)]'}`}>{c.value}</p>
                              </div>
                            ))}
                          </div>
                          <p className="text-[10px] text-[var(--text-muted)]">
                            {t('boardoverview.cpk.measured', { distance: isHours ? fmtDistance(tile.distance, tile.unit) : fmtDistance(tile.distance, tile.unit).replace(/ km$/, ' tyre km'), coverage: fmtCoverage(tile.coveragePct) })}
                          </p>
                          <p className="text-[10px] text-[var(--text-muted)]">{tileBasis(tile)}</p>
                        </Card>
                      )
                    })}
                  </div>

                  {cpkTopTypes.length > 0 && (
                    <Card>
                      <CardHeader
                        icon={Layers}
                        title={t('boardoverview.cpk.topTitle')}
                        actions={<span className="text-xs text-[var(--text-muted)]">{t('boardoverview.cpk.topActions', { count: cpkTopTypes.length })}</span>}
                      />
                      <EnterpriseTable
                        columns={cpkColumns}
                        data={cpkTopTypes}
                        getRowId={(r) => r.id}
                        enableGlobalFilter={false}
                        enableColumnFilters={false}
                        enableExport={false}
                        enableColumnVisibility={false}
                        initialPageSize={25}
                        emptyMessage={t('boardoverview.cpk.emptyTable')}
                      />
                    </Card>
                  )}
                </>
              )}
            </section>
          )}

          {/* Chart Builder - present any of the board's data as a chart / PowerPoint */}
          {sections.builder && data && studioCatalog.length > 0 && (
            <StudioBoundary>
              <PresentationStudio
                catalog={studioCatalog}
                // The studio labels its own money axis. On a mixed scope there is
                // no single currency to label it with, so it is left unset and
                // each series carries its country and currency in its name.
                currency={mixedCurrency ? undefined : scopeCur}
                money={(v) => (mixedCurrency ? num(v) : money(v, scopeCur))}
                scope={scopeCountryList.join(', ') || scopeTitle}
                company={appSettings?.company_name || 'TyrePulse'}
                filePrefix="Board"
                note={mixedCurrency
                  ? t('boardoverview.studio.noteMixed')
                  : t('boardoverview.studio.note')}
              />
            </StudioBoundary>
          )}

          {/* Recommendations */}
          {sections.recommendations && (
            <section className="space-y-3">
              <h2 className="text-sm font-bold uppercase tracking-wider text-[var(--text-secondary)] flex items-center gap-2"><Lightbulb size={15} /> {t('boardoverview.recs.title')}</h2>
              {recs.length === 0 ? (
                <Card className="text-sm text-[var(--text-muted)]">{t('boardoverview.recs.none')}</Card>
              ) : (
                <div className="space-y-2">
                  {recs.map((r, i) => {
                    const c = r.level === 'high' ? ACCENTS.risk : r.level === 'medium' ? ACCENTS.watch : ACCENTS.good
                    return (
                      // ROW, not column. Card is `flex flex-col` and Tailwind
                      // emits .flex-col after .flex-row, so the direction has to
                      // come from `style`. `items-start` is kept: it is what
                      // stops the level badge stretching to the row height.
                      <Card
                        key={i}
                        className="items-start gap-3"
                        style={{ flexDirection: 'row', borderLeft: `3px solid ${c}` }}
                      >
                        <span className="text-[10px] font-bold uppercase px-2 py-0.5 rounded" style={{ background: `${c}22`, color: c }}>{LEVEL_LABEL[r.level] || r.level}</span>
                        <p className="text-sm text-[var(--text-secondary)]">{r.text}</p>
                      </Card>
                    )
                  })}
                </div>
              )}
            </section>
          )}
        </>
      )}
    </div>
  )
}
