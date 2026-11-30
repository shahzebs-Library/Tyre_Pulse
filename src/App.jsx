import { executiveHomeAllowed, moduleAvailable } from './lib/workspaceAccess'
import { lazy, Suspense, useState, useEffect } from 'react'
import { BrowserRouter, Routes, Route, Navigate, useLocation } from 'react-router-dom'
import { isChecklistOnlyRole, isChecklistPathAllowed, CHECKLIST_AUTHOR_ROLES } from './lib/checklistAccess'
import { QueryClientProvider } from '@tanstack/react-query'
import { queryClient } from './lib/queryClient'
import { AuthProvider } from './contexts/AuthContext'
import { LanguageProvider } from './contexts/LanguageContext'
import { SettingsProvider, useSettings } from './contexts/SettingsContext'
import { TenantProvider } from './contexts/TenantContext'
import { CommandPaletteProvider } from './contexts/CommandPaletteContext'
import ProtectedRoute, { RoleRoute, ModuleRoute, RouteLoading, ModuleStatusGate } from './components/ProtectedRoute'
import { useWorkOrderAccess } from './hooks/useWorkOrderAccess'
import { TECHNICIAN_ROLES } from './lib/workOrderAccess'
import { useAuth } from './contexts/AuthContext'
// The app frame loads after sign-in, not on the sign-in page (outer Suspense covers it).
const Layout = lazy(() => import('./components/Layout'))
import { isSystemConfigLoaded, shouldUseNewShell, NEW_SHELL_KEY } from './lib/api/systemConfig'
// The pre-rewrite shell, kept as an instant rollback behind the `new_shell`
// flag. LAZY on purpose: it is dead weight on the ~99% of loads that never
// reach it, and the eager graph here is watched closely (a chart library once
// leaked onto the login screen). Its chunk is only fetched if the flag is off.
const LegacyLayout = lazy(() => import('./components/LegacyLayout'))
import LoadingSpinner from './components/LoadingSpinner'
import PwaUpdatePrompt from './components/PwaUpdatePrompt'
import PdfExportTray from './components/pdf/PdfExportTray'
import ErrorBoundary from './components/ErrorBoundary'
import SubscriptionGate from './components/SubscriptionGate'
import { useFeatureGate } from './hooks/useFeatureFlags'
// Console (completely isolated auth context)
import { ConsoleAuthProvider, useConsoleAuth } from './console/ConsoleAuthContext'
import { IS_CONSOLE_SURFACE } from './lib/supabase'
const ConsoleLayout = lazy(() => import('./console/components/ConsoleLayout'))
import ConsoleAuthBridge from './console/ConsoleAuthBridge'
// The single "Executive" menu entry lands on Executive Report for those the
// executive_report module admits, otherwise on Executive Analytics. Access is
// decided by each page's own route guard, exactly as before.
function ExecutiveLanding() {
  const auth = useAuth()
  const canReport = typeof auth?.hasPermission === 'function' && auth.hasPermission('executive_report') === true
  return <Navigate to={canReport ? '/executive-report' : '/executive-analytics'} replace />
}

function LegacyRedirect({ to }) {
  const { search, hash } = useLocation()
  return <Navigate to={`${to}${search}${hash}`} replace />
}

// Old console page -> a tab of its new home. The old page's own ?tab= moves
// to ?sub= so its internal section still opens.
function ConsoleTabRedirect({ to, tab, subParam = 'sub' }) {
  const { search, hash } = useLocation()
  const p = new URLSearchParams(search)
  const sub = p.get('tab')
  p.delete('tab')
  p.set('tab', tab)
  if (sub) p.set(subParam, sub)
  return <Navigate to={`${to}?${p.toString()}${hash}`} replace />
}

// Console pages are admin/super-admin only and rarely loaded; lazy-load them so
// their code stays out of the main entry chunk for the typical user.
const ConsoleLogin         = lazy(() => import('./console/pages/ConsoleLogin'))
const ConsoleDashboard     = lazy(() => import('./console/pages/ConsoleDashboard'))
const ConsoleOrganizationsHome = lazy(() => import('./console/pages/ConsoleOrganizationsHome'))
const ConsoleUsersHome     = lazy(() => import('./console/pages/ConsoleUsersHome'))
const ConsoleUserDetail    = lazy(() => import('./console/pages/ConsoleUserDetail'))
const ConsoleBilling       = lazy(() => import('./console/pages/ConsoleBilling'))
// Control Center MONITOR screens (each keeps the pages it replaces as tabs).
const ConsoleAlertCenter   = lazy(() => import('./console/pages/ConsoleAlertCenter'))
const ConsoleAnalytics     = lazy(() => import('./console/pages/ConsoleAnalytics'))
const ConsoleNotifications = lazy(() => import('./console/pages/ConsoleNotifications'))
const ConsoleOperations    = lazy(() => import('./console/pages/ConsoleOperations'))
const ConsoleSettings      = lazy(() => import('./console/pages/ConsoleSettings'))
const ConsoleSystemHealth  = lazy(() => import('./console/pages/ConsoleSystemHealth'))
const ConsoleAuditTrail    = lazy(() => import('./console/pages/ConsoleAuditTrail'))
const ConsoleDatabase    = lazy(() => import('./console/pages/ConsoleDatabase'))
const ConsoleStorage     = lazy(() => import('./console/pages/ConsoleStorage'))
const ConsoleReleases = lazy(() => import('./console/pages/ConsoleReleases'))
const ConsoleDeveloper = lazy(() => import('./console/pages/ConsoleDeveloper'))
const ConsoleFeatureFlags = lazy(() => import('./console/pages/ConsoleFeatureFlags'))
const ConsolePlatformMap     = lazy(() => import('./console/pages/ConsolePlatformMap'))
const ConsoleCrashReports  = lazy(() => import('./console/pages/ConsoleCrashReports'))
const ConsoleSecurityAudit = lazy(() => import('./console/pages/ConsoleSecurityAudit'))
const ConsoleAccessReviews = lazy(() => import('./console/pages/ConsoleAccessReviews'))
const ConsoleAuditIntegrity = lazy(() => import('./console/pages/ConsoleAuditIntegrity'))
const ConsoleApiKeys = lazy(() => import('./console/pages/ConsoleApiKeys'))
const ConsoleCompliance = lazy(() => import('./console/pages/ConsoleCompliance'))
const ConsoleApprovals = lazy(() => import('./console/pages/ConsoleApprovals'))
const ConsoleJitElevation = lazy(() => import('./console/pages/ConsoleJitElevation'))
const ConsoleAccessPolicies = lazy(() => import('./console/pages/ConsoleAccessPolicies'))

// Console admin pages built in parallel by other agents. Resolved via
// import.meta.glob so this build succeeds whether or not the files exist yet: a
// missing file is simply absent from the map and renders a placeholder; once
// present it is code-split and bundled normally.
const consolePageModules = import.meta.glob('./console/pages/*.jsx')
function ConsoleModulePlaceholder({ label }) {
  return <div className="p-8 text-sm text-gray-400">Loading {label} module</div>
}
function lazyConsolePage(name, label) {
  return lazy(() => {
    const importer = consolePageModules[`./console/pages/${name}.jsx`]
    return importer
      ? importer()
      : Promise.resolve({ default: () => <ConsoleModulePlaceholder label={label} /> })
  })
}
const ConsoleAccessControl = lazyConsolePage('ConsoleAccessControl', 'Access Control')
const ConsoleSecurity      = lazyConsolePage('ConsoleSecurity', 'Security')

// ── Lazy page imports ─────────────────────────────────────────────────────
const AiTyreInspection = lazy(() => import('./pages/AiTyreInspection'))
const Login                  = lazy(() => import('./pages/Login'))
const CommandCenterPage      = lazy(() => import('./pages/CommandCenter'))

