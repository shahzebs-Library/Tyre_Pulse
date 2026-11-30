/**
 * DailyOps (route /daily-ops): live operational control for the selected day,
 * rebuilt on the Command Center kit to the owner's Daily Ops mockup.
 *
 * Real sources (read under RLS, country scoped): tyre_records, inspections,
 * work_orders, alerts, accidents and action_items (with realtime updates and
 * the audited transition_action_item lifecycle), plus shift_handovers.
 *
 * What the mockup shows that this database cannot: a live GPS map, trips in
 * progress, ETAs, distance remaining and driver contact for a trip. trips and
 * gps_positions hold no rows, so those surfaces state that plainly instead of
 * drawing invented positions. The dispatch board is built on work orders (the
 * real "jobs" of the day). Pure shaping lives in src/lib/dailyOpsView.js and
 * src/lib/dailyOpsAnalytics.js.
 */
import { useState, useEffect, useMemo, useCallback } from 'react'
import { Link, useNavigate } from 'react-router-dom'
import ActionMenu from '../components/ui/ActionMenu'
import {
  ChevronLeft, ChevronRight, RefreshCw, AlertTriangle, CheckCircle2, ClipboardList,
  Clock, Wrench, Truck, FileText, Printer, Download, Bell, User, Timer, Ban, Siren,
  History, Send, CheckCheck, MonitorPlay, Search, MapPin, Gauge, Activity, ShieldAlert,
  AlertOctagon, Building2, Briefcase, Navigation, ArrowLeftRight, PlayCircle,
} from 'lucide-react'
import * as dailyOpsApi from '../lib/api/dailyOps'
import { useSettings } from '../contexts/SettingsContext'
import { useTenant } from '../contexts/TenantContext'
import { useLanguage } from '../contexts/LanguageContext'
import { useAuth } from '../contexts/AuthContext'
import { exportDailyOpsBriefingPdf, exportToExcel, exportToPdf, reportFileName } from '../lib/exportUtils'
import Modal from '../components/ui/Modal'
import {
  Card, Kpi, Tabs, Donut, KitTable, VehicleThumb, ViewAll, fmtInt, fmtPct, isTextState,
} from '../components/commandCenter/kit'
import {
  toIsoDay as fmtDate, addDays, weekRange, prevWeek, inDayRange, onDay, tyreSpend, weekDelta,
  dailyBudgetFromTargets, fleetStatus, upcomingWorkOrders,
  buildPriorityQueue, queueCounts, filterActionItems, isActiveAction, isSlaBreached, actionKpis,
  uniqueSorted, buildBriefingHtml,
} from '../lib/dailyOpsAnalytics'
import {
  headlineKpis, shiftProgress, jobBacklog, turnaround, activityShare, siteBoard, dispatchRows,
  exceptionQueues, jobTimeline, fmtHours, STATUS_TONE, PRIORITY_TONE, activeAssetsOn,
} from '../lib/dailyOpsView'
import { toUserMessage } from '../lib/safeError'
import { listActionItems, listActionItemHistory, subscribeToActionItems, transitionActionItem } from '../lib/api/actionCenter'
import { listShiftHandovers, submitShiftHandover, reviewShiftHandover } from '../lib/api/operationalWorkflow'
import { WO_STATUSES } from '../lib/workOrderStatus'
import DailyOpsWorkshopStrip from '../components/workshopStatus/DailyOpsWorkshopStrip'
import './DailyOps.css'

const NA = <span className="cc-na">N/A</span>

const SEV_TONE = { Critical: 'bad', High: 'orange', Medium: 'warn', Low: 'info' }
const SEV_ICON = { Critical: AlertOctagon, High: AlertTriangle, Medium: Clock, Low: Activity }
const EVENT_TONE = { 'New Fitment': 'good', Removal: 'orange', Inspection: 'info', Alert: 'bad', 'Work Order': 'muted' }
const EVENT_TYPE_I18N_KEY = {
  'New Fitment': 'newFitment', Removal: 'removal', Inspection: 'inspection', Alert: 'alert', 'Work Order': 'workOrder',
}