// Load dashboard code only after access is resolved.
const MyWorkspace = lazy(() => import('./pages/MyWorkspace'))
const TyreRecords            = lazy(() => import('./pages/TyreRecords'))
const StockManagement        = lazy(() => import('./pages/StockManagement'))
const Budgets                = lazy(() => import('./pages/Budgets'))
const CorrectiveActions      = lazy(() => import('./pages/CorrectiveActions'))
const RcaRecords             = lazy(() => import('./pages/RcaRecords'))
const DataCleaning           = lazy(() => import('./pages/DataCleaning'))
const DataReconciliation     = lazy(() => import('./pages/DataReconciliation'))
const UploadData             = lazy(() => import('./pages/UploadData'))
const DataIntakeCenter       = lazy(() => import('./pages/DataIntakeCenter'))
const ErpIntake              = lazy(() => import('./pages/ErpIntake'))
const NotFound               = lazy(() => import('./pages/NotFound'))
const DataIntakeHistory      = lazy(() => import('./pages/DataIntakeHistory'))
const Checklists             = lazy(() => import('./pages/Checklists'))
const ChecklistBuilder       = lazy(() => import('./pages/ChecklistBuilder'))
const ChecklistRun           = lazy(() => import('./pages/ChecklistRun'))
const ChecklistSubmission    = lazy(() => import('./pages/ChecklistSubmission'))
const ChecklistInsights      = lazy(() => import('./pages/ChecklistInsights'))
const ChecklistAuditPack     = lazy(() => import('./pages/ChecklistAuditPack'))
const ChecklistSchedules     = lazy(() => import('./pages/ChecklistSchedules'))
const MyChecklists           = lazy(() => import('./pages/MyChecklists'))
const UploadApprovals        = lazy(() => import('./pages/UploadApprovals'))
const Settings               = lazy(() => import('./pages/Settings'))
const RequestAccess          = lazy(() => import('./pages/RequestAccess'))
const HelpCenter             = lazy(() => import('./pages/HelpCenter'))
const MyProblems             = lazy(() => import('./pages/MyProblems'))
const TyreAgeCompliance      = lazy(() => import('./pages/TyreAgeCompliance'))
const RoiCalculator          = lazy(() => import('./pages/RoiCalculator'))
const TyrePassport           = lazy(() => import('./pages/TyrePassport'))
const FitmentValidation      = lazy(() => import('./pages/FitmentValidation'))
const TechnicianScorecard    = lazy(() => import('./pages/TechnicianScorecard'))
const TcoCalculator          = lazy(() => import('./pages/TcoCalculator'))
const TyrePool               = lazy(() => import('./pages/TyrePool'))
const OpsIntelligence        = lazy(() => import('./pages/OpsIntelligence'))
const FleetRiskScore         = lazy(() => import('./pages/FleetRiskScore'))
const RotationOptimizer      = lazy(() => import('./pages/RotationOptimizer'))
const CostScenarioPlanner    = lazy(() => import('./pages/CostScenarioPlanner'))
const CarbonTracker          = lazy(() => import('./pages/CarbonTracker'))
const Tpms                   = lazy(() => import('./pages/Tpms'))
const Contracts              = lazy(() => import('./pages/Contracts'))
const Rfid                   = lazy(() => import('./pages/Rfid'))
const Geofencing             = lazy(() => import('./pages/Geofencing'))
const InsuranceClaims        = lazy(() => import('./pages/InsuranceClaims'))
const FuelCards              = lazy(() => import('./pages/FuelCards'))
const Certifications         = lazy(() => import('./pages/Certifications'))
const PolicyManagement       = lazy(() => import('./pages/PolicyManagement'))
const IncidentReports        = lazy(() => import('./pages/IncidentReports'))
const JourneyLog             = lazy(() => import('./pages/JourneyLog'))
const DigitalTwin            = lazy(() => import('./pages/DigitalTwin'))
const PartsCatalog           = lazy(() => import('./pages/PartsCatalog'))
const OemPartsCatalogPreview = lazy(() => import('./pages/OemPartsCatalogPreview'))
const Combinations           = lazy(() => import('./pages/Combinations'))
const Dispatch               = lazy(() => import('./pages/Dispatch'))
const ColdChain              = lazy(() => import('./pages/ColdChain'))
const VehicleCheckInOut      = lazy(() => import('./pages/VehicleCheckInOut'))
const RetreadClaims          = lazy(() => import('./pages/RetreadClaims'))
const Batteries              = lazy(() => import('./pages/Batteries'))
const TelematicsDevices      = lazy(() => import('./pages/TelematicsDevices'))
const FuelDelivery           = lazy(() => import('./pages/FuelDelivery'))
const ShiftScheduling        = lazy(() => import('./pages/ShiftScheduling'))
const WorkforceDailyWork = lazy(() => import('./pages/WorkforceDailyWork'))
const Equipment              = lazy(() => import('./pages/Equipment'))
const TyreServiceEvents      = lazy(() => import('./pages/TyreServiceEvents'))
const DriverExpenses         = lazy(() => import('./pages/DriverExpenses'))
const SpeedLimiter           = lazy(() => import('./pages/SpeedLimiter'))
const DriverDocuments        = lazy(() => import('./pages/DriverDocuments'))
const Dvir                   = lazy(() => import('./pages/Dvir'))
const Requisitions           = lazy(() => import('./pages/Requisitions'))
const GoodsReceipt           = lazy(() => import('./pages/GoodsReceipt'))
const StoreMaterialIssue     = lazy(() => import('./pages/StoreMaterialIssue'))
const Customers              = lazy(() => import('./pages/Customers'))
const FleetRenewal           = lazy(() => import('./pages/FleetRenewal'))
const DtcDiagnostics         = lazy(() => import('./pages/DtcDiagnostics'))
const EngineHours            = lazy(() => import('./pages/EngineHours'))
const OdometerLogs           = lazy(() => import('./pages/OdometerLogs'))
const FleetUtilization       = lazy(() => import('./pages/FleetUtilization'))
const PmPrograms             = lazy(() => import('./pages/PmPrograms'))
const VehicleWashing         = lazy(() => import('./pages/VehicleWashing'))
const Trips                  = lazy(() => import('./pages/Trips'))
const RouteOptimization      = lazy(() => import('./pages/RouteOptimization'))
const ChargingSessions       = lazy(() => import('./pages/ChargingSessions'))
const LoadPlanning           = lazy(() => import('./pages/LoadPlanning'))
const VideoTelematics        = lazy(() => import('./pages/VideoTelematics'))
const TollTransactions       = lazy(() => import('./pages/TollTransactions'))
const DriverSafety           = lazy(() => import('./pages/DriverSafety'))
const GpsTracking            = lazy(() => import('./pages/GpsTracking'))
const HoursOfService         = lazy(() => import('./pages/HoursOfService'))
const IftaReporting          = lazy(() => import('./pages/IftaReporting'))
const ServiceRequests        = lazy(() => import('./pages/ServiceRequests'))
const VehicleReservations    = lazy(() => import('./pages/VehicleReservations'))
const BreakdownCallouts      = lazy(() => import('./pages/BreakdownCallouts'))
const Weighbridge            = lazy(() => import('./pages/Weighbridge'))
const Emissions              = lazy(() => import('./pages/Emissions'))
const ProofOfDelivery        = lazy(() => import('./pages/ProofOfDelivery'))
const FuelTheftAlerts        = lazy(() => import('./pages/FuelTheftAlerts'))
const VehicleHandover        = lazy(() => import('./pages/VehicleHandover'))
const DriverTraining         = lazy(() => import('./pages/DriverTraining'))
const Tachograph             = lazy(() => import('./pages/Tachograph'))
const BayScheduling          = lazy(() => import('./pages/BayScheduling'))
const SlaDashboard           = lazy(() => import('./pages/SlaDashboard'))
const ActionCenter           = lazy(() => import('./pages/ActionCenter'))
const DriverCoaching         = lazy(() => import('./pages/DriverCoaching'))
const HeatIntelligence       = lazy(() => import('./pages/HeatIntelligence'))
const FleetGroups            = lazy(() => import('./pages/FleetGroups'))
const Materials              = lazy(() => import('./pages/Materials'))
const TripReplay             = lazy(() => import('./pages/TripReplay'))
const FleetOptimizer         = lazy(() => import('./pages/FleetOptimizer'))
const CustomerPortal         = lazy(() => import('./pages/CustomerPortal'))
const DeveloperPortal        = lazy(() => import('./pages/DeveloperPortal'))
const Taas                   = lazy(() => import('./pages/Taas'))
const SupplierMarketplace    = lazy(() => import('./pages/SupplierMarketplace'))
const OcrScanner             = lazy(() => import('./pages/OcrScanner'))
const AdvancedSearch         = lazy(() => import('./pages/AdvancedSearch'))
const OnboardingWizard       = lazy(() => import('./pages/OnboardingWizard'))
const SsoConfiguration       = lazy(() => import('./pages/SsoConfiguration'))
const HoldingCompany         = lazy(() => import('./pages/HoldingCompany'))
const OrgHierarchy           = lazy(() => import('./pages/OrgHierarchy'))
const AdminConsole           = lazy(() => import('./pages/AdminConsole'))
const ApprovalDelegations    = lazy(() => import('./pages/ApprovalDelegations'))
const BrandPerformance       = lazy(() => import('./pages/BrandPerformance'))
const SiteComparison         = lazy(() => import('./pages/SiteComparison'))
const FleetAnalytics         = lazy(() => import('./pages/FleetAnalytics'))
const KpiScorecard           = lazy(() => import('./pages/KpiScorecard'))
const Inspections            = lazy(() => import('./pages/Inspections'))
const Alerts                 = lazy(() => import('./pages/Alerts'))
const AlertThresholds        = lazy(() => import('./pages/AlertThresholds'))
const Anomalies              = lazy(() => import('./pages/Anomalies'))
const CountryComparison      = lazy(() => import('./pages/CountryComparison'))
const VehicleHistory         = lazy(() => import('./pages/VehicleHistory'))
const FleetMaster            = lazy(() => import('./pages/FleetMaster'))
const Vehicle360             = lazy(() => import('./pages/Vehicle360'))
const AuditTrail             = lazy(() => import('./pages/AuditTrail'))
const ResetPassword          = lazy(() => import('./pages/ResetPassword'))
const InviteSignup           = lazy(() => import('./pages/InviteSignup'))
const Accidents              = lazy(() => import('./pages/Accidents'))
const AccidentCases          = lazy(() => import('./pages/AccidentCases'))
const AccidentDetail         = lazy(() => import('./components/AccidentDetailModal'))
const AccidentCaseTimeline   = lazy(() => import('./pages/AccidentCaseTimeline'))
const ClaimsSummary          = lazy(() => import('./pages/ClaimsSummary'))
const InsurancePolicies      = lazy(() => import('./pages/InsurancePolicies'))
const AccidentWorkflowSettings = lazy(() => import('./pages/AccidentWorkflowSettings'))
const Broadcast = lazy(() => import('./pages/Broadcast'))
const ApprovalMatrix = lazy(() => import('./pages/ApprovalMatrix'))
const Reports                = lazy(() => import('./pages/Reports'))
const GatePass               = lazy(() => import('./pages/GatePass'))
const SerialTracker          = lazy(() => import('./pages/SerialTracker'))
const RfidRegistry           = lazy(() => import('./pages/RfidRegistry'))
const EngineeringKpi         = lazy(() => import('./pages/EngineeringKpi'))
const PositionIntelligence   = lazy(() => import('./pages/PositionIntelligence'))
const InspectionIntelligence = lazy(() => import('./pages/InspectionIntelligence'))
const RootCauseEngine        = lazy(() => import('./pages/RootCauseEngine'))
const PredictiveMaintenance  = lazy(() => import('./pages/PredictiveMaintenance'))
const VendorIntelligence     = lazy(() => import('./pages/VendorIntelligence'))
const FleetIntelligence      = lazy(() => import('./pages/FleetIntelligence'))
const AdvancedAnalytics      = lazy(() => import('./pages/AdvancedAnalytics'))
const AiCommandCenter        = lazy(() => import('./pages/AiCommandCenter'))
const ExecutiveReport        = lazy(() => import('./pages/ExecutiveReport'))
const BoardOverview          = lazy(() => import('./pages/BoardOverview'))
const MaintenanceCostBoard   = lazy(() => import('./pages/MaintenanceCostBoard'))
const ExpenseReport          = lazy(() => import('./pages/ExpenseReport'))
const ExpenseTrends          = lazy(() => import('./pages/ExpenseTrends'))
const CpkIntelligence        = lazy(() => import('./pages/CpkIntelligence'))
const CostPerM3              = lazy(() => import('./pages/CostPerM3'))
const ScoCosts               = lazy(() => import('./pages/ScoCosts'))
const SanyInvoices           = lazy(() => import('./pages/SanyInvoices'))
const SanyDelayPenalty       = lazy(() => import('./pages/SanyDelayPenalty'))
const ProductionM3           = lazy(() => import('./pages/ProductionM3'))
const ReportSharing          = lazy(() => import('./pages/ReportSharing'))
const ForecastingEngine      = lazy(() => import('./pages/ForecastingEngine'))
const ContinuousImprovement  = lazy(() => import('./pages/ContinuousImprovement'))
const ErpSync                = lazy(() => import('./pages/ErpSync'))
const WorkOrders             = lazy(() => import('./pages/WorkOrders'))
const MyJobs                 = lazy(() => import('./pages/MyJobs'))
const RepairRequests         = lazy(() => import('./pages/RepairRequests'))
const WorkshopLive           = lazy(() => import('./pages/WorkshopLive'))
const WorkshopAbsence        = lazy(() => import('./pages/WorkshopAbsence'))
const WorkshopAnalytics      = lazy(() => import('./pages/WorkshopAnalytics'))
const WorkshopSettings       = lazy(() => import('./pages/WorkshopSettings'))
const PartsRequests          = lazy(() => import('./pages/PartsRequests'))
const WorkshopTv             = lazy(() => import('./pages/WorkshopTv'))
const MaintenanceCalendar    = lazy(() => import('./pages/MaintenanceCalendar'))
const DriverManagement       = lazy(() => import('./pages/DriverManagement'))
const DriverWorkspace        = lazy(() => import('./pages/DriverWorkspace'))
const DriverConcerns         = lazy(() => import('./pages/DriverConcerns'))
const CostCenter             = lazy(() => import('./pages/CostCenter'))
const PerformanceBenchmark   = lazy(() => import('./pages/PerformanceBenchmark'))
const Procurement            = lazy(() => import('./pages/Procurement'))
const TyreSizeAnalysis       = lazy(() => import('./pages/TyreSizeAnalysis'))
const DowntimeTracker        = lazy(() => import('./pages/DowntimeTracker'))
const BudgetPlanner          = lazy(() => import('./pages/BudgetPlanner'))
const FleetHealthBoard       = lazy(() => import('./pages/FleetHealthBoard'))
const TyreLifecycle          = lazy(() => import('./pages/TyreLifecycle'))
const PressureIntelligence   = lazy(() => import('./pages/PressureIntelligence'))
const SupplierManagement     = lazy(() => import('./pages/SupplierManagement'))
const FuelEfficiency         = lazy(() => import('./pages/FuelEfficiency'))
const DailyOps               = lazy(() => import('./pages/DailyOps'))
const WorkshopStatus         = lazy(() => import('./pages/WorkshopStatus'))
const RotationSchedule       = lazy(() => import('./pages/RotationSchedule'))
const KpiCommandCenter       = lazy(() => import('./pages/KpiCommandCenter'))
const RecallTracker          = lazy(() => import('./pages/RecallTracker'))
const WarrantyTracker        = lazy(() => import('./pages/WarrantyTracker'))
const TyreExchange           = lazy(() => import('./pages/TyreExchange'))
const TyreSpecifications     = lazy(() => import('./pages/TyreSpecifications'))
const AssetDisposals         = lazy(() => import('./pages/AssetDisposals'))
const AssetBreakdowns        = lazy(() => import('./pages/AssetBreakdowns'))
const SiteManagement         = lazy(() => import('./pages/SiteManagement'))
const InspectionPlanner      = lazy(() => import('./pages/InspectionPlanner'))
const RetreadManagement      = lazy(() => import('./pages/RetreadManagement'))
const LiveFleetStatus        = lazy(() => import('./pages/LiveFleetStatus'))
const ComplianceDashboard    = lazy(() => import('./pages/ComplianceDashboard'))
const TyreScrapManagement    = lazy(() => import('./pages/TyreScrapManagement'))
const StockReplenishment     = lazy(() => import('./pages/StockReplenishment'))
const TyreScan               = lazy(() => import('./pages/TyreScan'))
const QrLabels               = lazy(() => import('./pages/QrLabels'))
const CustomData             = lazy(() => import('./pages/CustomData'))
const ScheduledReports       = lazy(() => import('./pages/ScheduledReports'))
const ReportCenter           = lazy(() => import('./pages/ReportCenter'))
const KnowledgeBase          = lazy(() => import('./pages/KnowledgeBase'))
const AiCostMonitor          = lazy(() => import('./pages/AiCostMonitor'))
const DisplayDashboard       = lazy(() => import('./pages/DisplayDashboard'))
const ReportBuilder          = lazy(() => import('./pages/ReportBuilder'))
const SystemHealth           = lazy(() => import('./pages/SystemHealth'))
const SecurityCenter         = lazy(() => import('./pages/SecurityCenter'))
const DashboardBuilder       = lazy(() => import('./pages/DashboardBuilder'))
const DesignSystem           = lazy(() => import('./pages/DesignSystem'))
const TenantHealth           = lazy(() => import('./pages/TenantHealth'))
const ExecutiveAnalytics     = lazy(() => import('./pages/ExecutiveAnalytics'))
const PermissionMatrix       = lazy(() => import('./pages/PermissionMatrix'))
const MasterAccessControl    = lazy(() => import('./pages/MasterAccessControl'))
const ReportShare            = lazy(() => import('./pages/ReportShare'))
const AccidentPortalView     = lazy(() => import('./pages/AccidentPortalView'))
const DataDeletion           = lazy(() => import('./pages/DataDeletion'))
const CaptchaBridge          = lazy(() => import('./pages/CaptchaBridge'))
const Privacy                = lazy(() => import('./pages/Privacy'))
const Terms                  = lazy(() => import('./pages/Terms'))
const PublicSupport          = lazy(() => import('./pages/PublicSupport'))
const PublicMarketingHome    = lazy(() => import('./pages/PublicMarketingHome'))
const PublicStatus           = lazy(() => import('./pages/PublicStatus'))
const EventStream            = lazy(() => import('./pages/EventStream'))
const Approvals              = lazy(() => import('./pages/Approvals'))
const WorkflowSettings       = lazy(() => import('./pages/WorkflowSettings'))
const AutomationRules        = lazy(() => import('./pages/AutomationRules'))
const Integrations           = lazy(() => import('./pages/Integrations'))
const Billing                = lazy(() => import('./pages/Billing'))
const BrandAssets            = lazy(() => import('./pages/BrandAssets'))
// ── Detail & builder pages (modal→page conversions, Session 15) ──
const AssetDetail            = lazy(() => import('./pages/AssetDetail'))
const SupplierDetail         = lazy(() => import('./pages/SupplierDetail'))
const DriverDetail           = lazy(() => import('./pages/DriverDetail'))
const WorkshopJobDetail      = lazy(() => import('./pages/WorkshopJobDetail'))
const WorkflowBuilder        = lazy(() => import('./pages/WorkflowBuilder'))
const RuleBuilder            = lazy(() => import('./pages/RuleBuilder'))
const RecallDetail           = lazy(() => import('./pages/RecallDetail'))

// ── Per-page error boundary ───────────────────────────────────────────────
// Keyed on the pathname on purpose. <Routes> renders one matched element at a
// time, and react-router does not key that element by path, so React sees the
// same component in the same position across a navigation and REUSES the
// boundary instance - carrying hasError with it. Without the key, one page
// that throws leaves every later route showing the error screen until a hard
// refresh, which reads to the user as "the app went blank".
function Safe({ children }) {
  const { pathname } = useLocation()
  return <ErrorBoundary key={pathname}>{children}</ErrorBoundary>
}

// ── Feature-flag gate (org-level toggles from Settings → Feature flags) ───
// Fails open while flags load; disabled features redirect home like ModuleRoute.
function FlagRoute({ flag, children }) {
  const enabled = useFeatureGate(flag)
  if (!enabled) return <Navigate to="/" replace />
  return children
}

// ── Main app home redirect based on role ─────────────────────────────────
function HomeRoute() {
  const auth = useAuth()
  const { profile, loading } = auth
  if (loading) return <LoadingSpinner />
  if (isChecklistOnlyRole(profile?.role) && moduleAvailable(auth, 'checklists')) return <Navigate to="/checklists" replace />
  if (profile?.role === 'Tyre Man' && moduleAvailable(auth, 'inspections')) return <Navigate to="/inspections" replace />
  return executiveHomeAllowed(auth) ? <CommandCenterPage key={profile?.id} /> : <MyWorkspace />
}

// Serve the marketing fallback on the app project's root, but keep the
// dedicated app hostname focused on sign-in and the operational workspace.
function PublicRootRoute() {
  const { profile, loading } = useAuth()
  const isDedicatedAppHost = typeof window !== 'undefined' && window.location.hostname === 'app.tyrepulse.app'
  // On the app hostname the public landing page must never appear, not even
  // for the moment the session is being read: it showed a small page with a
  // Sign in button before the real login. Wait, then go straight to sign-in.
  if (isDedicatedAppHost && loading) return <LoadingSpinner />
  if (isDedicatedAppHost && !profile) return <Navigate to="/login" replace />
  if (loading || !profile) return <Safe><PublicMarketingHome /></Safe>
  return (
    <ProtectedRoute>
      <MaintenanceGate>
        <AppShell>
          <SubscriptionGate>
            <ChecklistOnlyGate>
              <Safe><HomeRoute /></Safe>
            </ChecklistOnlyGate>
          </SubscriptionGate>
        </AppShell>
      </MaintenanceGate>
    </ProtectedRoute>
  )
}

// ── Checklist-only access gate ────────────────────────────────────────────────
// Checklist roles stay within checklists unless Meter Logs access is granted.
// Technicians (Tyre Man and the workshop trades) work on their own assigned jobs. Once the work
// order resolver is on the database and answers "assigned jobs only", /work-orders sends them to
// My Jobs. Every other role renders the register at once, with no extra wait. Not a boundary: the
// database decides every write.
const TECHNICIAN_ROLE_KEYS = new Set(TECHNICIAN_ROLES.map((r) => r.toLowerCase()))
function TechnicianJobsRedirect({ children }) {
  const { loading, assignedOnly } = useWorkOrderAccess()
  if (loading) return <RouteLoading />
  if (assignedOnly) return <Navigate to="/my-jobs" replace />
  return children
}
function WorkOrdersEntry({ children }) {
  const { profile } = useAuth()
  const role = String(profile?.role || '').trim().toLowerCase()
  if (!TECHNICIAN_ROLE_KEYS.has(role)) return children
  return <TechnicianJobsRedirect>{children}</TechnicianJobsRedirect>
}

function ChecklistOnlyGate({ children }) {
  const { profile, hasPermission } = useAuth()
  const loc = useLocation()
  if (loc.pathname === '/odometer-logs' && hasPermission?.('odometer_logs') === true) return children
  if (isChecklistOnlyRole(profile?.role) && !isChecklistPathAllowed(loc.pathname, hasPermission)) {
    return <Navigate to="/checklists" replace />
  }
  return children
}

// ── Console surface gate ──────────────────────────────────────────────────
// The console is served ONLY on its own isolated auth surface: a tab that
// BOOTED on /console (IS_CONSOLE_SURFACE), whose session lives in tab-local
// sessionStorage and always starts empty - so the console's own sign-in is
// unavoidable. A same-tab client-side navigation to /console (the old in-app
// link, a legacy /users-style redirect, a typed URL) still carries the
// MAIN-APP session; rendering the console there admitted a signed-in super
// admin with no console login at all. That path now gets this screen instead.
function ConsoleSurfaceGate({ children }) {
  if (IS_CONSOLE_SURFACE) return children
  const consoleTarget = window.location.pathname.startsWith('/console/')
    ? `${window.location.pathname}${window.location.search}${window.location.hash}`
    : '/console'
  return (
    <div className="min-h-screen bg-[#0a0a0f] flex items-center justify-center px-4">
      <div className="max-w-md w-full text-center rounded-2xl border border-gray-800 bg-gray-900/50 p-8">
        <div className="inline-flex items-center justify-center w-14 h-14 rounded-full mb-5"
          style={{ background: 'rgba(249,115,22,0.12)', border: '1px solid rgba(249,115,22,0.3)' }}>
          <span className="text-3xl">🛡️</span>
        </div>
        <h1 className="text-lg font-bold text-white mb-2">System Console</h1>
        <p className="text-sm text-gray-400 leading-relaxed mb-6">
          The console runs in its own secure tab with its own sign-in.
          It never opens on your app session.
        </p>
        <button
          type="button"
          onClick={() => window.open(consoleTarget, '_blank', 'noopener,noreferrer')}
          className="w-full rounded-xl bg-orange-500 hover:bg-orange-400 text-white text-sm font-semibold py-2.5 transition-colors"
        >
          Open the secure console tab
        </button>
        <a href="/" className="mt-3 inline-block text-xs text-gray-500 hover:text-gray-300">Back to the app</a>
      </div>
    </div>
  )
}