function fmtDisp(iso, locale = 'en-GB') {
  const d = new Date(iso + 'T00:00:00')
  return d.toLocaleDateString(locale, { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })
}
function fmtShort(iso) {
  if (!iso) return 'N/A'
  const d = new Date(String(iso).slice(0, 10) + 'T00:00:00')
  if (Number.isNaN(d.getTime())) return 'N/A'
  return d.toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' })
}
function fmtTime(ts) {
  if (!ts) return '--:--'
  const d = new Date(ts)
  if (Number.isNaN(d.getTime())) return '--:--'
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`
}
function fmtMoney(n) {
  return n == null ? 'N/A' : Number(n).toLocaleString(undefined, { maximumFractionDigits: 0 })
}
function readKpiTargets() {
  try { return JSON.parse(localStorage.getItem('tp_kpi_targets') || '{}') } catch { return {} }
}

/** A section that failed to load says so, with Retry; it never renders as "none". */
function Failed({ what, onRetry }) {
  const { t } = useLanguage()
  return (
    <div className="cc-empty" role="alert">
      <div>{t('dailyops.live.failed.notLoaded', { what })}<br />
        <button type="button" className="cc-btn" onClick={onRetry}>{t('dailyops.live.failed.tryAgain')}</button>
      </div>
    </div>
  )
}

function WeekTile({ curr, prev, label, prefix = '' }) {
  const { t } = useLanguage()
  let note
  if (curr == null) note = t('dailyops.live.week.noPricedThis')
  else if (prev == null) note = t('dailyops.live.week.noPricedLast')
  else {
    const { val, pct } = weekDelta(curr, prev)
    if (val === 0) note = t('dailyops.weekSummary.sameAsLastWeek')
    else if (pct == null) note = t('dailyops.live.week.deltaNoBase', { delta: `${val > 0 ? '+' : ''}${prefix}${Math.abs(val).toLocaleString()}` })
    else note = t('dailyops.live.week.delta', { delta: `${val > 0 ? '+' : '-'}${prefix}${Math.abs(val).toLocaleString()}`, pct: `${pct > 0 ? '+' : ''}${pct}` })
  }
  return (
    <div className="do-week-tile">
      <span>{label}</span>
      <b className={curr == null ? 'is-text' : undefined}>{curr == null ? 'N/A' : `${prefix}${Number(curr).toLocaleString()}`}</b>
      <small>{note}</small>
    </div>
  )
}

export default function DailyOps() {
  const routerNavigate = useNavigate()
  const { t, language } = useLanguage()
  const { activeCurrency, activeCountry, appSettings } = useSettings()
  const { branding } = useTenant()
  const { user, profile, isSuperAdmin } = useAuth()
  const [selectedDate, setSelectedDate] = useState(fmtDate(new Date()))
  const [loading, setLoading] = useState(true)
  const [failedSources, setFailedSources] = useState([])

  const [tyreRecords, setTyreRecords] = useState([])
  const [inspections, setInspections] = useState([])
  const [workOrders, setWorkOrders] = useState([])
  const [alerts, setAlerts] = useState([])
  const [accidents, setAccidents] = useState([])
  const [allTyres30, setAllTyres30] = useState([])
  const [capped, setCapped] = useState(false)
  const [loadedAt, setLoadedAt] = useState(null)

  const [queueSeverity, setQueueSeverity] = useState('All')
  const [queueLimit, setQueueLimit] = useState(12)
  const [actionItems, setActionItems] = useState([])
  const [actionStatus, setActionStatus] = useState('active')
  const [actionOwner, setActionOwner] = useState('All')
  const [actionSite, setActionSite] = useState('All')
  const [actionShift, setActionShift] = useState('All')
  const [myWork, setMyWork] = useState(true)
  const [actionSearch, setActionSearch] = useState('')
  const [actionSaving, setActionSaving] = useState('')
  const [actionError, setActionError] = useState('')
  const [workflowDialog, setWorkflowDialog] = useState(null)
  const [workflowReason, setWorkflowReason] = useState('')
  const [historyFor, setHistoryFor] = useState(null)
  const [historyRows, setHistoryRows] = useState([])
  const [historyLoading, setHistoryLoading] = useState(false)
  const [liveStatus, setLiveStatus] = useState('connecting')
  const [handovers, setHandovers] = useState([])
  const [handoverSummary, setHandoverSummary] = useState('')
  const [handoverSaving, setHandoverSaving] = useState(false)

  // Mockup UI state
  const [jobSearch, setJobSearch] = useState('')
  const [jobStatus, setJobStatus] = useState('')
  const [jobPriority, setJobPriority] = useState('')
  const [jobSite, setJobSite] = useState('')
  const [selectedJobId, setSelectedJobId] = useState(null)
  const [detailTab, setDetailTab] = useState('overview')
  const [exceptionTab, setExceptionTab] = useState('delays')
  const [lowerTab, setLowerTab] = useState('work')

  const fetchData = useCallback(async (date) => {
    setLoading(true)
    setFailedSources([])
    const { end: wEnd } = weekRange(date)
    const thirtyDaysAgo = addDays(date, -30)

    // Null-safe country scoping (the app-wide applyCountry convention): "All"
    // applies no predicate; a country keeps its own rows plus NULL-country rows.
    // work_orders / alerts / accidents / inspections / fitments are scoped
    // server-side; the paged tyre records carry a country column and are scoped
    // in memory too, so money on this page stays in a single currency.
    const scoped = Boolean(activeCountry && activeCountry !== 'All')
    const country = scoped ? activeCountry : 'All'
    const scopeRows = (rows) =>
      scoped ? rows.filter(r => r.country == null || r.country === activeCountry) : rows

    const [trRes, insRes, woRes, alRes, t30Res, actionsRes, accRes] = await Promise.allSettled([
      dailyOpsApi.listDailyTyreRecords({ thirtyDaysAgo, wEnd }),
      dailyOpsApi.listDailyInspections({ thirtyDaysAgo, wEnd, country }),
      dailyOpsApi.listDailyWorkOrders({ thirtyDaysAgo, wEnd, country }),
      dailyOpsApi.listDailyAlerts({ thirtyDaysAgo, wEnd, country }),
      dailyOpsApi.listDailyTyreFitments({ thirtyDaysAgo, date, country }),
      listActionItems({ country, limit: 1000 }),
      dailyOpsApi.listDailyAccidents({ thirtyDaysAgo, wEnd, country }),
    ])

    const sources = [
      ['tyre records', trRes], ['inspections', insRes], ['work orders', woRes], ['alerts', alRes],
      ['fitments', t30Res], ['operational actions', actionsRes], ['accidents', accRes],
    ]
    setFailedSources(sources.filter(([, r]) => r.status === 'rejected' || r.value?.error).map(([name]) => name))

    const ok = (r) => r.status === 'fulfilled' && r.value?.data ? r.value.data : []
    setTyreRecords(scopeRows(ok(trRes)))
    setInspections(scopeRows(ok(insRes)))
    setWorkOrders(ok(woRes))
    setAlerts(ok(alRes))
    setAccidents(ok(accRes))
    setAllTyres30(scopeRows(ok(t30Res)))
    setActionItems(actionsRes.status === 'fulfilled' && Array.isArray(actionsRes.value) ? actionsRes.value : [])
    setCapped(
      (woRes.status === 'fulfilled' && woRes.value.truncated === true) ||
      (alRes.status === 'fulfilled' && alRes.value.truncated === true),
    )
    setLoadedAt(new Date())
    setLoading(false)
  }, [activeCountry])

  useEffect(() => { fetchData(selectedDate) }, [selectedDate, fetchData])

  useEffect(() => subscribeToActionItems(
    () => listActionItems({ country: activeCountry, limit: 1000 }).then(setActionItems).catch(() => setLiveStatus('degraded')),
    (status) => setLiveStatus(status === 'SUBSCRIBED' ? 'live' : status === 'CHANNEL_ERROR' || status === 'TIMED_OUT' ? 'degraded' : 'connecting'),
  ), [activeCountry])

  useEffect(() => {
    listShiftHandovers({ site: actionSite }).then(setHandovers).catch(() => setHandovers([]))
  }, [actionSite])

  function navigate(dir) {
    const d = new Date(selectedDate + 'T00:00:00')
    d.setDate(d.getDate() + dir)
    setSelectedDate(fmtDate(d))
  }
  const retry = () => fetchData(selectedDate)
  const failed = (name) => failedSources.includes(name)

  // ── Day slices ─────────────────────────────────────────────────────────────
  const todayRecs = useMemo(() => onDay(tyreRecords, 'issue_date', selectedDate), [tyreRecords, selectedDate])
  const todayIns = useMemo(() => onDay(inspections, 'inspection_date', selectedDate), [inspections, selectedDate])
  const todayWO = useMemo(() => onDay(workOrders, 'created_at', selectedDate), [workOrders, selectedDate])
  const todayAlerts = useMemo(() => onDay(alerts, 'created_at', selectedDate), [alerts, selectedDate])

  const { start: thisWeekStart, end: thisWeekEnd } = useMemo(() => weekRange(selectedDate), [selectedDate])
  const { start: lastWeekStart, end: lastWeekEnd } = useMemo(() => prevWeek(selectedDate), [selectedDate])
  const thisWeekRecs = useMemo(() => inDayRange(tyreRecords, 'issue_date', thisWeekStart, thisWeekEnd), [tyreRecords, thisWeekStart, thisWeekEnd])
  const lastWeekRecs = useMemo(() => inDayRange(tyreRecords, 'issue_date', lastWeekStart, lastWeekEnd), [tyreRecords, lastWeekStart, lastWeekEnd])
  const thisWeekIns = useMemo(() => inDayRange(inspections, 'inspection_date', thisWeekStart, thisWeekEnd), [inspections, thisWeekStart, thisWeekEnd])
  const lastWeekIns = useMemo(() => inDayRange(inspections, 'inspection_date', lastWeekStart, lastWeekEnd), [inspections, lastWeekStart, lastWeekEnd])
  const thisWeekCrit = useMemo(() => thisWeekRecs.filter(r => r.risk_level === 'Critical').length, [thisWeekRecs])
  const lastWeekCrit = useMemo(() => lastWeekRecs.filter(r => r.risk_level === 'Critical').length, [lastWeekRecs])
  const thisWeekSpend = useMemo(() => tyreSpend(thisWeekRecs), [thisWeekRecs])
  const lastWeekSpend = useMemo(() => tyreSpend(lastWeekRecs), [lastWeekRecs])
  const todaySpend = useMemo(() => tyreSpend(todayRecs), [todayRecs])
  const todayCost = todaySpend.total
  const dailyBudget = useMemo(() => dailyBudgetFromTargets(readKpiTargets()), [])

  const priorityQueue = useMemo(
    () => buildPriorityQueue({ todayRecs, workOrders, tyreRecords, inspections, allTyres30, selectedDate }, t),
    [todayRecs, workOrders, selectedDate, tyreRecords, inspections, allTyres30, t],
  )

  const activityFeed = useMemo(() => {
    const events = []
    todayRecs.forEach(r => events.push({
      id: `tr-${r.id}`, time: r.created_at || r.issue_date, type: r.km_at_removal ? 'Removal' : 'New Fitment',
      asset: r.asset_no, site: r.site,
      detail: `${r.brand || t('dailyops.unknown')} | ${r.position || 'N/A'} | ${r.serial_number || t('dailyops.noSerial')}`,
    }))
    todayIns.forEach(r => {
      const tc = Array.isArray(r.tyre_conditions) ? r.tyre_conditions : (r.tyre_conditions ? Object.values(r.tyre_conditions) : [])
      const flagged = tc.filter(p => p && p.condition && p.condition !== 'Good').length
      events.push({
        id: `ins-${r.id}`, time: r.created_at || r.inspection_date, type: 'Inspection', asset: r.asset_no, site: r.site,
        detail: `${t('dailyops.activityFeed.inspectorLabel')} ${r.inspector || t('dailyops.na')} | ${t('dailyops.activityFeed.tyresLabel')} ${tc.length}${flagged ? t('dailyops.activityFeed.flaggedSuffix', { count: flagged }) : ''}`,
      })
    })
    todayAlerts.forEach(r => events.push({
      id: `al-${r.id}`, time: r.created_at, type: 'Alert', asset: r.asset_no, site: '',
      detail: r.message || r.alert_type || t('dailyops.activityFeed.alertRaised'),
    }))
    todayWO.forEach(r => events.push({
      id: `wo-${r.id}`, time: r.created_at, type: 'Work Order', asset: r.asset_no, site: r.site,
      detail: `${t('dailyops.activityFeed.woLabel')} ${r.work_order_no || r.id} | ${r.status} | ${t('dailyops.activityFeed.priorityLabel')} ${r.priority || t('dailyops.na')}`,
    }))
    return events.sort((a, b) => new Date(b.time) - new Date(a.time))
  }, [todayRecs, todayIns, todayAlerts, todayWO, t])

  const fleet = useMemo(
    () => fleetStatus({ todayRecs, todayIns, tyreRecords, allTyres30, selectedDate }),
    [todayRecs, todayIns, tyreRecords, allTyres30, selectedDate],
  )

  // ── Mockup shaping (pure, src/lib/dailyOpsView.js) ─────────────────────────
  const kpis = useMemo(
    () => headlineKpis({ tyreRecords, inspections, workOrders, accidents, selectedDate }),
    [tyreRecords, inspections, workOrders, accidents, selectedDate],
  )
  const progress = useMemo(() => shiftProgress(todayWO), [todayWO])
  const backlog = useMemo(() => jobBacklog(workOrders, selectedDate), [workOrders, selectedDate])
  const tat = useMemo(() => turnaround(workOrders, selectedDate), [workOrders, selectedDate])
  const share = useMemo(() => activityShare({
    activeCount: activeAssetsOn({ tyreRecords, inspections }, selectedDate).size, allTyres30,
  }), [tyreRecords, inspections, selectedDate, allTyres30])
  const sites = useMemo(() => siteBoard({ todayRecs, todayIns, todayWO }), [todayRecs, todayIns, todayWO])
  const jobs = useMemo(
    () => dispatchRows(workOrders, selectedDate, { search: jobSearch, status: jobStatus, priority: jobPriority, site: jobSite }),
    [workOrders, selectedDate, jobSearch, jobStatus, jobPriority, jobSite],
  )
  const jobSites = useMemo(() => uniqueSorted(workOrders.map((w) => w.site)), [workOrders])
  const selectedJob = useMemo(() => jobs.find((j) => j.id === selectedJobId) || jobs[0] || null, [jobs, selectedJobId])
  const nowIso = loadedAt ? loadedAt.toISOString() : null
  const queues = useMemo(
    () => exceptionQueues({ workOrders, alerts, actionItems, iso: selectedDate, now: nowIso }),
    [workOrders, alerts, actionItems, selectedDate, nowIso],
  )

  const upcomingWOs = useMemo(() => upcomingWorkOrders(workOrders, selectedDate), [workOrders, selectedDate])

  // ── Briefing exports ───────────────────────────────────────────────────────
  async function generatePDF() {
    try {
      await exportDailyOpsBriefingPdf(
        {
          date: fmtDisp(selectedDate),
          kpis: { tyreChanges: todayRecs.length, inspections: todayIns.length, workOrders: todayWO.length, alerts: todayAlerts.length, cost: todayCost },
          priorityQueue: priorityQueue.slice(0, 15).map(i => ({ severity: i.severity, type: i.type, asset: i.asset, description: i.description })),
          siteActivity: sites.map((s) => [s.site, s.tyres]).filter(([, c]) => c > 0),
        },
        {
          company: branding?.legal_name || branding?.display_name || appSettings?.company_name || 'TyrePulse',
          branding, currency: activeCurrency, filename: `DailyOps_${selectedDate}`,
        },
      )
    } catch (err) { setActionError(toUserMessage(err, t('dailyops.live.err.pdf'))) }
  }

  function printBriefing() {
    const win = window.open('', '_blank', 'width=900,height=700')
    if (!win) return
    win.document.write(buildBriefingHtml({
      dateLabel: fmtDisp(selectedDate),
      dateIso: selectedDate,
      summary: [
        ['Tyre Changes', todayRecs.length], ['Inspections', todayIns.length], ['Work Orders', todayWO.length],
        ['Alerts', todayAlerts.length], [`Cost (${activeCurrency})`, fmtMoney(todayCost)],
      ],
      queue: priorityQueue,
      sites: sites.map((s) => [s.site, s.tyres]).filter(([, c]) => c > 0),
      generatedAt: new Date().toLocaleString(),
    }))
    win.document.close()
    win.print()
  }

  // ── Operational work (action_items) ───────────────────────────────────────
  const { Critical: critCount, High: highCount } = queueCounts(priorityQueue)
  const visibleQueue = queueSeverity === 'All' ? priorityQueue : priorityQueue.filter((i) => i.severity === queueSeverity)
  const actionOwners = uniqueSorted(actionItems.map((i) => i.assigned_to))
  const actionSites = uniqueSorted(actionItems.map((i) => i.site))
  const actionShifts = uniqueSorted(actionItems.map((i) => i.shift_id))
  const coreFailedCount = failedSources.filter((s) => !['operational actions', 'accidents'].includes(s)).length
  const actionsFailed = failed('operational actions')
  const visibleActions = filterActionItems(
    actionItems,
    { status: actionStatus, owner: actionOwner, site: actionSite, shift: actionShift, myWork, selectedDate, search: actionSearch },
    { userId: user?.id, names: [profile?.full_name, profile?.username, profile?.employee_id] },
  )
  const nowMs = Date.now()
  const workKpis = actionKpis(actionItems, selectedDate, nowMs)
  const openVisibleCount = visibleActions.filter(isActiveAction).length
  const canApprove = isSuperAdmin || ['Admin', 'Manager', 'Supervisor'].includes(profile?.role)

  const exportStamp = reportFileName('Daily Operations', selectedDate)
  const exportUpcoming = (kind) => {
    const rows = upcomingWOs.map((wo) => ({
      scheduled_date: String(wo.scheduled_date || '').slice(0, 10), asset_no: wo.asset_no || 'N/A',
      work_order_no: wo.work_order_no || String(wo.id || '').slice(0, 8), status: wo.status || 'N/A',
      priority: wo.priority || 'N/A', site: wo.site || 'N/A',
    }))
    const keys = ['scheduled_date', 'asset_no', 'work_order_no', 'status', 'priority', 'site']
    const headers = ['Date', 'Asset', 'WO No.', 'Status', 'Priority', 'Site']
    const file = reportFileName('Daily Operations Upcoming Work Orders', selectedDate)
    if (kind === 'excel') return exportToExcel(rows, keys, headers, file, 'Upcoming')
    return exportToPdf(rows, keys.map((key, i) => ({ key, header: headers[i] })), 'Daily Operations: Upcoming Work Orders (next 7 days)', file, 'landscape')
  }
  const exportJobs = (kind) => {
    const rows = jobs.map((j) => ({
      ref: j.ref, asset: j.asset || 'N/A', site: j.site || 'N/A', status: j.status, priority: j.priorityLabel,
      opened: j.opened ? fmtShort(j.opened) : 'N/A', target: j.target || 'N/A',
      delay: j.delayed ? `${j.delayDays} days` : 'On schedule',
    }))
    const keys = ['ref', 'asset', 'site', 'status', 'priority', 'opened', 'target', 'delay']
    const headers = ['Job', 'Asset', 'Site', 'Status', 'Priority', 'Opened', 'Target', 'Delay']
    const file = `${exportStamp} Dispatch Board`
    if (kind === 'excel') return exportToExcel(rows, keys, headers, file, 'Dispatch')
    return exportToPdf(rows, keys.map((key, i) => ({ key, header: headers[i] })), 'Daily Operations: Dispatch and jobs', file, 'landscape')
  }
  const exportActions = (kind) => {
    const rows = visibleActions.map((item) => ({
      title: item.title || 'N/A', severity: item.severity || 'N/A',
      status: item.status ? item.status.replaceAll('_', ' ') : 'N/A', asset_no: item.asset_no || 'N/A',
      assigned_to: item.assigned_to || 'Unassigned', site: item.site || 'N/A', due_date: item.due_date || 'N/A',
      sla_due_at: item.sla_due_at ? new Date(item.sla_due_at).toLocaleString() : 'N/A',
      sla: isSlaBreached(item, nowMs) ? 'Breached' : item.sla_due_at ? 'Within SLA' : 'N/A',
    }))
    const keys = ['title', 'severity', 'status', 'asset_no', 'assigned_to', 'site', 'due_date', 'sla_due_at', 'sla']
    const headers = ['Action', 'Severity', 'Status', 'Asset', 'Owner', 'Site', 'Due', 'SLA due', 'SLA state']
    const file = `${exportStamp} Operational Work`
    if (kind === 'excel') return exportToExcel(rows, keys, headers, file, 'Operational Work')
    return exportToPdf(rows, keys.map((key, i) => ({ key, header: headers[i] })), 'Daily Operations: Operational Work', file, 'landscape')
  }

  async function transitionAction(item, status, options = {}) {
    setActionSaving(item.id)
    setActionError('')
    try {
      const updated = await transitionActionItem(item.id, status, {
        reason: options.reason,
        approvalNote: options.approvalNote,
        resolution: status === 'resolved' ? (options.reason || item.resolution || `Completed from Daily Operations on ${selectedDate}`) : item.resolution,
      })
      setActionItems((rows) => rows.map((row) => row.id === item.id ? updated : row))
    } catch (err) {
      setActionError(toUserMessage(err, t('dailyops.live.err.update')))
    } finally {
      setActionSaving('')
    }
  }
  function openTransition(item, status, label) {
    setWorkflowReason('')
    setWorkflowDialog({ item, status, label })
  }
  async function confirmTransition() {
    if (!workflowDialog || !workflowReason.trim()) return
    await transitionAction(workflowDialog.item, workflowDialog.status, { reason: workflowReason.trim(), approvalNote: workflowReason.trim() })
    setWorkflowDialog(null)
  }
  async function openHistory(item) {
    setHistoryFor(item)
    setHistoryRows([])
    setHistoryLoading(true)
    try { setHistoryRows(await listActionItemHistory(item.id)) }
    catch (err) { setActionError(toUserMessage(err, t('dailyops.live.err.history'))) }
    finally { setHistoryLoading(false) }
  }
  async function createHandover() {
    setHandoverSaving(true)
    setActionError('')
    try {
      const activeIds = visibleActions.filter(isActiveAction).map((item) => item.id)
      const created = await submitShiftHandover({ country: activeCountry, site: actionSite, shiftId: actionShift === 'All' ? null : actionShift, summary: handoverSummary, actionItemIds: activeIds })
      setHandovers((rows) => [created, ...rows])
      setHandoverSummary('')
    } catch (err) { setActionError(toUserMessage(err, t('dailyops.live.err.handoverSubmit'))) }
    finally { setHandoverSaving(false) }
  }
  async function acceptHandover(handover) {
    try {
      const row = await reviewShiftHandover(handover.id, true)
      setHandovers((all) => all.map((h) => h.id === handover.id ? { ...h, ...row } : h))
    } catch (err) { setActionError(toUserMessage(err, t('dailyops.live.err.handoverAccept'))) }
  }

  // ── Tables ─────────────────────────────────────────────────────────────────
  const jobColumns = [
    { key: 'ref', header: t('dailyops.live.col.job'), cell: (r) => <span className="do-job-ref"><i className={`do-dot ${r.delayed ? 'bad' : (STATUS_TONE[r.status] || 'muted')}`} aria-hidden="true" />{r.ref}</span> },
    { key: 'asset', header: t('dailyops.live.col.asset'), cell: (r) => r.asset || NA },
    { key: 'site', header: t('dailyops.live.col.site'), cell: (r) => r.site || NA },
    { key: 'workType', header: t('dailyops.live.col.type'), cell: (r) => r.workType || NA },
    { key: 'target', header: t('dailyops.live.col.target'), sortValue: (r) => r.target || '', cell: (r) => (r.target ? fmtShort(r.target) : NA) },
    { key: 'status', header: t('dailyops.live.col.status'), cell: (r) => <span className={`cc-pill ${STATUS_TONE[r.status] || 'muted'}`}>{r.status}</span> },
    { key: 'delayDays', header: t('dailyops.live.col.delay'), numeric: true, cell: (r) => (r.delayed ? <span className="do-late">+{r.delayDays} d</span> : <span className="cc-na">{t('dailyops.live.col.onTime')}</span>) },
    { key: 'priority', header: t('dailyops.live.col.priority'), sortValue: (r) => ['critical', 'high', 'medium', 'low', 'unset'].indexOf(r.priority), cell: (r) => <span className={`cc-pill ${PRIORITY_TONE[r.priority]}`}>{r.priorityLabel}</span> },
  ]
  const upcomingColumns = [
    { key: 'scheduled_date', header: t('dailyops.upcoming.columns.date'), cell: (r) => fmtShort(r.scheduled_date) },
    { key: 'asset_no', header: t('dailyops.upcoming.columns.asset'), cell: (r) => r.asset_no || NA },
    { key: 'work_order_no', header: t('dailyops.upcoming.columns.woNo'), cell: (r) => r.work_order_no || String(r.id || '').slice(0, 8) },
    { key: 'status', header: t('dailyops.upcoming.columns.status'), cell: (r) => <span className="cc-pill muted">{r.status || 'N/A'}</span> },
    { key: 'priority', header: t('dailyops.upcoming.columns.priority'), cell: (r) => r.priority || NA },
    { key: 'site', header: t('dailyops.upcoming.columns.site'), cell: (r) => r.site || NA },
  ]

  const exceptionTabs = [
    { key: 'delays', label: t('dailyops.live.exc.delays'), count: queues.delays.length, countTone: queues.delays.length ? 'red' : '' },
    { key: 'breakdowns', label: t('dailyops.live.exc.breakdowns'), count: queues.breakdowns.length },
    { key: 'sla', label: t('dailyops.live.exc.sla'), count: actionsFailed ? null : queues.sla.length },
    { key: 'alerts', label: t('dailyops.live.exc.alerts'), count: failed('alerts') ? null : queues.alerts.length },
  ]
  const exceptionList = queues[exceptionTab] || []
  const exceptionFailed = (exceptionTab === 'sla' && actionsFailed) || (exceptionTab === 'alerts' && failed('alerts'))
    || (['delays', 'breakdowns'].includes(exceptionTab) && failed('work orders'))
  const EXCEPTION_EMPTY = {
    delays: t('dailyops.live.exc.emptyDelays'),
    breakdowns: t('dailyops.live.exc.emptyBreakdowns'),
    sla: t('dailyops.live.exc.emptySla'),
    alerts: t('dailyops.live.exc.emptyAlerts'),
  }

  const wkFail = failed('work orders')
  const loadingFirst = loading && !loadedAt
  const kv = (v) => (loadingFirst ? null : v)
  const liveLabel = liveStatus === 'live' ? t('dailyops.live.live.live') : liveStatus === 'degraded' ? t('dailyops.live.live.paused') : t('dailyops.live.live.connecting')
  const SOURCE_LABEL = {
    'tyre records': t('dailyops.live.source.tyreRecords'), inspections: t('dailyops.live.source.inspections'), 'work orders': t('dailyops.live.source.workOrders'), alerts: t('dailyops.live.source.alerts'),
    fitments: t('dailyops.live.source.fitments'), 'operational actions': t('dailyops.live.source.actions'), accidents: t('dailyops.live.source.accidents'),
  }
  const PRIO_LABEL = { All: t('dailyops.live.prio.all'), Critical: t('dailyops.live.prio.critical'), High: t('dailyops.live.prio.high'), Medium: t('dailyops.live.prio.medium'), Low: t('dailyops.live.prio.low') }

  return (
    <div className="cc do-page">
      <header className="do-head">
        <div className="do-head-art do-art-dark" style={{ backgroundImage: 'url(/dashboard/hero-dailyops-dark.webp)' }} aria-hidden="true" />
        <div className="do-head-art do-art-light" style={{ backgroundImage: 'url(/dashboard/hero-dailyops-light.webp)' }} aria-hidden="true" />
        <div className="do-head-copy">
          {/* No page breadcrumb: the shell draws the one trail (it was shown
              twice in Arabic, where this nav's label is translated). */}
          <h1>{t('dailyops.header.title')}</h1>
          <p>{t('dailyops.live.head.intro', { date: fmtDisp(selectedDate, language === 'ar' ? 'ar' : 'en-GB') })}</p>
        </div>
        <div className="do-head-actions">
          <div className="do-datebar" role="group" aria-label={t('dailyops.live.head.dateAria')}>
            <button type="button" className="cc-icon-btn" onClick={() => navigate(-1)} aria-label={t('dailyops.live.head.prevDay')}><ChevronLeft size={15} /></button>
            <button type="button" className="cc-btn-ghost" onClick={() => setSelectedDate(fmtDate(new Date()))}>{t('dailyops.header.today')}</button>
            <button type="button" className="cc-icon-btn" onClick={() => navigate(1)} aria-label={t('dailyops.live.head.nextDay')}><ChevronRight size={15} /></button>
            <input type="date" className="cc-select do-date" value={selectedDate} onChange={e => e.target.value && setSelectedDate(e.target.value)} aria-label={t('dailyops.live.head.dateAria')} />
          </div>
          <div className="do-btnrow">
            <button type="button" className="cc-btn-primary" onClick={retry} disabled={loading}>
              <RefreshCw size={14} className={loading ? 'animate-spin' : ''} aria-hidden="true" /> {t('dailyops.live.head.refresh')}
            </button>
            <Link className="cc-btn-ghost" to="/dispatch"><Navigation size={14} aria-hidden="true" /> {t('dailyops.live.head.dispatch')}</Link>
            <Link className="cc-btn-ghost" to="/workshop-live"><ArrowLeftRight size={14} aria-hidden="true" /> {t('dailyops.live.head.reassign')}</Link>
            {/* One primary, two secondary; the rest live in two menus. */}
            <ActionMenu
              label={t('dailyops.live.head.more')}
              className="cc-btn-ghost"
              bare
              items={[
                { label: t('dailyops.live.head.escalate'), icon: Siren, onClick: () => routerNavigate('/action-center') },
                { label: t('dailyops.live.head.shareTv'), icon: MonitorPlay, onClick: () => routerNavigate('/report-sharing') },
              ]}
            />
            <ActionMenu
              label={t('common.export')}
              icon={Download}
              className="cc-btn-ghost"
              bare
              disabled={loading}
              items={[
                { label: t('dailyops.header.pdf'), icon: FileText, onClick: generatePDF },
                { label: t('dailyops.header.printBriefing'), icon: Printer, onClick: printBriefing },
              ]}
            />
          </div>
        </div>
      </header>

      {!loading && coreFailedCount === 5 && (
        <div className="cc-card do-banner bad" role="alert">
          <AlertTriangle size={16} aria-hidden="true" />
          <div>{t('dailyops.live.banner.allFailed')}</div>
          <button type="button" className="cc-btn" onClick={retry}>{t('dailyops.live.banner.retryAll')}</button>
        </div>
      )}
      {!loading && failedSources.length > 0 && coreFailedCount < 5 && (
        <div className="cc-card do-banner warn" role="status">
          <AlertTriangle size={16} aria-hidden="true" />
          <div>{t('dailyops.live.banner.partial', { sources: failedSources.map((s) => SOURCE_LABEL[s] || s).join(', ') })}</div>
          <button type="button" className="cc-btn" onClick={retry}>{t('dailyops.live.banner.retryAll')}</button>
        </div>
      )}
      {activeCountry === 'All' && (
        <div className="cc-card do-banner info" role="note">
          <AlertTriangle size={16} aria-hidden="true" />
          <div>{t('dailyops.live.banner.allCountries')}</div>
        </div>
      )}
      {capped && (
        <div className="cc-card do-banner warn" role="status">
          <AlertTriangle size={16} aria-hidden="true" />
          <div>{t('dailyops.live.banner.capped')}</div>
        </div>
      )}

      {/* KPI strip */}
      <div className="cc-kpis do-kpis">
        <Kpi icon={Truck} tone="t-neutral" loading={loadingFirst} value={kv(kpis.activeVehicles.value)}
          display={failed('tyre records') && failed('inspections') ? 'N/A' : undefined}
          label={t('dailyops.live.kpi.activeVehicles')} trend={kpis.activeVehicles.trend}
          title={t('dailyops.live.kpi.activeVehiclesTip')} />
        <Kpi icon={PlayCircle} tone="t-neutral" loading={loadingFirst} value={kv(kpis.jobsInProgress.value)}
          display={wkFail ? 'N/A' : undefined}
          label={<>{t('dailyops.live.kpi.jobsInProgress')}<small className="do-kpi-sub">{t('dailyops.live.kpi.jobsInProgressSub', { count: fmtInt(kpis.workOrdersOpened.value) })}</small></>}
          onClick={() => setJobStatus('In Progress')}
          title={t('dailyops.live.kpi.jobsInProgressTip')} />
        <Kpi icon={AlertOctagon} tone={kpis.delayedJobs.value > 0 ? 't-red' : 't-neutral'} loading={loadingFirst} value={kv(kpis.delayedJobs.value)}
          display={wkFail ? 'N/A' : undefined} label={t('dailyops.live.kpi.delayedJobs')} danger={kpis.delayedJobs.value > 0}
          onClick={() => { setJobStatus('delayed'); setExceptionTab('delays') }}
          title={t('dailyops.live.kpi.delayedJobsTip')} />
        <Kpi icon={AlertTriangle} tone={kpis.incidents.value > 0 ? 't-amber' : 't-neutral'} loading={loadingFirst} value={kv(kpis.incidents.value)}
          display={failed('accidents') ? 'N/A' : undefined} label={t('dailyops.live.kpi.incidents')} trend={kpis.incidents.trend} goodWhenUp={false}
          to="/accidents" title={t('dailyops.live.kpi.incidentsTip')} />
        <Kpi icon={CheckCircle2} tone="t-neutral" loading={loadingFirst}
          display={wkFail ? 'N/A' : fmtPct(kpis.onTime.value)}
          label={<>{t('dailyops.live.kpi.onTime')}<small className="do-kpi-sub">{kpis.onTime.judged ? t('dailyops.live.kpi.onTimeSub', { count: fmtInt(kpis.onTime.judged) }) : t('dailyops.live.kpi.onTimeNone')}</small></>}
          title={t('dailyops.live.kpi.onTimeTip')} />
      </div>

      {/* Workshop Status summary (renders nothing unless the caller may view Workshop Status) */}
      <DailyOpsWorkshopStrip country={activeCountry} />

      {/* Row 1: location, operations overview, job details */}
      <div className="do-grid">
        <Card area="do-a-map" title={t('dailyops.live.map.title')} sub={t('dailyops.live.map.sub')}
          action={<ViewAll to="/gps-tracking" label={t('dailyops.live.map.gps')} />}>
          <div className="do-map">
            <div className="do-map-note">
              <MapPin size={18} aria-hidden="true" />
              <div><b>{t('dailyops.live.map.noGpsTitle')}</b> {t('dailyops.live.map.noGpsBody')}</div>
            </div>
            {loadingFirst ? <div className="cc-skel" style={{ height: 160 }} />
              : coreFailedCount === 5 ? <Failed what={t('dailyops.live.what.siteActivity')} onRetry={retry} />
                : sites.length === 0 ? <div className="cc-empty">{t('dailyops.live.map.empty')}</div>
                  : (
                    <ul className="do-sites" aria-label={t('dailyops.live.map.aria')}>
                      {sites.slice(0, 8).map((s) => (
                        <li key={s.site}>
                          <span className="do-site-name"><Building2 size={13} aria-hidden="true" />{s.site}</span>
                          <span className="do-site-bar" aria-hidden="true"><i style={{ width: `${Math.max(6, (s.total / sites[0].total) * 100)}%` }} /></span>
                          <span className="do-site-num" title={t('dailyops.live.map.siteTip', { tyres: s.tyres, inspections: s.inspections, jobs: s.workOrders })}>{s.total}</span>
                        </li>
                      ))}
                    </ul>
                  )}
            <div className="do-map-legend">
              <div><i className="do-dot good" />{t('dailyops.live.map.activeToday')}<b>{fmtInt(fleet.active)}</b></div>
              <div><i className="do-dot bad" />{t('dailyops.live.map.critical')}<b>{fmtInt(fleet.critical)}</b></div>
              <div><i className="do-dot muted" />{t('dailyops.live.map.dormant')}<b>{fmtInt(fleet.dormant)}</b></div>
            </div>
          </div>
        </Card>

        <Card area="do-a-ops" title={t('dailyops.live.ops.title')}
          sub={loadedAt ? t('dailyops.live.ops.updated', { time: fmtTime(loadedAt) }) : t('dailyops.live.ops.loading')}
          action={<span className={`do-live ${liveStatus}`}><i aria-hidden="true" />{liveLabel}</span>}>
          <div className="do-ops">
            <div className="do-ops-cell">
              <h3>{t('dailyops.live.ops.shiftProgress')}</h3>
              {loadingFirst ? <div className="cc-skel" style={{ height: 120 }} />
                : wkFail ? <Failed what={t('dailyops.live.what.todaysJobs')} onRetry={retry} />
                  : progress.total === 0 ? <div className="cc-empty">{t('dailyops.live.ops.noJobsToday')}</div>
                    : (
                      <>
                        <Donut total={progress.total} centerLabel={t('dailyops.live.ops.jobsToday')} segments={[
                          { label: t('dailyops.live.ops.completed'), count: progress.completed, color: 'var(--cc-green)' },
                          { label: t('dailyops.live.ops.inProgress'), count: progress.inProgress, color: 'var(--cc-blue)' },
                          { label: t('dailyops.live.ops.pending'), count: progress.pending, color: 'var(--cc-amber)' },
                          { label: t('dailyops.live.ops.cancelled'), count: progress.cancelled, color: 'var(--cc-red)' },
                        ]} />
                        <p className="do-foot">{progress.pct == null ? t('dailyops.live.ops.completionNa') : t('dailyops.live.ops.completionPct', { pct: progress.pct })}</p>
                      </>
                    )}
            </div>
            <div className="do-ops-cell">
              <h3>{t('dailyops.live.ops.backlog')}</h3>
              {loadingFirst ? <div className="cc-skel" style={{ height: 120 }} />
                : wkFail ? <Failed what={t('dailyops.live.what.jobBacklog')} onRetry={retry} />
                  : (
                    <>
                      <div className="do-big"><Briefcase size={18} aria-hidden="true" /><b>{fmtInt(backlog.total)}</b><span>{t('dailyops.live.ops.backlogNote')}</span></div>
                      <div className="do-prio-bars" aria-label={t('dailyops.live.ops.backlogAria')}>
                        {[['critical', t('dailyops.live.prio.critical'), backlog.critical, 'var(--cc-red)'], ['high', t('dailyops.live.prio.high'), backlog.high, 'var(--cc-orange)'], ['medium', t('dailyops.live.prio.medium'), backlog.medium, 'var(--cc-amber)'], ['low', t('dailyops.live.prio.low'), backlog.low, 'var(--cc-green)'], ['unset', t('dailyops.live.prio.unset'), backlog.unset, 'var(--cc-ink-3)']].map(([id, l, n, c]) => (
                          <div key={id} className="do-prio">
                            <span className="do-prio-track"><i style={{ height: `${backlog.total ? Math.max(4, (n / backlog.total) * 100) : 0}%`, background: c }} /></span>
                            <small>{l}</small><b>{fmtInt(n)}</b>
                          </div>
                        ))}
                      </div>
                    </>
                  )}
            </div>
            <div className="do-ops-cell">
              <h3>{t('dailyops.live.ops.turnaround')}</h3>
              {loadingFirst ? <div className="cc-skel" style={{ height: 60 }} /> : (
                <>
                  {(() => { const v = wkFail ? 'N/A' : fmtHours(tat.hours); return <div className="do-big"><Timer size={18} aria-hidden="true" /><b className={isTextState(v) ? 'is-text' : undefined}>{v}</b></div> })()}
                  <p className="do-foot">{wkFail ? t('dailyops.live.ops.woFailed') : tat.n ? `${tat.n === 1 ? t('dailyops.live.ops.tatOne', { count: tat.n }) : t('dailyops.live.ops.tatMany', { count: tat.n })}${tat.trend != null ? t('dailyops.live.ops.tatTrend', { trend: `${tat.trend > 0 ? '+' : ''}${tat.trend}` }) : ''}` : t('dailyops.live.ops.tatNone')}</p>
                </>
              )}
            </div>
            <div className="do-ops-cell">
              <h3>{t('dailyops.live.ops.fleetActivity')}</h3>
              {loadingFirst ? <div className="cc-skel" style={{ height: 60 }} /> : (
                <>
                  {(() => { const v = fmtPct(share.pct); return <div className="do-big"><Gauge size={18} aria-hidden="true" /><b className={isTextState(v) ? 'is-text' : undefined}>{v}</b></div> })()}
                  <p className="do-foot">{share.pct == null ? t('dailyops.live.ops.shareNone') : t('dailyops.live.ops.shareNote', { known: fmtInt(share.known) })}</p>
                </>
              )}
            </div>
          </div>
        </Card>

        <Card area="do-a-detail" title={t('dailyops.live.detail.title')} sub={selectedJob ? t('dailyops.live.detail.sub') : undefined}>
          {loadingFirst ? <div className="cc-skel" style={{ height: 260 }} />
            : wkFail ? <Failed what={t('dailyops.live.what.jobs')} onRetry={retry} />
              : !selectedJob ? <div className="cc-empty">{t('dailyops.live.detail.empty')}</div>
                : (
                  <div className="do-detail">
                    <div className="do-detail-head">
                      <VehicleThumb row={{ asset_no: selectedJob.asset }} size="lg" />
                      <div className="do-detail-id">
                        <b>{selectedJob.ref}</b>
                        <span className={`cc-pill ${selectedJob.delayed ? 'bad' : (STATUS_TONE[selectedJob.status] || 'muted')}`}>{selectedJob.delayed ? t('dailyops.live.detail.delayed') : selectedJob.status}</span>
                        <small><MapPin size={12} aria-hidden="true" /> {selectedJob.asset || t('dailyops.live.detail.noAsset')} | {selectedJob.site || t('dailyops.live.detail.noSite')}</small>
                      </div>
                    </div>
                    <Tabs variant="line" label={t('dailyops.live.detail.tabsAria')} value={detailTab} onChange={setDetailTab}
                      tabs={[{ key: 'overview', label: t('dailyops.live.detail.overview') }, { key: 'timeline', label: t('dailyops.live.detail.timeline') }]} />
                    {detailTab === 'overview' ? (
                      <>
                        <div className="do-detail-tiles">
                          <div><span>{t('dailyops.live.detail.target')}</span><b>{selectedJob.target ? fmtShort(selectedJob.target) : t('dailyops.live.detail.notSet')}</b>{selectedJob.delayed && <em>{t('dailyops.live.detail.plusDays', { count: selectedJob.delayDays })}</em>}</div>
                          <div><span>{t('dailyops.live.detail.opened')}</span><b>{selectedJob.opened ? fmtShort(selectedJob.opened) : 'N/A'}</b><small>{selectedJob.opened ? fmtTime(selectedJob.opened) : ''}</small></div>
                        </div>
                        <dl className="do-dl">
                          <dt>{t('dailyops.live.detail.priority')}</dt><dd><span className={`cc-pill ${PRIORITY_TONE[selectedJob.priority]}`}>{selectedJob.priorityLabel}</span></dd>
                          <dt>{t('dailyops.live.detail.jobType')}</dt><dd>{selectedJob.workType || t('dailyops.live.detail.notRecorded')}</dd>
                          <dt>{t('dailyops.live.detail.status')}</dt><dd>{selectedJob.status}</dd>
                          <dt>{t('dailyops.live.detail.completed')}</dt><dd>{selectedJob.completed ? fmtShort(selectedJob.completed) : t('dailyops.live.detail.notYet')}</dd>
                          <dt>{t('dailyops.live.detail.driverEta')}</dt><dd className="cc-na">{t('dailyops.live.detail.noTrip')}</dd>
                        </dl>
                      </>
                    ) : (
                      <ol className="do-tl">
                        {jobTimeline(selectedJob, selectedDate).map((e) => (
                          <li key={e.key}><i className={`do-dot ${e.tone}`} aria-hidden="true" /><span>{e.at ? `${fmtShort(e.at)}${String(e.at).length > 10 ? ` ${fmtTime(e.at)}` : ''}` : t('dailyops.live.detail.pending')}</span><b>{e.label}</b><small>{e.note}</small></li>
                        ))}
                      </ol>
                    )}
                    <div className="do-detail-actions">
                      <Link className="cc-btn-primary" to="/work-orders"><Wrench size={14} aria-hidden="true" /> {t('dailyops.live.detail.openWo')}</Link>
                      <Link className="cc-btn-ghost" to="/action-center"><Siren size={14} aria-hidden="true" /> {t('dailyops.live.head.escalate')}</Link>
                    </div>
                  </div>
                )}
        </Card>
      </div>

      {/* Row 2: dispatch board + exception queues */}
      <div className="do-grid2">
        <Card title={t('dailyops.live.dispatch.title')} sub={t('dailyops.live.dispatch.sub')}
          action={(
            <div className="do-mini-actions">
              <button type="button" className="cc-btn-ghost" onClick={() => exportJobs('excel')} disabled={!jobs.length}><Download size={13} aria-hidden="true" /> {t('dailyops.live.common.excel')}</button>
              <button type="button" className="cc-btn-ghost" onClick={() => exportJobs('pdf')} disabled={!jobs.length}><FileText size={13} aria-hidden="true" /> {t('dailyops.live.common.pdf')}</button>
            </div>
          )}>
          <div className="cc-filters do-filters">
            <label className="cc-search"><Search size={14} aria-hidden="true" /><span className="sr-only">{t('dailyops.live.dispatch.searchSr')}</span>
              <input type="search" value={jobSearch} onChange={(e) => setJobSearch(e.target.value)} placeholder={t('dailyops.live.dispatch.searchPh')} /></label>
            <select className="cc-select" aria-label={t('dailyops.live.dispatch.statusAria')} value={jobStatus} onChange={(e) => setJobStatus(e.target.value)}>
              <option value="">{t('dailyops.live.dispatch.allStatus')}</option><option value="delayed">{t('dailyops.live.detail.delayed')}</option>
              {WO_STATUSES.map((s) => <option key={s} value={s}>{s}</option>)}
            </select>
            <select className="cc-select" aria-label={t('dailyops.live.dispatch.priorityAria')} value={jobPriority} onChange={(e) => setJobPriority(e.target.value)}>
              <option value="">{t('dailyops.live.dispatch.allPriorities')}</option><option value="critical">{t('dailyops.live.prio.critical')}</option><option value="high">{t('dailyops.live.prio.high')}</option><option value="medium">{t('dailyops.live.prio.medium')}</option><option value="low">{t('dailyops.live.prio.low')}</option><option value="unset">{t('dailyops.live.prio.unset')}</option>
            </select>
            <select className="cc-select" aria-label={t('dailyops.live.dispatch.siteAria')} value={jobSite} onChange={(e) => setJobSite(e.target.value)}>
              <option value="">{t('dailyops.live.dispatch.allSites')}</option>{jobSites.map((s) => <option key={s} value={s}>{s}</option>)}
            </select>
          </div>
          <KitTable
            columns={jobColumns}
            rows={jobs}
            loading={loadingFirst}
            error={wkFail ? t('dailyops.live.dispatch.error') : null}
            onRetry={retry}
            getRowId={(r) => String(r.id)}
            onRowClick={(r) => { setSelectedJobId(r.id); setDetailTab('overview') }}
            initialPageSize={10}
            empty={jobSearch || jobStatus || jobPriority || jobSite ? t('dailyops.live.dispatch.emptyFiltered') : t('dailyops.live.dispatch.empty')}
          />
        </Card>

        <Card title={t('dailyops.live.exc.title')} sub={t('dailyops.live.exc.sub')} action={<ViewAll to="/action-center" label={t('dailyops.live.exc.actionCenter')} />}>
          <Tabs label={t('dailyops.live.exc.title')} value={exceptionTab} onChange={setExceptionTab} tabs={exceptionTabs} />
          <div className="do-exc">
            {loadingFirst ? <div className="cc-skel" style={{ height: 200 }} />
              : exceptionFailed ? <Failed what={t('dailyops.live.what.thisQueue')} onRetry={retry} />
                : exceptionList.length === 0 ? <div className="cc-empty">{EXCEPTION_EMPTY[exceptionTab]}</div>
                  : (
                    <ul className="do-exc-list">
                      {exceptionList.slice(0, 8).map((e) => (
                        <li key={e.id}>
                          <i className={`do-exc-ic ${e.tone}`} aria-hidden="true"><AlertTriangle size={13} /></i>
                          <div><b>{e.ref}</b><span className={`do-exc-title ${e.tone}`}>{e.title}</span><small>{e.detail}</small></div>
                          <time>{e.when}</time>
                        </li>
                      ))}
                      {exceptionList.length > 8 && <li className="do-exc-more">{t('dailyops.live.exc.more', { count: fmtInt(exceptionList.length - 8) })}</li>}
                    </ul>
                  )}
          </div>
          <p className="do-foot">{t('dailyops.live.exc.checkins')}</p>
        </Card>
      </div>

      {/* Lower tabs: every capability of the previous board */}
      <Card className="do-lower">
        <Tabs label={t('dailyops.live.lower.aria')} value={lowerTab} onChange={setLowerTab} tabs={[
          { key: 'work', label: t('dailyops.live.lower.work'), count: actionsFailed ? null : workKpis.active },
          { key: 'handover', label: t('dailyops.live.lower.handover') },
          { key: 'queue', label: t('dailyops.priorityQueue.title'), count: priorityQueue.length, countTone: critCount ? 'red' : '' },
          { key: 'activity', label: t('dailyops.activityFeed.title'), count: activityFeed.length },
          { key: 'week', label: t('dailyops.live.lower.week') },
          { key: 'upcoming', label: t('dailyops.live.lower.upcoming'), count: upcomingWOs.length },
        ]} />

        {actionError && <p role="alert" className="do-error">{actionError}</p>}

        {lowerTab === 'work' && (
          <section aria-labelledby="daily-work-heading" className="do-section">
            <div className="do-section-head">
              <div>
                <h2 id="daily-work-heading">{t('dailyops.live.work.title')}</h2>
                <p>{t('dailyops.live.work.intro')}</p>
              </div>
              <span role="status" className={`do-live ${liveStatus}`}><i aria-hidden="true" />{liveLabel}</span>
            </div>
            <div className="cc-filters do-filters">
              <button type="button" onClick={() => setMyWork((v) => !v)} aria-pressed={myWork} className={myWork ? 'cc-btn-primary' : 'cc-btn-ghost'}><User size={14} aria-hidden="true" />{t('dailyops.live.work.myWork')}</button>
              <select className="cc-select" value={actionStatus} onChange={(e) => setActionStatus(e.target.value)} aria-label={t('dailyops.live.work.statusAria')}>
                <option value="active">{t('dailyops.live.work.active')}</option><option value="overdue">{t('dailyops.live.work.overdue')}</option><option value="resolved">{t('dailyops.live.work.resolved')}</option><option value="all">{t('dailyops.live.work.all')}</option>
              </select>
              <select className="cc-select" value={actionOwner} onChange={(e) => setActionOwner(e.target.value)} aria-label={t('dailyops.live.work.ownerAria')}>
                <option value="All">{t('dailyops.live.work.allOwners')}</option>{actionOwners.map((o) => <option key={o} value={o}>{o}</option>)}
              </select>
              <select className="cc-select" value={actionSite} onChange={(e) => setActionSite(e.target.value)} aria-label={t('dailyops.live.work.siteAria')}>
                <option value="All">{t('dailyops.live.work.allSites')}</option>{actionSites.map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
              <select className="cc-select" value={actionShift} onChange={(e) => setActionShift(e.target.value)} aria-label={t('dailyops.live.work.shiftAria')}>
                <option value="All">{t('dailyops.live.work.allShifts')}</option>{actionShifts.map((s) => <option key={s} value={s}>{s}</option>)}
              </select>
              <label className="cc-search"><Search size={14} aria-hidden="true" /><span className="sr-only">{t('dailyops.live.work.searchSr')}</span>
                <input id="dailyops-action-search" type="search" value={actionSearch} onChange={(e) => setActionSearch(e.target.value)} placeholder={t('dailyops.live.work.searchPh')} /></label>
              <button type="button" className="cc-btn-ghost" onClick={() => exportActions('excel')} disabled={!visibleActions.length}><Download size={13} aria-hidden="true" /> {t('dailyops.live.common.excel')}</button>
              <button type="button" className="cc-btn-ghost" onClick={() => exportActions('pdf')} disabled={!visibleActions.length}><FileText size={13} aria-hidden="true" /> {t('dailyops.live.common.pdf')}</button>
              <Link className="cc-btn-ghost" to="/action-center">{t('dailyops.live.work.openActionCenter')}</Link>
            </div>
            <div className="do-work-kpis" aria-label={t('dailyops.live.work.summaryAria')}>
              {[
                { id: 'active', label: t('dailyops.live.work.kpiActive'), value: workKpis.active, icon: ClipboardList },
                { id: 'overdue', label: t('dailyops.live.work.kpiOverdue'), value: workKpis.overdue, icon: Clock, bad: workKpis.overdue > 0 },
                { id: 'sla', label: t('dailyops.live.work.kpiSla'), value: workKpis.slaBreached, icon: Timer, bad: workKpis.slaBreached > 0 },
                { id: 'pending', label: t('dailyops.live.work.kpiPending'), value: workKpis.pendingApproval, icon: CheckCheck },
                { id: 'blocked', label: t('dailyops.live.work.kpiBlocked'), value: workKpis.blocked, icon: Ban, warn: workKpis.blocked > 0 },
              ].map(({ id, label, value, icon: Icon, bad, warn }) => (
                <div key={id} className="do-work-kpi">
                  <span><Icon size={12} aria-hidden="true" />{label}</span>
                  <b className={bad ? 'bad' : warn ? 'warn' : ''}>{actionsFailed ? 'N/A' : value.toLocaleString()}</b>
                </div>
              ))}
            </div>
            {actionsFailed ? <Failed what={t('dailyops.live.what.operationalWork')} onRetry={retry} />
              : visibleActions.length === 0 ? <div className="cc-empty">{t('dailyops.live.work.empty')}</div>
                : (
                  <ul className="do-actions">
                    {visibleActions.slice(0, 20).map((item) => (
                      <li key={item.id}>
                        <div className="do-action-main">
                          <div className="do-action-tags">
                            <b>{item.title}</b>
                            <span className="cc-pill muted">{item.severity}</span>
                            <span className="cc-pill info">{item.status?.replace('_', ' ')}</span>
                            {item.approval_status && item.approval_status !== 'not_required' && <span className="cc-pill warn">{t('dailyops.live.work.approval', { status: item.approval_status })}</span>}
                            {item.sla_due_at && <span className={`do-sla ${isSlaBreached(item, nowMs) ? 'bad' : ''}`}><Timer size={12} aria-hidden="true" />{isSlaBreached(item, nowMs) ? t('dailyops.live.work.slaBreached') : t('dailyops.live.work.sla')}{new Date(item.sla_due_at).toLocaleString()}</span>}
                          </div>
                          <small>{item.asset_no || t('dailyops.live.detail.noAsset')} | {item.assigned_to || t('dailyops.live.work.unassigned')} | {item.due_date ? t('dailyops.live.work.due', { date: item.due_date }) : t('dailyops.live.work.noDue')} | {item.site || t('dailyops.live.detail.noSite')} | {item.shift_id ? t('dailyops.live.work.shift', { shift: item.shift_id }) : t('dailyops.live.work.noShift')}</small>
                          {(item.blocked_reason || item.escalated_reason) && <small className="do-warn-text">{item.blocked_reason || item.escalated_reason}</small>}
                        </div>
                        <div className="do-action-btns">
                          <button type="button" className="cc-btn-ghost" onClick={() => openHistory(item)}><History size={12} aria-hidden="true" />{t('dailyops.live.work.history')}</button>
                          {isActiveAction(item) && <>
                            {item.status === 'open' && <button type="button" className="cc-btn-ghost" disabled={actionSaving === item.id} onClick={() => transitionAction(item, 'acknowledged')}>{t('dailyops.live.work.acknowledge')}</button>}
                            {item.status !== 'in_progress' && <button type="button" className="cc-btn-ghost" disabled={actionSaving === item.id} onClick={() => transitionAction(item, 'in_progress')}>{t('dailyops.live.work.start')}</button>}
                            <button type="button" className="cc-btn-ghost" disabled={actionSaving === item.id} onClick={() => openTransition(item, 'blocked', t('dailyops.live.work.blockWork'))}><Ban size={12} aria-hidden="true" />{t('dailyops.live.work.block')}</button>
                            <button type="button" className="cc-btn-ghost" disabled={actionSaving === item.id} onClick={() => openTransition(item, 'escalated', t('dailyops.live.work.escalateWork'))}><Siren size={12} aria-hidden="true" />{t('dailyops.live.work.escalate')}</button>
                            {item.approval_status === 'pending' && canApprove && <button type="button" className="cc-btn-ghost" disabled={actionSaving === item.id} onClick={() => openTransition(item, 'in_progress', t('dailyops.live.work.approveWork'))}><CheckCheck size={12} aria-hidden="true" />{t('dailyops.live.work.approve')}</button>}
                            {item.status !== 'pending_approval' && <button type="button" className="cc-btn-primary" disabled={actionSaving === item.id} onClick={() => openTransition(item, item.approval_status === 'pending' ? 'pending_approval' : 'resolved', item.approval_status === 'pending' ? t('dailyops.live.work.submitApproval') : t('dailyops.live.work.completeWork'))}>{t('dailyops.live.work.complete')}</button>}
                          </>}
                        </div>
                      </li>
                    ))}
                    {visibleActions.length > 20 && <li className="do-exc-more">{t('dailyops.live.work.showing', { count: visibleActions.length.toLocaleString() })}</li>}
                  </ul>
                )}
          </section>
        )}

        {lowerTab === 'handover' && (
          <section aria-labelledby="shift-handover-heading" className="do-section">
            <div className="do-section-head">
              <div><h2 id="shift-handover-heading">{t('dailyops.live.handover.title')}</h2><p>{t('dailyops.live.handover.intro')}</p></div>
              <span className="do-muted">{t('dailyops.live.handover.included', { count: openVisibleCount })}</span>
            </div>
            <textarea className="do-textarea" maxLength={8000} value={handoverSummary} onChange={(e) => setHandoverSummary(e.target.value)} aria-label={t('dailyops.live.handover.aria')} placeholder={t('dailyops.live.handover.placeholder')} />
            <div className="do-right"><button type="button" className="cc-btn-primary" onClick={createHandover} disabled={handoverSaving || !handoverSummary.trim()}><Send size={13} aria-hidden="true" />{handoverSaving ? t('dailyops.live.handover.submitting') : t('dailyops.live.handover.submit')}</button></div>
            {handovers.length === 0 ? <div className="cc-empty">{t('dailyops.live.handover.empty')}</div> : (
              <ul className="do-actions">
                {handovers.slice(0, 5).map((h) => (
                  <li key={h.id}>
                    <div className="do-action-main"><b>{h.summary}</b><small>{h.site || t('dailyops.live.handover.allSites')} | {t('dailyops.live.handover.items', { count: h.open_item_count || 0 })} | {h.status}</small></div>
                    {h.status === 'submitted' && canApprove && <div className="do-action-btns"><button type="button" className="cc-btn-primary" onClick={() => acceptHandover(h)}>{t('dailyops.live.handover.accept')}</button></div>}
                  </li>
                ))}
              </ul>
            )}
          </section>
        )}

        {lowerTab === 'queue' && (
          <section className="do-section" aria-label={t('dailyops.priorityQueue.title')}>
            <div className="do-section-head">
              <div className="do-action-tags">
                <ShieldAlert size={16} aria-hidden="true" />
                {critCount > 0 && <span className="cc-pill bad">{t('dailyops.priorityQueue.criticalChip', { count: critCount })}</span>}
                {highCount > 0 && <span className="cc-pill orange">{t('dailyops.priorityQueue.highChip', { count: highCount })}</span>}
              </div>
              <div className="do-sev" role="group" aria-label={t('dailyops.live.queue.sevAria')}>
                {['All', 'Critical', 'High', 'Medium'].map((s) => (
                  <button key={s} type="button" aria-pressed={queueSeverity === s} className={queueSeverity === s ? 'cc-btn-primary' : 'cc-btn-ghost'} onClick={() => { setQueueSeverity(s); setQueueLimit(12) }}>{PRIO_LABEL[s] || s}</button>
                ))}
              </div>
            </div>
            {coreFailedCount === 5 ? <Failed what={t('dailyops.live.what.priorityQueue')} onRetry={retry} />
              : priorityQueue.length === 0 ? <div className="cc-empty do-clear"><CheckCircle2 size={18} aria-hidden="true" /> {t('dailyops.priorityQueue.allClear')}</div>
                : visibleQueue.length === 0 ? <div className="cc-empty">{t('dailyops.live.queue.noneForSeverity', { severity: language === 'ar' ? (PRIO_LABEL[queueSeverity] || queueSeverity) : queueSeverity.toLowerCase() })}</div>
                  : (
                    <ul className="do-exc-list">
                      {visibleQueue.slice(0, queueLimit).map((item) => {
                        const Icon = SEV_ICON[item.severity] || Activity
                        const tone = SEV_TONE[item.severity] || 'info'
                        return (
                          <li key={item.id}>
                            <i className={`do-exc-ic ${tone}`} aria-hidden="true"><Icon size={13} /></i>
                            <div>
                              <b>{item.asset || item.type}</b>
                              <span className={`do-exc-title ${tone}`}>{item.severity} | {item.type}</span>
                              <small>{item.description}{item.detail ? ` | ${item.detail}` : ''}</small>
                            </div>
                            {item.link && <a className="cc-btn" href={item.link} aria-label={`${t('dailyops.priorityQueue.view')}: ${item.description}`}>{t('dailyops.priorityQueue.view')}</a>}
                          </li>
                        )
                      })}
                      {visibleQueue.length > queueLimit && (
                        <li className="do-exc-more"><button type="button" className="cc-btn" onClick={() => setQueueLimit((l) => l + 25)}>{t('dailyops.live.queue.showNext', { count: Math.min(25, visibleQueue.length - queueLimit) })}</button></li>
                      )}
                    </ul>
                  )}
          </section>
        )}

        {lowerTab === 'activity' && (
          <section className="do-section do-activity" aria-label={t('dailyops.activityFeed.title')}>
            <div>
              <div className="do-work-kpis">
                {[
                  { label: t('dailyops.stats.tyreChanges'), value: todayRecs.length, icon: Wrench, src: 'tyre records' },
                  { label: t('dailyops.stats.inspections'), value: todayIns.length, icon: ClipboardList, src: 'inspections' },
                  { label: t('dailyops.stats.workOrders'), value: todayWO.length, icon: Briefcase, src: 'work orders' },
                  { label: t('dailyops.stats.alertsRaised'), value: todayAlerts.length, icon: Bell, src: 'alerts' },
                ].map(({ label, value, icon: Icon, src }) => (
                  <div key={label} className="do-work-kpi"><span><Icon size={12} aria-hidden="true" />{label}</span><b>{failed(src) ? 'N/A' : value.toLocaleString()}</b></div>
                ))}
              </div>
              {activityFeed.length === 0 ? (
                <div className="cc-empty">{coreFailedCount > 0 ? t('dailyops.live.activity.incomplete') : t('dailyops.activityFeed.empty')}</div>
              ) : (
                <ul className="do-feed">
                  {activityFeed.map((ev) => (
                    <li key={ev.id}>
                      <time>{fmtTime(ev.time)}</time>
                      <span className={`cc-pill ${EVENT_TONE[ev.type] || 'muted'}`}>{t(`dailyops.activityFeed.eventTypes.${EVENT_TYPE_I18N_KEY[ev.type] || 'workOrder'}`)}</span>
                      <div><b>{ev.asset || 'N/A'}</b>{ev.site && <small> {ev.site}</small>}<p title={ev.detail}>{ev.detail}</p></div>
                    </li>
                  ))}
                </ul>
              )}
            </div>
            <div className="do-fleet">
              <h3>{t('dailyops.fleetStatus.title')}</h3>
              <Donut centerLabel={t('dailyops.live.activity.assets')} segments={[
                { label: t('dailyops.fleetStatus.activeToday'), count: fleet.active, color: 'var(--cc-green)' },
                { label: t('dailyops.fleetStatus.criticalRisk'), count: fleet.critical, color: 'var(--cc-red)' },
                { label: t('dailyops.fleetStatus.dormant30d'), count: fleet.dormant, color: 'var(--cc-ink-3)' },
              ]} />
            </div>
          </section>
        )}

        {lowerTab === 'week' && (
          <section className="do-section" aria-label={t('dailyops.live.week.aria')}>
            <p className="do-muted">{t('dailyops.live.week.range', { start: fmtShort(thisWeekStart), end: fmtShort(thisWeekEnd) })}</p>
            <div className="do-week">
              <WeekTile curr={thisWeekRecs.length} prev={lastWeekRecs.length} label={t('dailyops.weekSummary.tyreChanges')} />
              <WeekTile curr={thisWeekSpend.total == null ? null : Math.round(thisWeekSpend.total)} prev={lastWeekSpend.total == null ? null : Math.round(lastWeekSpend.total)} label={activeCountry === 'All' ? t('dailyops.live.week.costMixed') : t('dailyops.weekSummary.cost', { currency: activeCurrency })} />
              <WeekTile curr={thisWeekIns.length} prev={lastWeekIns.length} label={t('dailyops.weekSummary.inspections')} />
              <WeekTile curr={thisWeekCrit} prev={lastWeekCrit} label={t('dailyops.weekSummary.criticalIncidents')} />
            </div>
            <div className="do-cost">
              <h3>{t('dailyops.costTracker.title')}</h3>
              <div className="do-cost-row">
                <div><span>{t('dailyops.costTracker.todaysSpend')}</span><b>{todayCost == null ? 'N/A' : activeCountry === 'All' ? t('dailyops.live.cost.mixed', { amount: fmtMoney(todayCost) }) : `${activeCurrency} ${fmtMoney(todayCost)}`}</b>
                  {todaySpend.count > 0 && todaySpend.priced < todaySpend.count && <small>{t('dailyops.live.cost.priced', { priced: todaySpend.priced, count: todaySpend.count })}</small>}
                  {todayCost == null && <small>{t('dailyops.live.cost.noPriced')}</small>}
                </div>
                <div><span>{t('dailyops.costTracker.dailyBudget')}</span><b>{dailyBudget == null ? t('dailyops.live.cost.notSet') : `${activeCurrency} ${fmtMoney(dailyBudget)}`}</b>
                  {dailyBudget == null && <small>{t('dailyops.costTracker.noBudgetHint')}</small>}
                  {dailyBudget != null && todayCost != null && todayCost > dailyBudget && <small className="do-warn-text">{t('dailyops.costTracker.overBudget', { currency: activeCurrency, amount: fmtMoney(todayCost - dailyBudget) })}</small>}
                </div>
              </div>
              {dailyBudget != null && todayCost != null && (
                <div className="do-budget" role="img" aria-label={t('dailyops.live.cost.budgetAria', { spent: fmtMoney(todayCost), budget: fmtMoney(dailyBudget) })}>
                  <i className={todayCost > dailyBudget ? 'over' : ''} style={{ width: `${Math.min(100, (todayCost / dailyBudget) * 100)}%` }} />
                </div>
              )}
            </div>
          </section>
        )}

        {lowerTab === 'upcoming' && (
          <section className="do-section" aria-label={t('dailyops.live.upcoming.aria')}>
            <div className="do-section-head">
              <div><h2>{t('dailyops.live.upcoming.title')}</h2><p>{t('dailyops.live.upcoming.intro', { count: upcomingWOs.length.toLocaleString() })}</p></div>
              <div className="do-mini-actions">
                <button type="button" className="cc-btn-ghost" onClick={() => exportUpcoming('excel')} disabled={!upcomingWOs.length}><Download size={13} aria-hidden="true" /> {t('dailyops.live.common.excel')}</button>
                <button type="button" className="cc-btn-ghost" onClick={() => exportUpcoming('pdf')} disabled={!upcomingWOs.length}><FileText size={13} aria-hidden="true" /> {t('dailyops.live.common.pdf')}</button>
              </div>
            </div>
            <KitTable
              columns={upcomingColumns}
              rows={upcomingWOs}
              getRowId={(r) => String(r.id)}
              error={wkFail ? t('dailyops.live.upcoming.error') : null}
              onRetry={retry}
              enableGlobalFilter
              searchPlaceholder={t('dailyops.live.upcoming.searchPh')}
              empty={t('dailyops.upcoming.empty')}
            />
          </section>
        )}
      </Card>

      {workflowDialog && (
        <Modal open onClose={() => setWorkflowDialog(null)} size="md" title={workflowDialog.label} subtitle={workflowDialog.item.title}
          footer={(
            <>
              <button type="button" className="btn-secondary" onClick={() => setWorkflowDialog(null)}>{t('dailyops.live.modal.cancel')}</button>
              <button type="button" className="btn-primary" disabled={!workflowReason.trim() || actionSaving === workflowDialog.item.id} onClick={confirmTransition}>{actionSaving === workflowDialog.item.id ? t('dailyops.live.modal.saving') : t('dailyops.live.modal.confirm')}</button>
            </>
          )}>
          <label className="block text-sm text-[var(--text-secondary)]">{t('dailyops.live.modal.reason')}<textarea autoFocus className="input w-full min-h-[100px] mt-1" maxLength={4000} value={workflowReason} onChange={(e) => setWorkflowReason(e.target.value)} required /></label>
        </Modal>
      )}

      {historyFor && (
        <Modal open onClose={() => setHistoryFor(null)} size="lg" title={t('dailyops.live.modal.historyTitle')} subtitle={historyFor.title}
          footer={<button type="button" className="btn-secondary" onClick={() => setHistoryFor(null)}>{t('dailyops.live.modal.close')}</button>}>
          {historyLoading ? <p className="text-sm text-[var(--text-muted)]">{t('dailyops.live.modal.loadingHistory')}</p>
            : historyRows.length === 0 ? <p className="text-sm text-[var(--text-muted)]">{t('dailyops.live.modal.noHistory')}</p>
              : (
                <ol className="border-l border-[var(--input-border)] ml-2 space-y-4">
                  {historyRows.map((ev) => (
                    <li key={ev.id} className="pl-4">
                      <p className="text-sm text-[var(--text-primary)]">{ev.event_type?.replaceAll('_', ' ') || t('dailyops.live.modal.updated')}{ev.from_status || ev.to_status ? t('dailyops.live.modal.fromTo', { from: ev.from_status || t('dailyops.live.modal.new'), to: ev.to_status || t('dailyops.live.modal.updatedLower') }) : ''}</p>
                      {ev.reason && <p className="text-sm text-[var(--text-muted)] mt-1">{ev.reason}</p>}
                      <time className="text-xs text-[var(--text-muted)]">{new Date(ev.created_at).toLocaleString()}</time>
                    </li>
                  ))}
                </ol>
              )}
        </Modal>
      )}
    </div>
  )
}