// ── Console auth guard (must sit inside ConsoleAuthProvider) ──────────────
function ConsoleGuard({ children }) {
  const { admin, loading } = useConsoleAuth()
  if (loading) return (
    <div className="min-h-screen bg-[var(--bg-base)] flex items-center justify-center">
      <div className="w-8 h-8 border-2 border-orange-500 border-t-transparent rounded-full animate-spin" />
    </div>
  )
  if (!admin) return <Navigate to="/console/login" replace />
  return children
}

// ── Maintenance gate: when Maintenance Mode is ON (System Configuration), regular
// users see a calm maintenance screen instead of the app. Super-admins / Admins
// pass through (they administer the toggle). Data access is unaffected; this is a
// user-facing pause. Sits inside SettingsProvider so it reads the global config.
function MaintenanceGate({ children }) {
  const { maintenanceActive, systemConfig } = useSettings()
  if (!maintenanceActive) return children
  let msg = 'System maintenance in progress. We will be back shortly.'
  const raw = systemConfig?.maintenance_message
  if (raw) { try { msg = JSON.parse(raw) } catch { msg = String(raw) } }
  return (
    <div className="min-h-screen flex items-center justify-center px-4">
      <div className="text-center max-w-sm">
        <div className="inline-flex items-center justify-center w-16 h-16 rounded-full mb-5"
          style={{ background: 'rgba(234,179,8,0.12)', border: '1px solid rgba(234,179,8,0.3)' }}>
          <span className="text-4xl">🛠️</span>
        </div>
        <h2 className="text-xl font-bold text-white mb-3">Under maintenance</h2>
        <p className="text-gray-400 text-sm leading-relaxed">{msg}</p>
        <button
          onClick={() => import('./lib/supabase').then(m => m.supabase.auth.signOut())}
          className="mt-6 text-sm text-gray-500 hover:text-green-400 transition-colors">
          Sign out
        </button>
      </div>
    </div>
  )
}

/**
 * Which shell we settled on last time. Read synchronously so the very first
 * paint already matches what this administrator chose, with no wait.
 */
const SHELL_CHOICE_KEY = 'tp_shell_choice'

/** Last resolved choice, or null. Never throws; storage may be disabled. */
function rememberedShellChoice() {
  try {
    const v = localStorage.getItem(SHELL_CHOICE_KEY)
    return v === 'new' ? true : v === 'legacy' ? false : null
  } catch { return null }
}
function rememberShellChoice(useNew) {
  try { localStorage.setItem(SHELL_CHOICE_KEY, useNew ? 'new' : 'legacy') } catch { /* storage off */ }
}

/**
 * Picks the app shell: the new Layout, or the frozen LegacyLayout when an
 * administrator has switched `new_shell` off.
 *
 * THE SHELL MUST NEVER WAIT FOR CONFIG. An earlier version of this held the
 * first paint until the config read settled, bounded at 2.5s. That was a
 * straight violation of the rule that the shell renders immediately and does
 * not block on anything asynchronous, and it charged every single load for a
 * switch almost nobody has flipped.
 *
 * So it paints at once, using the best answer available in this order:
 *   1. the config cache, when SettingsContext has already primed it;
 *   2. the choice resolved on the PREVIOUS load, remembered in localStorage;
 *   3. the default, which is the new shell.
 *
 * The config read is still honoured when it lands: if it disagrees with what we
 * painted, the shell swaps once and the answer is remembered so the next load is
 * correct immediately. That swap only happens on the first load after an admin
 * flips the flag - the case the fallback exists for - rather than on every load
 * for everyone. Re-parenting is the cost of being wrong once, not of being slow
 * always.
 */
function AppShell({ children }) {
  // Subscribing re-renders this component when the config read lands.
  const { systemConfig } = useSettings()
  const [useNew, setUseNew] = useState(() => {
    if (isSystemConfigLoaded()) return shouldUseNewShell()
    const remembered = rememberedShellChoice()
    return remembered === null ? true : remembered
  })

  // Settled only once a FULL read was cached; the key check is a cheaper second
  // witness for the same thing in case the value arrived by another path.
  const settled = isSystemConfigLoaded() || !!(systemConfig && NEW_SHELL_KEY in systemConfig)

  useEffect(() => {
    if (!settled) return
    const actual = shouldUseNewShell()
    rememberShellChoice(actual)
    setUseNew((prev) => (prev === actual ? prev : actual))
  }, [settled, systemConfig])

  const Shell = useNew ? Layout : LegacyLayout
  // Both shells take exactly the same props and children; nothing else about
  // routing, guards or providers differs between the two paths.
  return <Shell>{children}</Shell>
}

// ── Main app wrapped in its own providers (keeps console completely isolated)
function MainApp() {
  return (
    <AuthProvider>
      <SettingsProvider>
      <TenantProvider>
      <CommandPaletteProvider>
        <PwaUpdatePrompt />
        {/* bulk PDF downloads keep running across pages */}
        <PdfExportTray />
        <Suspense fallback={<LoadingSpinner />}>
          <Routes>
            <Route path="/login"          element={<Login />} />
            <Route path="/"               element={<PublicRootRoute />} />
            <Route path="/reset-password" element={<ResetPassword />} />
            {/* PUBLIC company invitation sign-up. The token names the company;
                the database places the account (_signup_context). */}
            <Route path="/invite/:token"  element={<Safe><InviteSignup /></Safe>} />
            {/* PUBLIC account & data deletion page - the URL for the Google Play
                Data Safety form's deletion mechanism. Anon, no app shell. */}
            <Route path="/data-deletion"   element={<Safe><DataDeletion /></Safe>} />
            <Route path="/captcha-bridge"  element={<Safe><CaptchaBridge /></Safe>} />
            <Route path="/delete-account"  element={<LegacyRedirect to="/data-deletion" />} />
            {/* PUBLIC privacy policy - the URL for Play Console App content + Data Safety. */}
            <Route path="/privacy"         element={<Safe><Privacy /></Safe>} />
            <Route path="/privacy-policy"  element={<LegacyRedirect to="/privacy" />} />
            <Route path="/terms"           element={<Safe><Terms /></Safe>} />
            <Route path="/terms-of-service" element={<LegacyRedirect to="/terms" />} />
            <Route path="/support"         element={<Safe><PublicSupport /></Safe>} />
            {/* Store listing support URL. Keep this public so a signed-out
                customer can reach help from https://tyrepulse.app/contact. */}
            <Route path="/contact"         element={<Safe><PublicSupport /></Safe>} />
            <Route path="/status"          element={<Safe><PublicStatus /></Safe>} />
            {/* Public, light-theme, auto-rotating TV/kiosk report viewer (V251/V252
                share token) - ANON, no chrome. The single public report-share surface
                (replaces the retired /display/:token executive board). The
                get_report_snapshot RPC is anon-granted and org-scoped by the token
                row; the page degrades gracefully until the migrations are applied. */}
            <Route path="/report/:token" element={<Safe><ReportShare /></Safe>} />
            <Route path="/workshop-tv/:token" element={<Safe><WorkshopTv /></Safe>} />
            {/* Insurer / authority case summary (anon token link minted from the
                accident case's Share panel). PII-lean by construction: the
                snapshot RPC excludes money + driver fields at the DB level. */}
            <Route path="/accident-portal/:token" element={<Safe><AccidentPortalView /></Safe>} />
            {/* TV display mode: authed, but rendered WITHOUT the Layout chrome */}
            <Route
              path="/display"
              element={
                <ProtectedRoute>
                  <FlagRoute flag="tv_display"><Safe><DisplayDashboard /></Safe></FlagRoute>
                </ProtectedRoute>
              }
            />
            <Route
              path="/*"
              element={
                <ProtectedRoute>
                  <MaintenanceGate>
                  <AppShell>
                    <SubscriptionGate>
                    <ChecklistOnlyGate>
                    {/* Suspense INSIDE the shell. The outer boundary (above
                        Layout) is still there for the public routes, but if it
                        also caught in-app navigation then loading any lazy page
                        unmounted the sidebar, header and the whole frame down
                        to a full-screen spinner - which is why moving between
                        screens felt like the app restarting each time. Scoped
                        here, only the content area swaps. */}
                    <Suspense fallback={<RouteLoading />}>
                    <ModuleStatusGate>
                    <Routes>
                      <Route path="/"            element={<Safe><HomeRoute /></Safe>} />
                      <Route path="/tyres"       element={<Safe><ModuleRoute moduleKey="tyre_records"><TyreRecords /></ModuleRoute></Safe>} />
                      {/* Old address still linked from bookmarks and earlier releases. */}
                      <Route path="/tyre-records" element={<LegacyRedirect to="/tyres" />} />
                      {/* ── Analytics ── */}
                      {/* Merged pages: the old routes below redirect to the page that absorbed them
                          (/analytics, /comparison, /safety-compliance, /tyre-failure-cpk, /workshop,
                          /expense-import, /erp-import). Each lives on as a tab of its keeper. /erp-intake is the owner's upload area and
                          keeps its own page (owner instruction 2026-11-16); it is also a tab of /data-intake. */}
                      <Route path="/analytics"    element={<Navigate to="/advanced-analytics" replace />} />
                      <Route path="/brand-perf"   element={<Safe><ModuleRoute moduleKey="brand_performance"><BrandPerformance /></ModuleRoute></Safe>} />
                      <Route path="/site-comp"    element={<Safe><ModuleRoute moduleKey="site_comparison"><SiteComparison /></ModuleRoute></Safe>} />
                      <Route path="/fleet"        element={<Safe><ModuleRoute moduleKey="fleet_analytics"><FleetAnalytics /></ModuleRoute></Safe>} />
                      <Route path="/kpi"          element={<Safe><ModuleRoute moduleKey="kpi_scorecard"><KpiScorecard /></ModuleRoute></Safe>} />
                      <Route path="/country-comp" element={<Safe><ModuleRoute moduleKey="country_comparison"><CountryComparison /></ModuleRoute></Safe>} />
                      <Route path="/comparison"   element={<Navigate to="/site-comp?tab=periods" replace />} />
                      {/* ── Operations ── */}
                      <Route path="/stock"       element={<Safe><ModuleRoute moduleKey="stock"><StockManagement /></ModuleRoute></Safe>} />
                      <Route path="/budgets"     element={<Safe><ModuleRoute moduleKey="budgets"><Budgets /></ModuleRoute></Safe>} />
                      <Route path="/actions"     element={<Safe><ModuleRoute moduleKey="corrective_actions"><CorrectiveActions /></ModuleRoute></Safe>} />
                      <Route path="/accidents"   element={<Safe><FlagRoute flag="accidents_module"><Accidents /></FlagRoute></Safe>} />
                      <Route path="/accidents/:id" element={<Safe><FlagRoute flag="accidents_module"><AccidentDetail /></FlagRoute></Safe>} />
                      <Route path="/accidents/:id/timeline" element={<Safe><FlagRoute flag="accidents_module"><AccidentCaseTimeline /></FlagRoute></Safe>} />
                      <Route path="/accident-cases" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><AccidentCases /></RoleRoute></Safe>} />
                      <Route path="/claims-summary" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FlagRoute flag="accidents_module"><ClaimsSummary /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/insurance-policies" element={<Safe><RoleRoute allowed={['Admin']}><InsurancePolicies /></RoleRoute></Safe>} />
                      <Route path="/accident-workflow-settings" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><AccidentWorkflowSettings /></RoleRoute></Safe>} />
                      <Route path="/approval-matrix" element={<Safe><RoleRoute allowed={['Admin']}><ApprovalMatrix /></RoleRoute></Safe>} />
                      <Route path="/broadcast" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="broadcast"><Broadcast /></RoleRoute></Safe>} />
                      <Route path="/rca"         element={<Safe><ModuleRoute moduleKey="rca"><RcaRecords /></ModuleRoute></Safe>} />
                      <Route path="/inspections" element={<Safe><ModuleRoute moduleKey="inspections"><Inspections /></ModuleRoute></Safe>} />
                      <Route path="/ai-tyre-inspection" element={<Safe><RoleRoute allowed={['Admin','Manager','Director','Maintenance Supervisor','Tyre Man','Tyre Data Collector']} moduleKey="inspections"><ModuleRoute moduleKey="inspections"><AiTyreInspection /></ModuleRoute></RoleRoute></Safe>} />
<Route path="/alerts"      element={<Safe><ModuleRoute moduleKey="alerts"><Alerts /></ModuleRoute></Safe>} />
                      <Route path="/alert-thresholds" element={<Safe><ModuleRoute moduleKey="alerts"><AlertThresholds /></ModuleRoute></Safe>} />
                      <Route path="/fleet-master"         element={<Safe><ModuleRoute moduleKey="fleet_master"><FleetMaster /></ModuleRoute></Safe>} />
                      <Route path="/vehicle/:assetNo"     element={<Safe><FlagRoute flag="vehicle_360"><Vehicle360 /></FlagRoute></Safe>} />
                      <Route path="/reports"              element={<Safe><ModuleRoute moduleKey="reports"><Reports /></ModuleRoute></Safe>} />
                      <Route path="/report-center"       element={<Safe><ModuleRoute moduleKey="reports"><ReportCenter /></ModuleRoute></Safe>} />
                      <Route path="/scheduled-reports"   element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FlagRoute flag="report_scheduling"><ScheduledReports /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/knowledge-base"       element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="ai_tools"><KnowledgeBase /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/ai-cost-monitor"      element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="ai_tools"><AiCostMonitor /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/ai-administration"    element={<LegacyRedirect to="/console/ai-admin" />} />
                      <Route path="/gate-pass"            element={<Safe><ModuleRoute moduleKey="gate_pass"><GatePass /></ModuleRoute></Safe>} />
                      <Route path="/serial-tracker"       element={<Safe><RoleRoute allowed={['Admin']} moduleKey="serial_tracker"><ModuleRoute moduleKey="serial_tracker"><SerialTracker /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/work-orders"          element={<Safe><ModuleRoute moduleKey="work_orders"><WorkOrdersEntry><WorkOrders /></WorkOrdersEntry></ModuleRoute></Safe>} />
                      <Route path="/my-jobs"              element={<Safe><ModuleRoute moduleKey="work_orders"><MyJobs /></ModuleRoute></Safe>} />
                      <Route path="/workshop-live"        element={<Safe><RoleRoute allowed={['Admin','Manager','Director','Maintenance Supervisor']}><ModuleRoute moduleKey="workshop_live"><WorkshopLive /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/workshop-absence"     element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><WorkshopAbsence /></RoleRoute></Safe>} />
                      <Route path="/workshop-analytics"   element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><WorkshopAnalytics /></RoleRoute></Safe>} />
                      <Route path="/workshop-settings"    element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><WorkshopSettings /></RoleRoute></Safe>} />
                      <Route path="/parts-requests"       element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><PartsRequests /></RoleRoute></Safe>} />
                      <Route path="/maintenance-calendar" element={<Safe><RoleRoute allowed={['Admin']}><MaintenanceCalendar /></RoleRoute></Safe>} />
                      <Route path="/safety-compliance"    element={<Navigate to="/compliance?tab=safety" replace />} />
                      <Route path="/asset-management"     element={<Navigate to="/fleet-master?tab=analysis" replace />} />
                      <Route path="/asset-disposals"       element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="asset_disposals"><AssetDisposals /></RoleRoute></Safe>} />
                      <Route path="/repair-requests"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="repair_requests"><RepairRequests /></RoleRoute></Safe>} />
                      <Route path="/asset-breakdowns"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="asset_breakdowns"><AssetBreakdowns /></RoleRoute></Safe>} />
                      <Route path="/sites"                element={<Safe><ModuleRoute moduleKey="fleet_master"><SiteManagement /></ModuleRoute></Safe>} />
                      <Route path="/inspection-planner"   element={<Safe><InspectionPlanner /></Safe>} />
                      <Route path="/warranty"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director', 'Tyre Man']} moduleKey="warranty"><WarrantyTracker /></RoleRoute></Safe>} />
                      <Route path="/tyre-exchange"        element={<Safe><RoleRoute allowed={['Admin']}><TyreExchange /></RoleRoute></Safe>} />
                      <Route path="/scrap"                element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director', 'Tyre Man']} moduleKey="scrap"><TyreScrapManagement /></RoleRoute></Safe>} />
                      <Route path="/stock-replenishment"  element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><StockReplenishment /></RoleRoute></Safe>} />
                      <Route path="/live-fleet"           element={<Safe><RoleRoute allowed={['Admin']}><LiveFleetStatus /></RoleRoute></Safe>} />
                      <Route path="/compliance"           element={<Safe><RoleRoute allowed={['Admin']}><ComplianceDashboard /></RoleRoute></Safe>} />
                      <Route path="/retread"              element={<Safe><RoleRoute allowed={['Admin']}><RetreadManagement /></RoleRoute></Safe>} />
                      <Route path="/recall-tracker"       element={<Safe><RoleRoute allowed={['Admin']}><RecallTracker /></RoleRoute></Safe>} />
                      <Route path="/tyre-specs"           element={<Safe><RoleRoute allowed={['Admin']}><TyreSpecifications /></RoleRoute></Safe>} />
                      <Route path="/rotation"             element={<Safe><RoleRoute allowed={['Admin']}><RotationSchedule /></RoleRoute></Safe>} />
                      <Route path="/daily-ops"            element={<Safe><ModuleRoute moduleKey="daily_ops"><DailyOps /></ModuleRoute></Safe>} />
                      <Route path="/daily-ops/workshop"   element={<Safe><ModuleRoute moduleKey="daily_ops:workshop"><WorkshopStatus /></ModuleRoute></Safe>} />
                      {/* ── Intelligence ── */}
                      <Route path="/kpi-engine"              element={<Safe><ModuleRoute moduleKey="kpi_scorecard"><EngineeringKpi /></ModuleRoute></Safe>} />
                      <Route path="/kpi-command"             element={<Safe><ModuleRoute moduleKey="kpi_scorecard"><KpiCommandCenter /></ModuleRoute></Safe>} />
                      <Route path="/position-intelligence"   element={<Safe><ModuleRoute moduleKey="position_intelligence"><PositionIntelligence /></ModuleRoute></Safe>} />
                      <Route path="/pressure-intel"          element={<Safe><ModuleRoute moduleKey="pressure_intelligence"><PressureIntelligence /></ModuleRoute></Safe>} />
                      <Route path="/inspection-intelligence" element={<Safe><ModuleRoute moduleKey="inspections"><InspectionIntelligence /></ModuleRoute></Safe>} />
                      <Route path="/root-cause"              element={<Safe><ModuleRoute moduleKey="root_cause_engine"><RootCauseEngine /></ModuleRoute></Safe>} />
                      <Route path="/predictive-maintenance"  element={<Safe><ModuleRoute moduleKey="predictive_maintenance"><PredictiveMaintenance /></ModuleRoute></Safe>} />
                      <Route path="/vendor-intelligence"     element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ModuleRoute moduleKey="vendor_intelligence"><VendorIntelligence /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/driver-management"       element={<Safe><ModuleRoute moduleKey="fleet_master"><DriverManagement /></ModuleRoute></Safe>} />
                      <Route path="/driver-workspace" element={<Safe><RoleRoute allowed={['Driver', 'Admin', 'Manager', 'Director']}><DriverWorkspace /></RoleRoute></Safe>} />
                      <Route path="/driver-concerns" element={<Safe><RoleRoute allowed={['Fleet Supervisor', 'Fleet Foreman', 'Fleet Incharge', 'HR Officer', 'Manager', 'Director', 'Admin']} moduleKey="driver_concerns"><DriverConcerns /></RoleRoute></Safe>} />
                      <Route path="/fleet-intelligence"      element={<Safe><ModuleRoute moduleKey="fleet_intelligence"><FleetIntelligence /></ModuleRoute></Safe>} />
                      <Route path="/fleet-health"            element={<Safe><ModuleRoute moduleKey="fleet_intelligence"><FleetHealthBoard /></ModuleRoute></Safe>} />
                      <Route path="/advanced-analytics"      element={<Safe><ModuleRoute moduleKey="analytics"><AdvancedAnalytics /></ModuleRoute></Safe>} />
                      <Route path="/ai-command-center"       element={<Safe><FlagRoute flag="ai_tools"><ModuleRoute moduleKey="ai_command_center"><AiCommandCenter /></ModuleRoute></FlagRoute></Safe>} />
                      {/* One "Executive" menu entry: opens the executive page this user may open. Each page keeps its own guard. */}
                      <Route path="/executive"               element={<ExecutiveLanding />} />
                      <Route path="/executive-report"        element={<Safe><ModuleRoute moduleKey="executive_report"><ExecutiveReport /></ModuleRoute></Safe>} />
                      <Route path="/board-overview"          element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><BoardOverview /></RoleRoute></Safe>} />
                      <Route path="/tyre-failure-cpk"        element={<Navigate to="/cpk-intelligence?tab=failures" replace />} />
                      <Route path="/maintenance-cost-board"  element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><MaintenanceCostBoard /></RoleRoute></Safe>} />
                      <Route path="/expense-report"          element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ExpenseReport /></RoleRoute></Safe>} />
                      <Route path="/expense-trends"          element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ExpenseTrends /></RoleRoute></Safe>} />
                      <Route path="/cpk-intelligence"        element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ModuleRoute moduleKey="cpk_intelligence"><CpkIntelligence /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/cost-per-m3"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><CostPerM3 /></RoleRoute></Safe>} />
                      <Route path="/sco-costs"               element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ScoCosts /></RoleRoute></Safe>} />
                      <Route path="/sany-invoices"           element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><SanyInvoices /></RoleRoute></Safe>} />
                      <Route path="/sany-delay-penalty"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><SanyDelayPenalty /></RoleRoute></Safe>} />
                      <Route path="/production-m3"           element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ProductionM3 /></RoleRoute></Safe>} />
                      <Route path="/erp-intake"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ErpIntake /></RoleRoute></Safe>} />
                      <Route path="/expense-import"          element={<Navigate to="/data-intake?tab=expenses" replace />} />
                      <Route path="/report-sharing"          element={<Safe><RoleRoute allowed={['Admin']}><ReportSharing /></RoleRoute></Safe>} />
                      <Route path="/forecasting"             element={<Safe><ModuleRoute moduleKey="forecasting"><ForecastingEngine /></ModuleRoute></Safe>} />
                      <Route path="/cost-center"             element={<Safe><ModuleRoute moduleKey="budgets"><CostCenter /></ModuleRoute></Safe>} />
                      <Route path="/benchmark"               element={<Safe><ModuleRoute moduleKey="analytics"><PerformanceBenchmark /></ModuleRoute></Safe>} />
                      <Route path="/procurement"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ModuleRoute moduleKey="stock"><Procurement /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/suppliers"               element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ModuleRoute moduleKey="stock"><SupplierManagement /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/tyre-size"               element={<Safe><ModuleRoute moduleKey="tyre_records"><TyreSizeAnalysis /></ModuleRoute></Safe>} />
                      <Route path="/tyre-lifecycle"          element={<Safe><ModuleRoute moduleKey="tyre_records"><TyreLifecycle /></ModuleRoute></Safe>} />
                      <Route path="/downtime"                element={<Safe><ModuleRoute moduleKey="fleet_analytics"><DowntimeTracker /></ModuleRoute></Safe>} />
                      <Route path="/budget-planner"          element={<Safe><ModuleRoute moduleKey="budgets"><BudgetPlanner /></ModuleRoute></Safe>} />
                      <Route path="/workshop"                element={<Navigate to="/work-orders?tab=analytics" replace />} />
                      <Route path="/fuel-efficiency"         element={<Safe><ModuleRoute moduleKey="fleet_analytics"><FuelEfficiency /></ModuleRoute></Safe>} />
                      <Route path="/continuous-improvement"  element={<Safe><ModuleRoute moduleKey="analytics"><ContinuousImprovement /></ModuleRoute></Safe>} />
                      <Route path="/erp-sync"                element={<Safe><FlagRoute flag="erp_sync"><ModuleRoute moduleKey="erp_sync"><ErpSync /></ModuleRoute></FlagRoute></Safe>} />
                      <Route path="/anomalies"               element={<Safe><ModuleRoute moduleKey="tyre_records"><Anomalies /></ModuleRoute></Safe>} />
                      <Route path="/vehicle-history"         element={<Safe><ModuleRoute moduleKey="fleet_master"><VehicleHistory /></ModuleRoute></Safe>} />
                      {/* Smart Analytics merged into the theme-aware AI Command Center (fixes the black reply background). */}
                      <Route path="/ai"                      element={<LegacyRedirect to="/ai-command-center" />} />
                      {/* ── Data ── */}
                      <Route path="/cleaning"    element={<Safe><ModuleRoute moduleKey="data_cleaning"><DataCleaning /></ModuleRoute></Safe>} />
                      <Route path="/data-reconciliation" element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><DataReconciliation /></RoleRoute></Safe>} />
                      <Route path="/erp-import"  element={<Navigate to="/data-intake?tab=templates" replace />} />
                      <Route path="/audit"       element={<Safe><ModuleRoute moduleKey="audit_trail"><AuditTrail /></ModuleRoute></Safe>} />
                      <Route path="/users"       element={<LegacyRedirect to="/console/users" />} />
                      {/* ── Universal ── */}
                      <Route path="/upload"      element={<Safe><FlagRoute flag="data_intake"><UploadData /></FlagRoute></Safe>} />
                      <Route path="/data-intake" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FlagRoute flag="data_intake"><DataIntakeCenter /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/data-intake/history" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FlagRoute flag="data_intake"><DataIntakeHistory /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/checklists" element={<Safe><Checklists /></Safe>} />
                      <Route path="/checklists/:templateId/run" element={<Safe><ChecklistRun /></Safe>} />
                      <Route path="/checklists/submission/:id" element={<Safe><ChecklistSubmission /></Safe>} />
                      <Route path="/checklist-insights" element={<Safe><RoleRoute allowed={CHECKLIST_AUTHOR_ROLES}><ChecklistInsights /></RoleRoute></Safe>} />
                      <Route path="/checklist-audit" element={<Safe><RoleRoute allowed={CHECKLIST_AUTHOR_ROLES}><ChecklistAuditPack /></RoleRoute></Safe>} />
                      <Route path="/my-checklists" element={<Safe><MyChecklists /></Safe>} />
                      <Route path="/checklist-schedules" element={<Safe><RoleRoute allowed={CHECKLIST_AUTHOR_ROLES}><ChecklistSchedules /></RoleRoute></Safe>} />
                      <Route path="/checklist-builder" element={<Safe><RoleRoute allowed={CHECKLIST_AUTHOR_ROLES}><ChecklistBuilder /></RoleRoute></Safe>} />
                      <Route path="/checklist-builder/:id" element={<Safe><RoleRoute allowed={CHECKLIST_AUTHOR_ROLES}><ChecklistBuilder /></RoleRoute></Safe>} />
                      <Route path="/upload-approvals" element={<Safe><FlagRoute flag="data_intake"><UploadApprovals /></FlagRoute></Safe>} />
                      <Route path="/custom-data" element={<Safe><ModuleRoute moduleKey="custom_data"><CustomData /></ModuleRoute></Safe>} />
                      <Route path="/settings"    element={<Safe><Settings /></Safe>} />
                      <Route path="/request-access" element={<Safe><RequestAccess /></Safe>} />
                      <Route path="/help"        element={<Safe><HelpCenter /></Safe>} />
                      <Route path="/my-problems" element={<Safe><MyProblems /></Safe>} />
                      <Route path="/tyre-age-compliance" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><TyreAgeCompliance /></RoleRoute></Safe>} />
                      <Route path="/roi-calculator"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><RoiCalculator /></RoleRoute></Safe>} />
                      <Route path="/tyre-passport"         element={<Safe><ModuleRoute moduleKey="tyre_passport"><TyrePassport /></ModuleRoute></Safe>} />
                      <Route path="/tyre-passport/:serial" element={<Safe><ModuleRoute moduleKey="tyre_passport"><TyrePassport /></ModuleRoute></Safe>} />
                      <Route path="/fitment-validation"    element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FitmentValidation /></RoleRoute></Safe>} />
                      <Route path="/technician-scorecard"  element={<Safe><RoleRoute allowed={['Admin']}><TechnicianScorecard /></RoleRoute></Safe>} />
                      <Route path="/tco-calculator"        element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><TcoCalculator /></RoleRoute></Safe>} />
                      <Route path="/tyre-pool"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><TyrePool /></RoleRoute></Safe>} />
                      <Route path="/ops-intelligence"      element={<Safe><RoleRoute allowed={['Admin']}><OpsIntelligence /></RoleRoute></Safe>} />
                      <Route path="/fleet-risk-score"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FleetRiskScore /></RoleRoute></Safe>} />
                      <Route path="/rotation-optimizer"    element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><RotationOptimizer /></RoleRoute></Safe>} />
                      <Route path="/cost-scenario-planner" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><CostScenarioPlanner /></RoleRoute></Safe>} />
                      <Route path="/carbon-tracker"        element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><CarbonTracker /></RoleRoute></Safe>} />
                      <Route path="/tpms"                  element={<Safe><RoleRoute allowed={['Admin']}><Tpms /></RoleRoute></Safe>} />
                      <Route path="/contracts"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><Contracts /></RoleRoute></Safe>} />
                      <Route path="/rfid"                  element={<Safe><RoleRoute allowed={['Admin']}><Rfid /></RoleRoute></Safe>} />
                      <Route path="/geofencing"            element={<Safe><RoleRoute allowed={['Admin']}><Geofencing /></RoleRoute></Safe>} />
                      <Route path="/insurance-claims"      element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><InsuranceClaims /></RoleRoute></Safe>} />
                      <Route path="/fuel-cards"            element={<Safe><RoleRoute allowed={['Admin']}><FuelCards /></RoleRoute></Safe>} />
                      <Route path="/certifications"        element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><Certifications /></RoleRoute></Safe>} />
                      <Route path="/policies"              element={<Safe><RoleRoute allowed={['Admin']}><PolicyManagement /></RoleRoute></Safe>} />
                      <Route path="/incidents"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><IncidentReports /></RoleRoute></Safe>} />
                      <Route path="/journeys"              element={<Safe><RoleRoute allowed={['Admin']}><JourneyLog /></RoleRoute></Safe>} />
                      <Route path="/digital-twin"          element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><DigitalTwin /></RoleRoute></Safe>} />
                      <Route path="/digital-twin/:assetNo" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><DigitalTwin /></RoleRoute></Safe>} />
                      <Route path="/parts-catalog"         element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><PartsCatalog /></RoleRoute></Safe>} />
                      <Route path="/parts-catalog/oem-preview" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><OemPartsCatalogPreview /></RoleRoute></Safe>} />
                      <Route path="/combinations"          element={<Safe><RoleRoute allowed={['Admin']}><Combinations /></RoleRoute></Safe>} />
                      <Route path="/dispatch"              element={<Safe><RoleRoute allowed={['Admin']}><Dispatch /></RoleRoute></Safe>} />
                      <Route path="/cold-chain"            element={<Safe><RoleRoute allowed={['Admin']}><ColdChain /></RoleRoute></Safe>} />
                      <Route path="/vehicle-checkinout"    element={<Safe><RoleRoute allowed={['Admin']}><VehicleCheckInOut /></RoleRoute></Safe>} />
                      <Route path="/retread-claims"        element={<Safe><RoleRoute allowed={['Admin']}><RetreadClaims /></RoleRoute></Safe>} />
                      <Route path="/batteries"             element={<Safe><RoleRoute allowed={['Admin']}><Batteries /></RoleRoute></Safe>} />
                      <Route path="/telematics-devices"    element={<Safe><RoleRoute allowed={['Admin']} strict><TelematicsDevices /></RoleRoute></Safe>} />
                      <Route path="/fuel-delivery"         element={<Safe><RoleRoute allowed={['Admin']}><FuelDelivery /></RoleRoute></Safe>} />
                      <Route path="/shifts"                element={<Safe><RoleRoute allowed={['Admin']}><ModuleRoute moduleKey="shifts"><ShiftScheduling /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/workforce-daily" element={<Safe><WorkforceDailyWork /></Safe>} />
                      <Route path="/equipment"             element={<Safe><RoleRoute allowed={['Admin']}><Equipment /></RoleRoute></Safe>} />
                      <Route path="/tyre-service-events"   element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><TyreServiceEvents /></RoleRoute></Safe>} />
                      <Route path="/driver-expenses"       element={<Safe><RoleRoute allowed={['Admin']}><DriverExpenses /></RoleRoute></Safe>} />
                      <Route path="/speed-limiter"         element={<Safe><RoleRoute allowed={['Admin']}><SpeedLimiter /></RoleRoute></Safe>} />
                      <Route path="/driver-documents"      element={<Safe><RoleRoute allowed={['Admin']}><DriverDocuments /></RoleRoute></Safe>} />
                      <Route path="/dvir"                  element={<Safe><RoleRoute allowed={['Admin']}><Dvir /></RoleRoute></Safe>} />
                      <Route path="/requisitions"          element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><Requisitions /></RoleRoute></Safe>} />
                      <Route path="/goods-receipt"         element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><GoodsReceipt /></RoleRoute></Safe>} />
                      <Route path="/store-material-issue"  element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="store_material_issue"><StoreMaterialIssue /></RoleRoute></Safe>} />
                      <Route path="/customers"             element={<Safe><RoleRoute allowed={['Admin']}><Customers /></RoleRoute></Safe>} />
                      <Route path="/fleet-renewal"         element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FleetRenewal /></RoleRoute></Safe>} />
                      <Route path="/dtc"                   element={<Safe><RoleRoute allowed={['Admin']}><DtcDiagnostics /></RoleRoute></Safe>} />
                      <Route path="/engine-hours"          element={<Safe><RoleRoute allowed={['Admin']}><EngineHours /></RoleRoute></Safe>} />
                      <Route path="/odometer-logs"         element={<Safe><ModuleRoute moduleKey="odometer_logs"><OdometerLogs /></ModuleRoute></Safe>} />
                      <Route path="/fleet-utilization"     element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><FleetUtilization /></RoleRoute></Safe>} />
                      <Route path="/pm-programs"           element={<Safe><RoleRoute allowed={['Admin','Manager','Director']}><ModuleRoute moduleKey="pm_programs"><PmPrograms /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/vehicle-washing"       element={<Safe><ModuleRoute moduleKey="vehicle_washing"><VehicleWashing /></ModuleRoute></Safe>} />
                      <Route path="/trips"                 element={<Safe><RoleRoute allowed={['Admin']}><Trips /></RoleRoute></Safe>} />
                      <Route path="/route-optimization"    element={<Safe><RoleRoute allowed={['Admin']}><RouteOptimization /></RoleRoute></Safe>} />
                      <Route path="/charging-sessions"     element={<Safe><RoleRoute allowed={['Admin']}><ChargingSessions /></RoleRoute></Safe>} />
                      <Route path="/load-planning"         element={<Safe><RoleRoute allowed={['Admin']}><LoadPlanning /></RoleRoute></Safe>} />
                      <Route path="/video-telematics"      element={<Safe><RoleRoute allowed={['Admin']}><VideoTelematics /></RoleRoute></Safe>} />
                      <Route path="/toll-transactions"     element={<Safe><RoleRoute allowed={['Admin']}><TollTransactions /></RoleRoute></Safe>} />
                      <Route path="/driver-safety"         element={<Safe><RoleRoute allowed={['Admin']}><DriverSafety /></RoleRoute></Safe>} />
                      <Route path="/gps-tracking"          element={<Safe><RoleRoute allowed={['Admin']}><GpsTracking /></RoleRoute></Safe>} />
                      <Route path="/hours-of-service"      element={<Safe><RoleRoute allowed={['Admin']}><HoursOfService /></RoleRoute></Safe>} />
                      <Route path="/ifta-reporting"        element={<Safe><RoleRoute allowed={['Admin']}><IftaReporting /></RoleRoute></Safe>} />
                      <Route path="/service-requests"      element={<Safe><RoleRoute allowed={['Admin']}><ServiceRequests /></RoleRoute></Safe>} />
                      <Route path="/reservations"          element={<Safe><RoleRoute allowed={['Admin']}><VehicleReservations /></RoleRoute></Safe>} />
                      <Route path="/breakdowns"            element={<Safe><RoleRoute allowed={['Admin']}><BreakdownCallouts /></RoleRoute></Safe>} />
                      <Route path="/weighbridge"           element={<Safe><RoleRoute allowed={['Admin']}><Weighbridge /></RoleRoute></Safe>} />
                      <Route path="/emissions"             element={<Safe><RoleRoute allowed={['Admin']}><Emissions /></RoleRoute></Safe>} />
                      <Route path="/proof-of-delivery"     element={<Safe><RoleRoute allowed={['Admin']}><ProofOfDelivery /></RoleRoute></Safe>} />
                      <Route path="/fuel-theft"            element={<Safe><RoleRoute allowed={['Admin']}><FuelTheftAlerts /></RoleRoute></Safe>} />
                      <Route path="/handovers"             element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director', 'Fleet Supervisor', 'Fleet Incharge']}><VehicleHandover /></RoleRoute></Safe>} />
                      <Route path="/driver-training"       element={<Safe><RoleRoute allowed={['Admin']}><DriverTraining /></RoleRoute></Safe>} />
                      <Route path="/tachograph"            element={<Safe><RoleRoute allowed={['Admin']}><Tachograph /></RoleRoute></Safe>} />
                      <Route path="/bay-scheduling"        element={<Safe><RoleRoute allowed={['Admin']}><BayScheduling /></RoleRoute></Safe>} />
                      <Route path="/sla-dashboard"         element={<Safe><RoleRoute allowed={['Admin']}><SlaDashboard /></RoleRoute></Safe>} />
                      <Route path="/action-center"         element={<Safe><RoleRoute allowed={['Admin']}><ActionCenter /></RoleRoute></Safe>} />
                      <Route path="/driver-coaching"       element={<Safe><RoleRoute allowed={['Admin']}><DriverCoaching /></RoleRoute></Safe>} />
                      <Route path="/heat-intelligence"     element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><HeatIntelligence /></RoleRoute></Safe>} />
                      <Route path="/fleet-groups"          element={<Safe><RoleRoute allowed={['Admin']}><FleetGroups /></RoleRoute></Safe>} />
                      <Route path="/materials"             element={<Safe><RoleRoute allowed={['Admin']}><Materials /></RoleRoute></Safe>} />
                      <Route path="/trip-replay"           element={<Safe><RoleRoute allowed={['Admin']}><TripReplay /></RoleRoute></Safe>} />
                      <Route path="/fleet-optimizer"       element={<Safe><RoleRoute allowed={['Admin']}><FleetOptimizer /></RoleRoute></Safe>} />
                      <Route path="/customer-portal"       element={<Safe><RoleRoute allowed={['Admin']}><CustomerPortal /></RoleRoute></Safe>} />
                      <Route path="/developer-portal"      element={<Safe><RoleRoute allowed={['Admin','Manager','Director','Integration Admin']}><DeveloperPortal /></RoleRoute></Safe>} />
                      <Route path="/taas"                  element={<Safe><RoleRoute allowed={['Admin']}><Taas /></RoleRoute></Safe>} />
                      <Route path="/marketplace"           element={<Safe><RoleRoute allowed={['Admin']}><SupplierMarketplace /></RoleRoute></Safe>} />
                      <Route path="/ocr-scanner"           element={<Safe><RoleRoute allowed={['Admin']}><OcrScanner /></RoleRoute></Safe>} />
                      <Route path="/advanced-search"       element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><AdvancedSearch /></RoleRoute></Safe>} />
                      <Route path="/onboarding-wizard"     element={<Safe><RoleRoute allowed={['Admin']}><OnboardingWizard /></RoleRoute></Safe>} />
                      <Route path="/sso-configuration"     element={<Navigate to="/console/security" replace />} />
                      <Route path="/admin"                 element={<Navigate to="/console" replace />} />
                      <Route path="/holding-company"       element={<Navigate to="/console/organisations" replace />} />
                      <Route path="/org-hierarchy"         element={<Navigate to="/console/organisations" replace />} />
                      <Route path="/scan"        element={<Safe><TyreScan /></Safe>} />
<Route path="/qr-labels"   element={<Safe><RoleRoute allowed={['Admin']}><ModuleRoute moduleKey="qr_labels"><QrLabels /></ModuleRoute></RoleRoute></Safe>} />
                      <Route path="/rfid-registry" element={<Safe><ModuleRoute moduleKey="tyre_records"><RfidRegistry /></ModuleRoute></Safe>} />
                      <Route path="/report-builder"      element={<Safe><RoleRoute allowed={['Admin']}><ReportBuilder /></RoleRoute></Safe>} />
                      <Route path="/dashboard-builder"   element={<Safe><RoleRoute allowed={['Admin']}><DashboardBuilder /></RoleRoute></Safe>} />
                      {/* Internal reference for the shared UI kit. Admin-only: it is a
                          developer surface, not a customer one. */}
                      <Route path="/design-system"       element={<Safe><RoleRoute allowed={['Admin']}><DesignSystem /></RoleRoute></Safe>} />
                      <Route path="/executive-analytics" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']}><ExecutiveAnalytics /></RoleRoute></Safe>} />
                      <Route path="/security-center"     element={<Navigate to="/console/access?tab=security" replace />} />
                      <Route path="/system-health"       element={<Safe><RoleRoute allowed={['Admin']}><SystemHealth /></RoleRoute></Safe>} />
                      <Route path="/tenant-health"       element={<Safe><RoleRoute allowed={['Admin']}><TenantHealth /></RoleRoute></Safe>} />
                      <Route path="/permission-matrix"   element={<Navigate to="/console/access?tab=roles" replace />} />
                      <Route path="/master-access-control" element={<Navigate to="/console/access" replace />} />
                      <Route path="/brand-assets"        element={<Safe><RoleRoute allowed={['Admin']}><BrandAssets /></RoleRoute></Safe>} />
                      {/* ── Commercial: Subscription & Billing (roadmap #6) ── */}
                      <Route path="/billing"             element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="billing"><Billing /></FlagRoute></RoleRoute></Safe>} />
                      {/* ── Automation platform (backend V96–V103; flag OFF until DB applied) ── */}
                      <Route path="/events"              element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="automation_platform"><EventStream /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/approvals"           element={<Safe><FlagRoute flag="automation_platform"><Approvals /></FlagRoute></Safe>} />
                      <Route path="/workflow-settings"   element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="automation_platform"><WorkflowSettings /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/approval-delegations" element={<Safe><RoleRoute allowed={['Admin', 'Manager', 'Director']} moduleKey="approval_delegations"><FlagRoute flag="automation_platform"><ApprovalDelegations /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/automation-rules"    element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="automation_platform"><AutomationRules /></FlagRoute></RoleRoute></Safe>} />
                      <Route path="/integrations"        element={<Safe><RoleRoute allowed={['Admin']}><FlagRoute flag="automation_platform"><Integrations /></FlagRoute></RoleRoute></Safe>} />
                      {/* ── Detail & builder pages (modal→page conversions, Session 15) ── */}
                      <Route path="/asset-management/:assetNo"        element={<Safe><ModuleRoute moduleKey="fleet_master"><AssetDetail /></ModuleRoute></Safe>} />
                      <Route path="/suppliers/:supplierId"             element={<Safe><ModuleRoute moduleKey="stock"><SupplierDetail /></ModuleRoute></Safe>} />
                      <Route path="/driver-management/:driverId"       element={<Safe><ModuleRoute moduleKey="fleet_master"><DriverDetail /></ModuleRoute></Safe>} />
                      <Route path="/workshop/:jobId"                   element={<Safe><ModuleRoute moduleKey="work_orders"><WorkshopJobDetail /></ModuleRoute></Safe>} />
                      <Route path="/recalls/:recallId"                 element={<Safe><RoleRoute allowed={['Admin']} moduleKey="recall_tracker"><RecallDetail /></RoleRoute></Safe>} />
                      <Route path="/workflow-settings/builder/:defId?" element={<Safe><FlagRoute flag="automation_platform"><WorkflowBuilder /></FlagRoute></Safe>} />
                      <Route path="/automation-rules/builder"          element={<Safe><FlagRoute flag="automation_platform"><RuleBuilder /></FlagRoute></Safe>} />
                      <Route path="/automation-rules/builder/:ruleId"  element={<Safe><FlagRoute flag="automation_platform"><RuleBuilder /></FlagRoute></Safe>} />
                      <Route path="*"            element={<NotFound />} />
                    </Routes>
                    </ModuleStatusGate>
                    </Suspense>
                    </ChecklistOnlyGate>
                    </SubscriptionGate>
                  </AppShell>
                  </MaintenanceGate>
                </ProtectedRoute>
              }
            />
          </Routes>
        </Suspense>
      </CommandPaletteProvider>
      </TenantProvider>
      </SettingsProvider>
    </AuthProvider>
  )
}

export default function App() {
  return (
    <QueryClientProvider client={queryClient}>
    <LanguageProvider>
    {/* The v7_startTransition / v7_relativeSplatPath future flags were removed
        when this moved to react-router 7: both are the DEFAULT behaviour there,
        and v7 no longer recognises the names at all (checked against the
        installed dist). Leaving them would read as active configuration while
        doing nothing. Opting in to them on v6 first is what made this upgrade a
        version bump rather than a migration. */}
    <BrowserRouter>
      <Routes>
        {/* ── System Console - completely isolated from main app. The
            ConsoleSurfaceGate keeps BOTH routes (login included) off the
            main-app session: a same-tab /console/login would otherwise sign
            in on the SHARED main-app storage. ── */}
        <Route path="/console/login" element={
          <ConsoleSurfaceGate>
            <ConsoleAuthProvider>
              <Suspense fallback={<LoadingSpinner />}>
                <ConsoleLogin />
              </Suspense>
            </ConsoleAuthProvider>
          </ConsoleSurfaceGate>
        } />
        <Route path="/console/*" element={
          <ConsoleSurfaceGate>
            <ConsoleAuthProvider>
              <ConsoleGuard>
                <Suspense fallback={<LoadingSpinner />}>
                  <ConsoleLayout />
                </Suspense>
              </ConsoleGuard>
            </ConsoleAuthProvider>
          </ConsoleSurfaceGate>
        }>
          <Route index                element={<ConsoleDashboard />} />
          <Route path="organisations" element={<ConsoleOrganizationsHome />} />
          <Route path="users"         element={<ConsoleUsersHome />} />
          <Route path="users/:id"     element={<ConsoleUserDetail />} />
          <Route path="billing"       element={<ConsoleBilling />} />
          <Route path="permissions"   element={<Navigate to="/console/access?tab=roles" replace />} />
          <Route path="ai-usage" element={<ConsoleTabRedirect to="/console/analytics" tab="ai" />} />
          <Route path="audit"         element={<Navigate to="/console/audit-trail" replace />} />
          <Route path="announcements" element={<ConsoleTabRedirect to="/console/notifications" tab="announcements" />} />
          <Route path="config"        element={<ConsoleSettings />} />
          <Route path="appearance"    element={<ConsoleTabRedirect to="/console/config" tab="colours" subParam="asec" />} />
          <Route path="health"        element={<ConsoleSystemHealth />} />
          <Route path="control-center" element={<LegacyRedirect to="/console/database/trust/control" />} />
          <Route path="data-ops" element={<ConsoleTabRedirect to="/console/operations" tab="data-ops" />} />
          <Route path="backups"       element={<LegacyRedirect to="/console/database/backups" />} />
          <Route path="admin-roles"   element={<Navigate to="/console/users" replace />} />
          <Route path="security-audit" element={<ConsoleSecurityAudit />} />
          <Route path="access-reviews" element={<ConsoleAccessReviews />} />
          <Route path="audit-integrity" element={<ConsoleAuditIntegrity />} />
          <Route path="api-keys" element={<ConsoleApiKeys />} />
          <Route path="compliance" element={<ConsoleCompliance />} />
          <Route path="approvals" element={<ConsoleApprovals />} />
          <Route path="tenant-export" element={<ConsoleTabRedirect to="/console/organisations" tab="exports" subParam="etab" />} />
          <Route path="incidents" element={<ConsoleTabRedirect to="/console/alerts" tab="incidents" />} />
          <Route path="jit-elevation" element={<ConsoleJitElevation />} />
          <Route path="access-policies" element={<ConsoleAccessPolicies />} />
          <Route path="audit-trail"   element={<ConsoleAuditTrail />} />
          <Route path="alert-rules" element={<ConsoleTabRedirect to="/console/alerts" tab="rules" />} />
          <Route path="module-control" element={<ConsoleTabRedirect to="/console/flags" tab="modules" />} />
          <Route path="flags" element={<ConsoleFeatureFlags />} />
          <Route path="self-healing" element={<ConsoleTabRedirect to="/console/alerts" tab="self-healing" />} />
          <Route path="database" element={<ConsoleDatabase />} />
          <Route path="database/:section" element={<ConsoleDatabase />} />
          <Route path="database/:section/:view" element={<ConsoleDatabase />} />
          <Route path="storage" element={<ConsoleStorage />} />
          <Route path="data-browser"  element={<LegacyRedirect to="/console/database/browser" />} />
          <Route path="data-cleanup" element={<ConsoleTabRedirect to="/console/operations" tab="cleanup" />} />
          <Route path="duplicates" element={<ConsoleTabRedirect to="/console/operations" tab="duplicates" />} />
          <Route path="import-history" element={<ConsoleTabRedirect to="/console/operations" tab="import-history" />} />
          <Route path="material-master" element={<ConsoleTabRedirect to="/console/operations" tab="material-master" />} />
          <Route path="classification-learning" element={<ConsoleTabRedirect to="/console/operations" tab="classifier" />} />
          <Route path="data-learning" element={<ConsoleTabRedirect to="/console/operations" tab="data-learning" />} />
          <Route path="metric-catalogue" element={<ConsoleTabRedirect to="/console/analytics" tab="metrics" />} />
          <Route path="data-quality" element={<LegacyRedirect to="/console/database/trust/quality" />} />
          <Route path="reconciliation" element={<LegacyRedirect to="/console/database/trust/recon" />} />
          <Route path="pipeline-monitor" element={<ConsoleTabRedirect to="/console/developer" tab="pipeline" />} />
          <Route path="correction-center" element={<LegacyRedirect to="/console/database/trust/cases" />} />
          <Route path="lineage" element={<LegacyRedirect to="/console/database/trust/lineage" />} />
          <Route path="trust-alerts" element={<ConsoleTabRedirect to="/console/alerts" tab="trust" />} />
          <Route path="releases" element={<ConsoleReleases />} />
          <Route path="smart-import" element={<ConsoleTabRedirect to="/console/operations" tab="smart-import" />} />
          <Route path="vehicle-designer" element={<ConsoleTabRedirect to="/console/config" tab="vehicle" subParam="vtab" />} />
          <Route path="platform-map"     element={<ConsolePlatformMap />} />
          <Route path="mobile-app"       element={<ConsoleTabRedirect to="/console/developer" tab="mobile" />} />
          <Route path="developer"        element={<ConsoleDeveloper />} />
          <Route path="navigation"    element={<ConsoleTabRedirect to="/console/config" tab="navigation" subParam="ntab" />} />
          <Route path="crash-reports" element={<ConsoleCrashReports defaultTab="overview" />} />
          <Route path="alerts"        element={<ConsoleAlertCenter />} />
          <Route path="analytics"     element={<ConsoleAnalytics />} />
          <Route path="notifications" element={<ConsoleNotifications />} />
          <Route path="operations"    element={<ConsoleOperations />} />
          <Route path="sessions"      element={<ConsoleTabRedirect to="/console/users" tab="sessions" subParam="stab" />} />
          <Route path="automation"    element={<ConsoleTabRedirect to="/console/developer" tab="automation" />} />
          <Route path="delivery" element={<ConsoleTabRedirect to="/console/notifications" tab="delivery" />} />
          <Route path="support-sessions" element={<ConsoleTabRedirect to="/console/users" tab="support" subParam="sptab" />} />
          <Route path="account-deletions" element={<ConsoleTabRedirect to="/console/users" tab="deletions" subParam="dtab" />} />
          {/* Unified admin + access control hosted from the main app via ConsoleAuthBridge */}
          <Route path="access"        element={<ConsoleAuthBridge><Suspense fallback={<ConsoleModulePlaceholder label="Access Control" />}><ConsoleAccessControl /></Suspense></ConsoleAuthBridge>} />
          <Route path="ai-admin"      element={<ConsoleTabRedirect to="/console/developer" tab="ai" />} />
          <Route path="security"      element={<ConsoleAuthBridge><Suspense fallback={<ConsoleModulePlaceholder label="Security" />}><ConsoleSecurity /></Suspense></ConsoleAuthBridge>} />
          <Route path="system"        element={<Navigate to="/console/health" replace />} />
          <Route path="*"             element={<Navigate to="/console" replace />} />
        </Route>

        {/* ── Main TyrePulse Application ── */}
        <Route path="*" element={<MainApp />} />
      </Routes>
    </BrowserRouter>
    </LanguageProvider>
    </QueryClientProvider>
  )
}
