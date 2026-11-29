import { WorkspaceNavigationContext } from '../contexts/WorkspaceNavigationContext'
import NavEmoji from './ui/NavEmoji'
import useAppShellScrollLock from '../hooks/useAppShellScrollLock'
import { moduleAvailable } from '../lib/workspaceAccess'
import { Fragment, useState, useEffect, useCallback, useMemo, useRef } from 'react'
import { NavLink, useNavigate, useLocation } from 'react-router-dom'
import { motion, AnimatePresence, MotionConfig } from 'framer-motion'
import { useAuth } from '../contexts/AuthContext'
import { isChecklistOnlyRole, isChecklistPathAllowed, CHECKLIST_AUTHOR_ROLES, isChecklistNavVisible, canAuthorChecklists, CHECKLIST_ONLY_ROLES } from '../lib/checklistAccess'
import { navItemAllowedForCustomRole, NAV_MODULE_KEY, governingModuleKey, isPathSwitchedOff } from '../lib/navAccess'
import { ACCESS_ROLES } from '../lib/moduleCatalog'
import { applyNavLayout } from '../lib/navLayout'
import { REPORT_BUILDER_ROUTES, canUseReportBuilder } from '../lib/reportBuilderAccess'
import { isModuleHiddenInContext, isModuleInContext } from '../lib/contextRules'
import { getNavLayout } from '../lib/api/navLayout'
import {
  MAX_FAVORITES, loadFavorites, toggleFavorite, pushRecent, visibleFavorites,
} from '../lib/navFavorites'
import TopBar from './shell/TopBar'
import ModuleRail from './shell/ModuleRail'
import HelpNavigation from './support/HelpNavigation'
import '../pages/helpCenter.css'
import './shell/workspaceShell.css'

// Built-in roles have hardcoded sidebar rules below; any other (non-empty) role
// is an admin-defined CUSTOM role whose sidebar is derived from its module grants.
// The two hand-added names are here because the CUSTOM-ROLE branch below runs
// BEFORE the checklist-only one, and it is deny-by-default. A checklist-only
// role that is not listed here is swallowed by that branch and its sidebar
// rule never runs, so it sees nothing at all. CHECKLIST_ONLY_ROLES and this
// set must stay in step - pinned by src/test/checklistOnlyNav.test.js.
const BUILTIN_NAV_ROLES = new Set([
  ...ACCESS_ROLES, ...CHECKLIST_ONLY_ROLES, 'Store Keeper',
])
const isCustomNavRole = (role) => !!role && !BUILTIN_NAV_ROLES.has(role)
import { useSettings } from '../contexts/SettingsContext'
import {
  LayoutDashboard, CircleDot, Package, DollarSign,
  ClipboardList, Search, Upload, Settings, LogOut,
  Menu, X, Wand2, BarChart2, Shield, ClipboardCheck, ListChecks,
  Bell, GitBranch, Layers, AlertTriangle, Globe, Car, Users, User, Sparkles,
  Sun, Moon, Truck, AlertOctagon, FileText, ShieldCheck, ScanLine, GitCompare, QrCode,
  ChevronDown, ChevronRight,
  Cpu, MapPin, Activity, GitMerge, CalendarClock, Trophy, BarChartBig, Microscope, Bot,
  TrendingUp, BookOpen, Zap, Database, Wrench, Calendar,
  Target, ShoppingCart, HeartPulse, RefreshCw, Clock, Gauge, Fuel,
  RotateCcw, AlertCircle, ArrowLeftRight, FileWarning, LayoutGrid, Coffee,
  Recycle, Radio, PackagePlus, CalendarCheck2, BellRing, Brain, BarChart, Download,
  Webhook, CheckSquare, CreditCard, Palette, LifeBuoy, Share2,
  Award, PackageCheck, Calculator, Siren, ShieldAlert, SlidersHorizontal,
  Leaf, BadgeCheck, ScrollText, Navigation,
  Boxes, Combine, Snowflake, BatteryCharging, Router, Video, Receipt,
  Satellite, Landmark, BookMarked, PhoneCall, Scale,
  Droplet, KeyRound, GraduationCap, FileClock,
  CalendarRange, ListTodo, Thermometer, Network, Play, Code, Repeat, Store, Rocket,
  Wallet, FileCheck, Building2, Lock, ArrowLeft,
  Megaphone, Star,
  Coins, LineChart, FileBarChart,
} from 'lucide-react'
// Branded domain icons (custom Tyre Pulse set) for the clearest fleet/tyre nav
// items. Same ({ size, strokeWidth }) API as Lucide, so they drop straight in.
import TyreIc from './icons/tyre.icon'
import TruckIc from './icons/truck.icon'
import ScrapBinIc from './icons/scrap-bin.icon'
import TyreRotationIc from './icons/tyre-rotation.icon'
import PlyRatingIc from './icons/ply-rating.icon'
import PsiGaugeIc from './icons/psi-gauge.icon'
import FuelPumpIc from './icons/fuel-pump.icon'
import WorkOrderIc from './icons/work-order.icon'
import GatePassIc from './icons/gate-pass.icon'
import WorkshopIc from './icons/workshop.icon'
import SupplierTruckIc from './icons/supplier-truck.icon'
import PurchaseOrderIc from './icons/purchase-order.icon'
import TyreSwapIc from './icons/tyre-swap.icon'
import AnomalyScanIc from './icons/anomaly-scan.icon'
import ForecastTrendIc from './icons/forecast-trend.icon'
import ServiceCalendarIc from './icons/service-calendar.icon'
import StockBoxIc from './icons/stock-box.icon'
import BarcodeScanIc from './icons/barcode-scan.icon'
import OdometerIc from './icons/odometer.icon'
import { supabase } from '../lib/supabase'
import { detectAlertBadgeCount, ALERT_BADGE_MAX_AGE_MS } from '../lib/alertEngine'
import { syncPendingInspections, getPendingCount, getFailedCount, getFailedInspections, retryFailedInspection } from '../lib/offlineQueue'
import { useWakeLock } from '../hooks/useWakeLock'
import { useFeatureFlags } from '../hooks/useFeatureFlags'
import TpLogo from '../assets/logo.svg'
import { getCompanyLogo } from '../lib/api/brandLogo'
import { useTenant } from '../contexts/TenantContext'
import { resolveBrandLogo } from '../lib/brand/library'
import BrandIcon from './ui/BrandIcon'
import InstallPwaPrompt from './InstallPwaPrompt'
import MobileBottomNav from './MobileBottomNav'
import LanguageSwitcher from './LanguageSwitcher'
import ThemeToggle from './ui/ThemeToggle'
import { useLanguage } from '../contexts/LanguageContext'
import OnboardingWizard from './OnboardingWizard'
import CommandPalette from './CommandPalette'
import Breadcrumbs from './ui/Breadcrumbs'
import { useCommandPalette } from '../contexts/CommandPaletteContext'

// Roles that see the analytics/intelligence items. Item-level gating (adminOnly /
// roles) is preserved from the previous group-level gating so the regrouped
// workspaces expose exactly what each role saw before.
const ANALYTICS_ROLES = ['Admin', 'Manager', 'Director']
const A = true // adminOnly shorthand (was the Admin-only "Intelligence" group)

// Data & integration roles (see AuthContext ROLE_DEFAULTS / MIGRATIONS_V107).
// Item-level `roles` gating so these focused roles reach their modules in the
// sidebar without granting full tenant administration.
const ERP_ROLES = ['Admin', 'Integration Admin', 'Data Engineer', 'Automation']
const UPLOAD_ROLES = ['Admin', 'Integration Admin', 'Data Engineer', 'Automation']
const CLEANING_ROLES = ['Admin', 'Integration Admin', 'Data Engineer']
const AUDIT_ROLES = ['Admin', 'Integration Admin']

// Nine operational workspaces (directive Phase 5) + Overview. Every route is
// unchanged - pages are only regrouped and no journey is removed.
// The single "Executive" entry stands for two pages that keep their own access
// rules. It is shown to exactly the people who saw either of the old entries:
// each member below is the old nav item, judged by shouldShowNavItem unchanged.
// (Written without a label on purpose: these are rules, not sidebar items.)
const EXECUTIVE_MEMBERS = [
  { to: '/executive-report', adminOnly: A },
  { to: '/executive-analytics', roles: ANALYTICS_ROLES },
]

const NAV_GROUPS = [
  {
    label: 'Overview',
    items: [
      { to: '/',      label: 'Command Center',    icon: LayoutDashboard, end: true },
      { to: '/action-center',       label: 'Action Center',      icon: ListTodo, adminOnly: A },
      { to: '/approvals',         label: 'Approvals',          icon: CheckSquare, roles: ANALYTICS_ROLES, flag: 'automation_platform' },
      { to: '/my-checklists',          label: 'My Checklists',       icon: ClipboardList },
      { to: '/broadcast',            label: 'Message the Team',   icon: Megaphone, adminOnly: A },
    ],
  },
  {
    label: 'Team Operations',
    items: [
      { to: '/workforce-daily', label: 'Team Work', parent: 'Work', icon: ClipboardCheck },
      { to: '/workshop-absence', label: 'Absence & Attendance', parent: 'People', icon: CalendarCheck2, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/shifts', label: 'Shift Scheduling', parent: 'People', icon: CalendarClock, adminOnly: A },
      { to: '/technician-scorecard', label: 'Technician Scorecard', parent: 'Performance', icon: Award, adminOnly: A },
    ],
  },
  {
    label: 'Fleet & Assets',
    items: [
      { to: '/fleet-master',        label: 'Fleet Master', parent: 'Registry',       icon: TruckIc },
      { to: '/sites',               label: 'Site Management', parent: 'Registry',    icon: MapPin },
      { to: '/fleet-groups',        label: 'Fleet Groups', parent: 'Registry',       icon: Network, adminOnly: A },
      { to: '/combinations',        label: 'Combinations', parent: 'Registry',       icon: Combine, adminOnly: A },
      { to: '/customers',        label: 'Customers', parent: 'Registry',          icon: Building2, adminOnly: A },
      { to: '/vehicle-history',     label: 'Vehicle History', parent: 'Lifecycle',    icon: OdometerIc, adminOnly: A },
      { to: '/asset-disposals',     label: 'Asset Disposal', parent: 'Lifecycle',     icon: Recycle, roles: ANALYTICS_ROLES },
      { to: '/fleet-renewal',     label: 'Fleet Renewal', parent: 'Lifecycle',     icon: Truck, roles: ANALYTICS_ROLES },
      { to: '/batteries',           label: 'Battery Lifecycle', parent: 'Lifecycle',  icon: BatteryCharging, adminOnly: A },
      { to: '/qr-labels',           label: 'QR Labels', parent: 'Identification',          icon: QrCode, adminOnly: A },
      { to: '/rfid',                label: 'RFID Registry', parent: 'Identification',      icon: Radio, adminOnly: A },
      { to: '/engine-hours',        label: 'Engine Hours', parent: 'Meters',       icon: Gauge, adminOnly: A },
      { to: '/odometer-logs',       label: 'Odometer Logs', parent: 'Meters',      icon: Activity },
      { to: '/fleet-utilization',   label: 'Fleet Utilization', parent: 'Meters',  icon: Gauge, roles: ANALYTICS_ROLES },
      { to: '/vehicle-checkinout',  label: 'Vehicle Check In/Out', parent: 'Movement', icon: ArrowLeftRight, adminOnly: A },
      { to: '/handovers',           label: 'Vehicle Handover', parent: 'Movement',   icon: KeyRound, roles: ['Admin', 'Manager', 'Director', 'Fleet Supervisor', 'Fleet Incharge'] },
      { to: '/reservations',        label: 'Vehicle Reservations', parent: 'Movement', icon: BookMarked, adminOnly: A },
      { to: '/gate-pass',       label: 'Gate Pass', parent: 'Movement',          icon: GatePassIc },
    ],
  },
  {
    label: 'Tyre Management',
    items: [
      { to: '/tyres', label: 'Tyre Records', parent: 'Records', icon: TyreIc },
      { to: '/serial-tracker',      label: 'Serial Tracker', parent: 'Records',     icon: BarcodeScanIc, adminOnly: A },
      { to: '/tyre-passport',          label: 'Tyre Passport', parent: 'Records',          icon: ScanLine },
      { to: '/tyre-specs',             label: 'Tyre Specifications', parent: 'Records',    icon: PlyRatingIc, adminOnly: A },
      { to: '/tyre-exchange',          label: 'Tyre Exchange', parent: 'Fitment & Rotation',          icon: TyreSwapIc, adminOnly: A },
      { to: '/rotation',               label: 'Rotation Schedule', parent: 'Fitment & Rotation',      icon: TyreRotationIc, adminOnly: A },
      { to: '/rotation-optimizer',     label: 'Rotation Optimizer', parent: 'Fitment & Rotation',     icon: RotateCcw, roles: ANALYTICS_ROLES },
      { to: '/fitment-validation',     label: 'Fitment Validation', parent: 'Fitment & Rotation',  icon: ShieldCheck, roles: ANALYTICS_ROLES },
      { to: '/tyre-size',              label: 'Size Optimizer', parent: 'Fitment & Rotation',         icon: Layers, adminOnly: A },
      { to: '/pressure-intel',         label: 'Pressure Intelligence', parent: 'Condition',  icon: PsiGaugeIc, adminOnly: A },
      { to: '/tpms',                   label: 'TPMS', parent: 'Condition',                icon: Radio, adminOnly: A },
      { to: '/position-intelligence',  label: 'Position Intelligence', parent: 'Condition',  icon: MapPin, adminOnly: A },
      { to: '/tyre-age-compliance',    label: 'Tyre Time in Service', parent: 'Condition',    icon: ShieldCheck, roles: ANALYTICS_ROLES },
      { to: '/heat-intelligence',      label: 'Heat Intelligence', parent: 'Condition',      icon: Thermometer, roles: ANALYTICS_ROLES },
      { to: '/tyre-lifecycle',         label: 'Tyre Lifecycle', parent: 'Lifecycle',         icon: RefreshCw, adminOnly: A },
      { to: '/tyre-service-events',    label: 'Tyre Service Events', parent: 'Lifecycle',    icon: Activity, roles: ANALYTICS_ROLES },
      { to: '/tyre-pool',           label: 'Tyre Pool', parent: 'Lifecycle',           icon: PackageCheck, roles: ANALYTICS_ROLES },
      { to: '/scrap',               label: 'Scrap Management', parent: 'Lifecycle',    icon: ScrapBinIc, roles: ['Admin', 'Manager', 'Director', 'Tyre Man'] },
      { to: '/retread',                label: 'Retread Management', parent: 'Lifecycle',  icon: Recycle, adminOnly: A },
      { to: '/retread-claims',         label: 'Retread Claims', parent: 'Lifecycle',      icon: Recycle, adminOnly: A },
      { to: '/warranty',       label: 'Warranty Tracker', parent: 'Lifecycle', icon: ShieldCheck, roles: ['Admin', 'Manager', 'Director', 'Tyre Man'] },
      { to: '/brand-perf',   label: 'Brand Performance', parent: 'Performance',  icon: Shield,         roles: ANALYTICS_ROLES },
      { to: '/cpk-intelligence',  label: 'CPK Intelligence', parent: 'Performance',  icon: Gauge,      roles: ANALYTICS_ROLES },
      { to: '/fleet-risk-score',       label: 'Fleet Risk Score', parent: 'Performance',       icon: ShieldAlert, roles: ANALYTICS_ROLES },
      { to: '/digital-twin',           label: 'Digital Twin', parent: 'Performance',           icon: Cpu, roles: ANALYTICS_ROLES },
    ],
  },
  {
    label: 'Workshop & Maintenance',
    items: [
      { to: '/work-orders',     label: 'Work Orders', parent: 'Jobs',        icon: WorkOrderIc },
      { to: '/workshop-live',   label: 'Live Control', parent: 'Jobs',       icon: Activity, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/bay-scheduling',  label: 'Bay Scheduling', parent: 'Jobs',     icon: CalendarRange, adminOnly: A },
      { to: '/service-requests', label: 'Service Requests', parent: 'Jobs',   icon: LifeBuoy, adminOnly: A },
      { to: '/breakdowns',      label: 'Breakdown Callouts', parent: 'Jobs', icon: PhoneCall, adminOnly: A },
      { to: '/repair-requests',     label: 'Repair Requests (RFR)', parent: 'Jobs', icon: ClipboardList, roles: ANALYTICS_ROLES },
      { to: '/asset-breakdowns',    label: 'Breakdown Register', parent: 'Jobs', icon: Wrench, roles: ANALYTICS_ROLES },
      { to: '/pm-programs',     label: 'Preventive Maintenance', parent: 'Maintenance', icon: CalendarClock, roles: ANALYTICS_ROLES },
      { to: '/maintenance-calendar', label: 'Maintenance Calendar', parent: 'Maintenance', icon: Calendar, adminOnly: A },
      { to: '/predictive-maintenance', label: 'Predictive Maintenance', parent: 'Maintenance', icon: ServiceCalendarIc, adminOnly: A },
      { to: '/downtime',        label: 'Downtime Tracker', parent: 'Maintenance',   icon: Clock, adminOnly: A },
      { to: '/dtc',             label: 'DTC Diagnostics', parent: 'Maintenance',    icon: Cpu, adminOnly: A },
      { to: '/vehicle-washing', label: 'Vehicle Washing', parent: 'Maintenance',    icon: Droplet },
      { to: '/parts-requests', label: 'Parts Requests', parent: 'Parts & Tools', icon: Boxes, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/equipment',       label: 'Tool & Equipment', parent: 'Parts & Tools',   icon: Wrench, adminOnly: A },
      { to: '/workshop-analytics', label: 'Workshop Analytics', parent: 'Analysis', icon: TrendingUp, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/maintenance-cost-board', label: 'Maintenance Cost & Tasks', parent: 'Analysis', icon: Wrench, roles: ANALYTICS_ROLES },
      { to: '/workshop-settings', label: 'Workshop Settings', parent: 'Analysis', icon: SlidersHorizontal, roles: ['Admin', 'Manager', 'Director'] },
    ],
  },
  {
    label: 'Inspections & Compliance',
    items: [
      { to: '/inspections',            label: 'Inspections', parent: 'Inspections',         icon: ClipboardCheck },
      { to: '/ai-tyre-inspection', label: 'AI Tyre Inspection', parent: 'Inspections', icon: Activity, roles: ['Admin','Manager','Director','Maintenance Supervisor','Tyre Man','Tyre Data Collector'] },
      { to: '/inspection-planner',     label: 'Inspection Planner', parent: 'Inspections',  icon: CalendarClock },
      { to: '/inspection-intelligence', label: 'Inspection Intelligence', parent: 'Inspections', icon: Activity, adminOnly: A },
      { to: '/dvir',                   label: 'DVIR Reports', parent: 'Inspections',        icon: ClipboardCheck, adminOnly: A },
      { to: '/checklists',             label: 'Checklists', parent: 'Checklists',          icon: ListChecks },
      { to: '/checklist-schedules',    label: 'Checklist Schedules', parent: 'Checklists', icon: Calendar, adminOnly: A },
      { to: '/checklist-insights',     label: 'Checklist Insights', parent: 'Checklists',  icon: ClipboardCheck, adminOnly: A },
      { to: '/checklist-audit',        label: 'Audit Pack',         parent: 'Checklists',  icon: ClipboardCheck, roles: CHECKLIST_AUTHOR_ROLES },
      { to: '/actions',             label: 'Corrective Actions', parent: 'Findings', icon: ClipboardList },
      { to: '/rca',                 label: 'Root Cause', parent: 'Findings',         icon: Search },
      { to: '/root-cause',             label: 'Root Cause Engine', parent: 'Findings',      icon: Microscope, roles: ANALYTICS_ROLES },
      { to: '/anomalies',           label: 'Anomaly Scan', parent: 'Findings',       icon: AnomalyScanIc, adminOnly: A },
      { to: '/compliance',             label: 'Compliance Dashboard', parent: 'Compliance', icon: Shield, adminOnly: A },
      { to: '/certifications',         label: 'Certifications', parent: 'Compliance',      icon: BadgeCheck, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/policies',               label: 'Policy Management', parent: 'Compliance',    icon: ScrollText, adminOnly: A },
      { to: '/emissions',              label: 'Emissions Tests', parent: 'Compliance',     icon: Leaf, adminOnly: A },
      { to: '/hours-of-service',       label: 'Hours of Service', parent: 'Compliance',    icon: Clock, adminOnly: A },
      { to: '/tachograph',             label: 'Tachograph', parent: 'Compliance',          icon: FileClock, adminOnly: A },
      { to: '/speed-limiter',       label: 'Speed Limiter', parent: 'Compliance',      icon: Gauge, adminOnly: A },
      { to: '/alerts',                 label: 'Alerts', parent: 'Alerts',              icon: Bell, adminOnly: A },
      { to: '/alert-thresholds',       label: 'Alert Thresholds', parent: 'Alerts',    icon: BellRing, adminOnly: A },
    ],
  },
  {
    label: 'Drivers & Safety',
    items: [
      { to: '/driver-management',      label: 'Driver Intelligence', icon: Users, adminOnly: A },
      { to: '/driver-workspace',       label: 'Driver workspace', icon: Users, roles: ['Driver', 'Admin', 'Manager', 'Director'] },
      { to: '/driver-concerns',        label: 'Driver Concerns',  icon: ShieldAlert, roles: ['Admin', 'Fleet Supervisor', 'Fleet Foreman', 'Fleet Incharge', 'HR Officer', 'Manager', 'Director'] },
      { to: '/driver-safety',          label: 'Driver Safety',       icon: ShieldAlert, adminOnly: A },
      { to: '/driver-training',        label: 'Driver Training',     icon: GraduationCap, adminOnly: A },
      { to: '/driver-coaching',        label: 'Driver Coaching',     icon: Award, adminOnly: A },
      { to: '/driver-documents',       label: 'Driver Documents',    icon: FileCheck, adminOnly: A },
      { to: '/driver-expenses',        label: 'Driver Expenses',     icon: Wallet, adminOnly: A },
      { to: '/video-telematics',       label: 'Video Telematics',    icon: Video, adminOnly: A },
      { to: '/fuel-theft',             label: 'Fuel Theft Alerts',   icon: Droplet, adminOnly: A },
    ],
  },
  {
    label: 'Monitoring & Logistics',
    items: [
      { to: '/live-fleet',          label: 'Live Fleet Status', parent: 'Live',  icon: Radio, adminOnly: A },
      { to: '/daily-ops',           label: 'Daily Ops', parent: 'Live',          icon: Coffee, adminOnly: A },
      { to: '/daily-ops/workshop',  label: 'Workshop Status', parent: 'Live',    icon: Wrench },
      { to: '/gps-tracking',        label: 'GPS Tracking', parent: 'Live',       icon: Satellite, adminOnly: A },
      { to: '/fleet-health',        label: 'Fleet Health Board', parent: 'Live', icon: HeartPulse, adminOnly: A },
      { to: '/trip-replay',         label: 'Trip Replay', parent: 'Live',        icon: Play, adminOnly: A },
      { to: '/trips',               label: 'Trip History', parent: 'Journeys',       icon: MapPin, adminOnly: A },
      { to: '/journeys',            label: 'Journey Log', parent: 'Journeys',        icon: Navigation, adminOnly: A },
      { to: '/route-optimization',  label: 'Route Optimization', parent: 'Journeys', icon: Navigation, adminOnly: A },
      { to: '/geofencing',          label: 'Geofencing', parent: 'Journeys',         icon: MapPin, adminOnly: A },
      { to: '/dispatch',            label: 'Dispatch Planning', parent: 'Journeys',  icon: Truck, adminOnly: A },
      { to: '/load-planning',       label: 'Load Planning', parent: 'Journeys',      icon: Package, adminOnly: A },
      { to: '/telematics-devices',  label: 'Devices & Integrations', parent: 'Devices', icon: Router, adminOnly: A, strictAdmin: true },
      { to: '/cold-chain',             label: 'Cold-Chain Monitor', parent: 'Devices',  icon: Snowflake, adminOnly: A },
      { to: '/weighbridge',         label: 'Weighbridge', parent: 'Logistics',        icon: Scale, adminOnly: A },
      { to: '/proof-of-delivery',   label: 'Proof of Delivery', parent: 'Logistics',  icon: PackageCheck, adminOnly: A },
      { to: '/toll-transactions',   label: 'Toll Transactions', parent: 'Logistics',  icon: Receipt, adminOnly: A },
      { to: '/fuel-cards',      label: 'Fuel Cards', parent: 'Fuel & Energy',         icon: CreditCard, adminOnly: A },
      { to: '/fuel-delivery',   label: 'Fuel Delivery', parent: 'Fuel & Energy',      icon: Fuel, adminOnly: A },
      { to: '/fuel-efficiency', label: 'Fuel Efficiency', parent: 'Fuel & Energy',    icon: FuelPumpIc, adminOnly: A },
      { to: '/charging-sessions',   label: 'EV Charging', parent: 'Fuel & Energy',        icon: Zap, adminOnly: A },
      { to: '/ifta-reporting',      label: 'IFTA Fuel Tax', parent: 'Fuel & Energy',       icon: Landmark, adminOnly: A },
    ],
  },
  {
    label: 'Inventory & Procurement',
    items: [
      { to: '/stock', label: 'Inventory Control', parent: 'Inventory Control', icon: StockBoxIc },
      { to: '/stock?section=register', label: 'Stock Register', parent: 'Inventory Control', icon: Boxes },
      { to: '/stock?section=locations', label: 'Locations & Bins', parent: 'Inventory Control', icon: Layers },
      { to: '/stock?section=materials', label: 'Material Master', parent: 'Inventory Control', icon: Layers },
      { to: '/stock?section=physical', label: 'Physical Inventory', parent: 'Inventory Control', icon: ClipboardCheck },
      { to: '/stock?section=movements', label: 'Transactions & Transfers', parent: 'Inventory Control', icon: ArrowLeftRight },
      { to: '/stock?section=audits', label: 'Stock Audits', parent: 'Inventory Control', icon: ClipboardCheck },
      { to: '/stock?section=discrepancies', label: 'Discrepancies', parent: 'Inventory Control', icon: AlertTriangle },
      { to: '/stock?section=corrections', label: 'Corrections', parent: 'Inventory Control', icon: FileWarning },
      { to: '/stock?section=controls', label: 'Approvals & Controls', parent: 'Inventory Control', icon: ShieldCheck },
      { to: '/stock?section=tyres', label: 'Tyre Inventory', parent: 'Inventory Control', icon: CircleDot },
      { to: '/stock?section=identification', label: 'Catalog (OEM)', parent: 'Inventory Control', icon: Boxes },
      { to: '/stock?section=valuation', label: 'Valuation', parent: 'Inventory Control', icon: Coins },
      { to: '/stock?section=kpis', label: 'Inventory KPIs', parent: 'Inventory Control', icon: Gauge },
      { to: '/stock?section=classification', label: 'Stock Classification', parent: 'Inventory Control', icon: Layers },
      { to: '/stock?section=planning', label: 'Planning', parent: 'Inventory Control', icon: LineChart },
      { to: '/stock?section=reports', label: 'Inventory Reports', parent: 'Inventory Control', icon: FileBarChart },
      { to: '/stock?section=procurement', label: 'Inventory Purchasing', parent: 'Inventory Control', icon: PurchaseOrderIc },
      { to: '/stock?section=receiving', label: 'Receiving & Issue', parent: 'Inventory Control', icon: PackageCheck },
      { to: '/stock?section=supplier', label: 'Supplier Stock', parent: 'Inventory Control', icon: SupplierTruckIc },
      { to: '/stock-replenishment', label: 'Stock Replenishment', parent: 'Stock', icon: PackagePlus, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/parts-catalog',       label: 'Parts Catalog', parent: 'Stock',       icon: Boxes, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/materials',           label: 'Materials', parent: 'Stock',           icon: Layers, adminOnly: A },
      { to: '/goods-receipt',       label: 'Goods Receipt', parent: 'Stock',       icon: PackageCheck, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/store-material-issue', label: 'Material Issue (MIS)', parent: 'Stock', icon: Receipt, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/procurement',         label: 'Procurement', parent: 'Purchasing',         icon: PurchaseOrderIc, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/requisitions',        label: 'Requisitions', parent: 'Purchasing',        icon: ClipboardList, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/suppliers',           label: 'Supplier Management', parent: 'Purchasing', icon: SupplierTruckIc, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/vendor-intelligence', label: 'Vendor Intelligence', parent: 'Purchasing', icon: Trophy, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/marketplace',         label: 'Supplier Marketplace', parent: 'Purchasing', icon: Store, adminOnly: A },
      { to: '/contracts',           label: 'Contracts', parent: 'Purchasing',           icon: FileText, roles: ['Admin', 'Manager', 'Director'] },
    ],
  },
  {
    label: 'Accidents & Claims',
    items: [
      { to: '/accidents',      label: 'Accidents',       icon: AlertOctagon },
      { to: '/accident-cases', label: 'Accident Cases',  icon: Layers, roles: ANALYTICS_ROLES },
      { to: '/incidents',        label: 'Incident Reports', icon: FileWarning, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/claims-summary', label: 'Claims Summary',  icon: BarChart2, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/insurance-claims', label: 'Insurance Claims', icon: ShieldAlert, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/insurance-policies', label: 'Insurance Policies', icon: Shield, adminOnly: A },
      { to: '/recall-tracker', label: 'Recall Tracker',  icon: AlertCircle, adminOnly: A },
      { to: '/accident-workflow-settings', label: 'Accident Workflow', icon: GitBranch, roles: ANALYTICS_ROLES },
    ],
  },
  {
    label: 'Finance & Commercial',
    items: [
      { to: '/cost-center',         label: 'Cost Center', parent: 'Cost',         icon: Wallet, roles: ANALYTICS_ROLES },
      { to: '/budgets',             label: 'Budgets & Cost', parent: 'Cost',      icon: DollarSign },
      { to: '/budget-planner',      label: 'Budget Planner', parent: 'Cost',      icon: Calculator, roles: ANALYTICS_ROLES },
      { to: '/expense-report',    label: 'Expenses & CPK', parent: 'Cost',    icon: Wallet, roles: ANALYTICS_ROLES },
      { to: '/expense-trends',    label: 'Expense Trends', parent: 'Cost',    icon: TrendingUp, roles: ANALYTICS_ROLES },
      { to: '/cost-scenario-planner', label: 'Cost Scenario Planner', parent: 'Cost', icon: SlidersHorizontal, roles: ANALYTICS_ROLES },
      { to: '/cost-per-m3',       label: 'Cost per M3', parent: 'Production & Vendor',       icon: Layers,     roles: ANALYTICS_ROLES },
      { to: '/production-m3',     label: 'Production (M3)', parent: 'Production & Vendor',    icon: Boxes,      roles: ANALYTICS_ROLES },
      { to: '/sco-costs',         label: 'SCO Cost', parent: 'Production & Vendor',          icon: Receipt,    roles: ANALYTICS_ROLES },
      { to: '/sany-invoices',     label: 'SANY Invoices', parent: 'Production & Vendor',     icon: FileText,   roles: ANALYTICS_ROLES },
      { to: '/sany-delay-penalty', label: 'SANY Delay Penalty', parent: 'Production & Vendor', icon: Clock,     roles: ANALYTICS_ROLES },
      { to: '/roi-calculator',    label: 'ROI Calculator', parent: 'Modelling',    icon: DollarSign, roles: ANALYTICS_ROLES },
      { to: '/tco-calculator',    label: 'TCO Calculator', parent: 'Modelling',    icon: Calculator, roles: ANALYTICS_ROLES },
      { to: '/taas',              label: 'Tyre-as-a-Service', parent: 'Modelling', icon: Repeat, adminOnly: A },
      { to: '/customer-portal',  label: 'Customer Portal', parent: 'Commercial',    icon: Building2, adminOnly: A },
      { to: '/billing',          label: 'Billing & Subscription', parent: 'Commercial', icon: CreditCard, adminOnly: true, flag: 'billing' },
    ],
  },
  {
    label: 'Analytics & Reports',
    items: [
      { to: '/board-overview',    label: 'Board Overview', parent: 'Dashboards',    icon: BarChartBig, roles: ANALYTICS_ROLES },
      { to: '/executive',  label: 'Executive', parent: 'Dashboards',  icon: BookOpen, anyOf: EXECUTIVE_MEMBERS },
      { to: '/advanced-analytics',     label: 'Advanced Analytics', parent: 'Dashboards',     icon: BarChartBig, roles: ANALYTICS_ROLES },
      { to: '/kpi',          label: 'KPI Center', parent: 'KPIs',         icon: ClipboardCheck, roles: ANALYTICS_ROLES },
      { to: '/benchmark',              label: 'Performance Benchmark', parent: 'KPIs',  icon: Target, adminOnly: A },
      { to: '/sla-dashboard',     label: 'SLA Dashboard', parent: 'KPIs',     icon: Target, adminOnly: A },
      { to: '/site-comp',    label: 'Site Comparison', parent: 'Comparison',    icon: Layers,         roles: ANALYTICS_ROLES },
      { to: '/country-comp', label: 'Country Comparison', parent: 'Comparison', icon: Globe,          roles: ANALYTICS_ROLES },
      { to: '/fleet',        label: 'Fleet Analytics', parent: 'Comparison',    icon: GitBranch,      roles: ANALYTICS_ROLES },
      { to: '/fleet-intelligence',     label: 'Fleet Intelligence', parent: 'Intelligence',     icon: Brain, roles: ANALYTICS_ROLES },
      { to: '/ops-intelligence',  label: 'Ops Intelligence', parent: 'Intelligence',  icon: Siren, adminOnly: A },
      { to: '/forecasting',         label: 'Forecasting Engine', parent: 'Intelligence',  icon: ForecastTrendIc, adminOnly: A },
      { to: '/fleet-optimizer',        label: 'Fleet Optimizer', parent: 'Intelligence',        icon: SlidersHorizontal, adminOnly: A },
      { to: '/carbon-tracker',         label: 'Carbon Tracker', parent: 'Intelligence',         icon: Leaf, roles: ANALYTICS_ROLES },
      { to: '/continuous-improvement', label: 'Continuous Improvement', parent: 'Intelligence', icon: Zap, adminOnly: A },
      { to: '/reports',           label: 'Reports', parent: 'Reporting',           icon: FileText },
      { to: '/report-center',     label: 'Report Center', parent: 'Reporting',     icon: ScrollText, roles: ANALYTICS_ROLES },
      { to: '/report-sharing',    label: 'Report Sharing', parent: 'Reporting',    icon: Share2, adminOnly: true },
      { to: '/scheduled-reports', label: 'Scheduled Reports', parent: 'Reporting', icon: CalendarCheck2, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/dashboard-builder', label: 'Dashboard Builder', parent: 'Reporting', icon: LayoutGrid, adminOnly: true },
      { to: '/display',           label: 'TV Display Mode', parent: 'Reporting',   icon: Radio, adminOnly: A },
      { to: '/ai-command-center', label: 'Smart Analytics (AI)', parent: 'AI', icon: Sparkles, adminOnly: A },
      { to: '/knowledge-base',    label: 'Knowledge Base', parent: 'AI',    icon: Brain, adminOnly: A },
      { to: '/ai-cost-monitor',   label: 'AI Cost Monitor', parent: 'AI',   icon: BarChart, adminOnly: A },
    ],
  },
  {
    label: 'Automation',
    items: [
      { to: '/events',            label: 'Event Stream',       icon: Radio, adminOnly: A, flag: 'automation_platform' },
      { to: '/workflow-settings', label: 'Approval Workflows', icon: GitBranch, adminOnly: A, flag: 'automation_platform' },
      { to: '/approval-delegations', label: 'Approval Delegations', icon: ArrowLeftRight, flag: 'automation_platform', roles: ['Admin', 'Manager', 'Director'] },
      { to: '/approval-matrix', label: 'Approval Matrix', icon: ShieldCheck, adminOnly: true },
      { to: '/automation-rules',  label: 'Automation Rules',   icon: Zap, adminOnly: A, flag: 'automation_platform' },
      { to: '/integrations',      label: 'API & Webhooks',     icon: Webhook, adminOnly: A, flag: 'automation_platform' },
    ],
  },
  {
    label: 'Administration',
    items: [
      { to: '/erp-intake',       label: 'ERP Data Intake', parent: 'Data', icon: Layers, roles: ANALYTICS_ROLES },
      { to: '/data-intake',      label: 'Data Intake Center', parent: 'Data', icon: Database, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/upload-approvals', label: 'Upload Approvals', parent: 'Data',   icon: ClipboardList, roles: UPLOAD_ROLES },
      { to: '/cleaning',         label: 'Data Cleaning', parent: 'Data',      icon: Wand2, roles: CLEANING_ROLES },
      { to: '/data-reconciliation', label: 'Data Reconciliation', parent: 'Data', icon: GitCompare, adminOnly: true },
      { to: '/custom-data',      label: 'Custom Data', parent: 'Data',        icon: Database },
      { to: '/erp-sync',            label: 'ERP Sync', parent: 'Data',           icon: Database, roles: ERP_ROLES },
      { to: '/ocr-scanner',      label: 'OCR Scanner', parent: 'Data',        icon: ScanLine, adminOnly: A },
      { to: '/advanced-search',  label: 'Advanced Search', parent: 'Data',    icon: Search, roles: ['Admin', 'Manager', 'Director'] },
      { to: '/brand-assets',     label: 'Brand Assets', parent: 'Organisation',       icon: Palette, adminOnly: true },
      { to: '/onboarding-wizard', label: 'Onboarding Wizard', parent: 'Organisation', icon: Rocket, adminOnly: true },
      { to: '/audit',            label: 'Audit Trail', parent: 'System',        icon: ClipboardList, roles: AUDIT_ROLES },
      { to: '/system-health',    label: 'System Health', parent: 'System',      icon: HeartPulse, adminOnly: true },
      { to: '/tenant-health',    label: 'Usage & Adoption', parent: 'System',   icon: BarChart, adminOnly: true },
      { to: '/developer-portal', label: 'Developer Portal', parent: 'System',   icon: Code, adminOnly: true },
      { to: '/settings',         label: 'Settings', parent: 'System',           icon: Settings },
      { to: '/request-access',   label: 'Request Access', parent: 'System',     icon: KeyRound },
      { to: '/help',             label: 'Help & Support', parent: 'System',     icon: LifeBuoy },
    ],
  },
]

// Sub-headings ("parents") that legitimately belong to each group, derived from
// NAV_GROUPS so it cannot drift. Used as a GUARD at render: a super-admin can move
// an item to a different group in the Navigation Customizer, which would leave its
// `parent` naming a heading that belongs elsewhere. Such an item renders directly
// under its new group instead of inventing a stray heading.
const GROUP_PARENTS = new Map(
  NAV_GROUPS.map((g) => [g.label, new Set(g.items.map((i) => i.parent).filter(Boolean))]),
)

/** Active state for a nav item. A link may carry `?section=`; the path alone cannot tell
 *  the Inventory sections apart, so those compare the section too. */
function navActive(to, pathActive, search) {
  const [path, query] = String(to).split('?')
  if (!pathActive) return false
  const want = query ? new URLSearchParams(query).get('section') : null
  const have = new URLSearchParams(search || '').get('section')
  if (want) return have === want
  return path === '/stock' ? !have : true
}

// Lightweight, icon-free descriptor of the built-in nav (group key = its label,
// item key = its route) for the super-admin Navigation Customizer console page.
// Single source of truth: derived from NAV_GROUPS so the editor can never drift
// from the real sidebar. NAV_GROUPS itself stays the applied definition.
export const NAV_CATALOG = NAV_GROUPS.map((g) => ({
  key: g.label,
  label: g.label,
  items: g.items.map((it) => ({ key: it.to, label: it.label })),
}))

function shouldShowGroup(group, profile) {
  if (!group.groupRoles) return true
  return group.groupRoles.includes(profile?.role)
}

function shouldShowNavItem(item, profile, isFlagEnabled, hasPermission, grantedModules, isSuperAdmin, activeCountry, moduleStatus) {
  // A grouped entry (one menu item for several pages that keep their own access
  // rules): shown when the user would have seen at least one member, each judged
  // by the unchanged rules below, and that member is not switched Off.
  if (Array.isArray(item.anyOf)) {
    return item.anyOf.some((m) => shouldShowNavItem(m, profile, isFlagEnabled, hasPermission, grantedModules, isSuperAdmin, activeCountry, moduleStatus)
      && !(moduleStatus && isPathSwitchedOff(m.to, moduleStatus)))
  }
  // Feature-flag gate first: a disabled capability is hidden entirely, so its
  // nav item never renders (not just redirected at the route).
  if (item.flag && isFlagEnabled && !isFlagEnabled(item.flag)) return false
  // Additive per-user grant override: a built-in-role user explicitly GRANTED
  // this module's access sees the nav item even if the role rules below would
  // reject it. (Revoke is enforced by hasPermission/route guards; this only
  // opens visibility, so we do not hide here.)
  // Report builders are Admin-only and this is checked BEFORE the per-user grant
  // below, so a grant cannot open one. Mirrors isCommandVisible in commandSearch.
  if (REPORT_BUILDER_ROUTES.includes(item.to)
      && !canUseReportBuilder(profile, isSuperAdmin)) return false
  // strictAdmin: Admin / super admin only, before any grant or custom-role
  // rule (Devices & Integrations, owner rule 2026-11-27).
  if (item.strictAdmin) return profile?.role === 'Admin' || isSuperAdmin === true

  // A context rule may remove an item entirely, but only when it explicitly says
  // to. Default is to keep it and dim it (see the render below).
  if (activeCountry && isModuleHiddenInContext(item.to, activeCountry)) return false

  if (item.to === '/odometer-logs') return typeof hasPermission === 'function' && hasPermission('odometer_logs') === true

  // A sidebar link may carry ?section= (Inventory deep links); the module key is the path's.
  const grantKey = NAV_MODULE_KEY[String(item.to).split('?')[0]]
  // The GRANT check uses the same key the route guard resolves (NAV_MODULE_KEY,
  // else the route slug), so a page that has no NAV_MODULE_KEY entry - e.g.
  // /serial-tracker -> 'serial_tracker' - still becomes visible once an admin
  // grants it. The matrix check below deliberately stays NAV_MODULE_KEY-only:
  // widening it to the slug would make permissive built-in roles (Manager,
  // Director) SEE admin-only items they would then be denied at the route.
  const routeGrantKey = governingModuleKey(item.to)
  if (profile?.role !== 'Data Monitor Officer' && routeGrantKey && grantedModules && grantedModules.has(routeGrantKey)) return true
  if (profile?.role === 'Inspector') {
    return item.to === '/inspections' || item.to === '/settings' || item.to === '/request-access'
  }
  // Admin-defined custom roles: sidebar derived from granted module access.
  if (profile?.role === 'Data Monitor Officer' || isCustomNavRole(profile?.role)) {
    return navItemAllowedForCustomRole(item.to, hasPermission)
  }
  // Checklist-only role (Maintenance Supervisor): sidebar shows only checklists.
  if (isChecklistOnlyRole(profile?.role)) {
    return isChecklistPathAllowed(item.to, hasPermission) && isChecklistNavVisible(item.to, profile?.role, isSuperAdmin)
  }
  // The Audit Pack route admits CHECKLIST_AUTHOR_ROLES (and super admins), so the
  // sidebar follows exactly that list.
  if (item.to === '/checklist-audit') return canAuthorChecklists(profile?.role, isSuperAdmin)
  // If this nav item maps to a module, its visibility follows the access matrix +
  // per-user grants/revokes via hasPermission - so an admin turning a module OFF for
  // a role (or revoking a user) actually HIDES it from the sidebar, and turning it
  // on / granting shows it. Admin + Super Admin always resolve true inside hasPermission.
  if (grantKey) return hasPermission(grantKey)
  if (item.adminOnly) return profile?.role === 'Admin' || isSuperAdmin === true
  if (item.roles) return item.roles.includes(profile?.role)
  return true
}

// ── Label resolvers ──────────────────────────────────────────────────────────
// The nav, the sub-headings and the Favourites section must all name a module
// the SAME way, so the lookup + English fallback lives in one place. An
// untranslated key renders the plain English label rather than leaking
// "nav.items./tyres" to the UI.
function tOr(t, key, fallback) {
  const raw = t(key)
  return (!raw || raw === key) ? fallback : raw
}

/** DOM-safe id fragment for a nav group key (keys can carry spaces and '&'). */
function groupDomId(key) {
  return String(key || '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '') || 'group'
}

/** Display label for a nav item's route. */
function navLabelFor(t, to, fallback) {
  return tOr(t, `nav.items.${to}`, fallback)
}

/**
 * Display heading for a group. A super-admin rename in the Navigation Customizer
 * WINS over the translation - they typed that name deliberately.
 */
function groupHeadingFor(t, group) {
  const groupId = group.key || group.label
  const renamed = group.label && group.label !== groupId
  return renamed ? group.label : tOr(t, `nav.groups.${groupId}`, group.label)
}

// Translated role label; a CUSTOM role has no i18n entry, so the raw key
// ("roles.Fleet Supervisor") would leak to the UI - show the plain name instead.
function roleLabel(t, role) {
  if (!role) return ''
  const key = `roles.${role}`
  const v = t(key)
  return v === key ? role : v
}

/**
 * Pin/unpin control for one nav item.
 *
 * Rendered as a SIBLING of the NavLink inside a relative wrapper, never nested
 * inside it: an interactive control inside an anchor is invalid markup and one
 * stray click would navigate instead of pinning. Reveal is pure CSS
 * (group-hover / group-focus-within) - a React hover handler here would set
 * state on the Layout and re-run the permission filter over ~210 nav items on
 * every frame of a mouse movement, which is a defect this sidebar has had before.
 */
function FavStar({ pinned, label, onToggle, t }) {
  const action = pinned
    ? tOr(t, 'nav.favorites.remove', 'Remove from favourites')
    : tOr(t, 'nav.favorites.add', 'Add to favourites')
  return (
    <button
      type="button"
      onClick={onToggle}
      title={`${action}: ${label}`}
      aria-label={`${action}: ${label}`}
      aria-pressed={pinned}
      className={`absolute end-1 top-1/2 -translate-y-1/2 w-5 h-5 flex items-center justify-center
        rounded-md transition-opacity duration-150 focus-visible:opacity-100 hover:bg-[rgba(var(--accent-bright-rgb),0.1)]
        ${pinned
          ? 'opacity-100 text-amber-300'
          : 'opacity-0 text-gray-600 hover:text-amber-300 group-hover/fav:opacity-100 group-focus-within/fav:opacity-100'}`}
    >
      <Star size={11} strokeWidth={2} fill={pinned ? 'currentColor' : 'none'} />
    </button>
  )
}

function roleBadgeClass(role) {
  switch (role) {
    case 'Admin':     return 'bg-red-900/40 text-red-300 border border-red-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Manager':   return 'bg-orange-900/40 text-orange-300 border border-orange-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Inspector': return 'bg-slate-900/40 text-slate-300 border border-slate-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Director':  return 'bg-blue-900/40 text-blue-300 border border-blue-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Tyre Man':  return 'bg-teal-900/40 text-teal-300 border border-teal-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Integration Admin': return 'bg-emerald-900/40 text-emerald-300 border border-emerald-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Data Engineer':     return 'bg-cyan-900/40 text-cyan-300 border border-cyan-700/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    case 'Automation':        return 'bg-gray-800/60 text-gray-300 border border-gray-600/30 text-[10px] px-2 py-0.5 rounded-full font-semibold'
    default:          return 'bg-gray-800/60 text-gray-400 text-[10px] px-2 py-0.5 rounded-full font-semibold'
  }
}

// Mirrors the mobile app's tyre_man tab bar (Inspect · Records · Work Orders ·
// Scan · Profile). Alerts moves to a header bell so the bottom bar stays at the
// five primary field actions, matching the native inspector experience.
const TYRE_MAN_TABS = [
  { to: '/inspections', tk: 'inspect', label: 'Inspect',   icon: ClipboardCheck, end: false },
  { to: '/tyres',       tk: 'records', label: 'Records',   icon: Layers },
  // The person's own assigned jobs. Shown only when Work Orders is switched on for them, so the
  // tab never leads to Access Restricted.
  { to: '/my-jobs',     tk: 'work',    label: 'Work',      icon: Wrench, moduleKey: 'work_orders' },
  { to: '/scan',        tk: 'scan',    label: 'Scan',      icon: ScanLine },
  { to: '/settings',    tk: 'profile', label: 'Profile',   icon: User },
]

function TyreManShell({ children, alertCount, appIcon, customAppIcon }) {
  const hasCustomIcon = Boolean(customAppIcon)
  const { signOut, profile, hasPermission } = useAuth()
  const { t } = useLanguage()
  const location = useLocation()
  const tabs = TYRE_MAN_TABS.filter((tab) => !tab.moduleKey
    || (typeof hasPermission === 'function' && hasPermission(tab.moduleKey) === true))
  const { acquire: acquireWakeLock, release: releaseWakeLock } = useWakeLock()
  const [pendingCount, setPendingCount] = useState(0)
  const [failedCount, setFailedCount]   = useState(0)
  const [retrying, setRetrying]         = useState(false)

  // Force light theme for the TyreMan mobile shell
  useEffect(() => {
    const prev = document.documentElement.classList.contains('dark') ? 'dark' : 'light'
    document.documentElement.classList.remove('dark')
    document.documentElement.classList.add('light')
    return () => {
      // Restore previous theme when TyreMan shell unmounts (e.g. logout)
      const saved = localStorage.getItem('tyrepulse-theme') || prev
      document.documentElement.classList.remove('dark', 'light')
      document.documentElement.classList.add(saved)
    }
  }, [])

  // Acquire wake lock while on inspections checklist
  useEffect(() => {
    const onInspections = location.pathname === '/inspections'
    if (onInspections) {
      acquireWakeLock()
    } else {
      releaseWakeLock()
    }
    return () => releaseWakeLock()
  }, [location.pathname, acquireWakeLock, releaseWakeLock])

  // Sync offline queue when coming back online
  useEffect(() => {
    async function syncAndCount() {
      if (navigator.onLine) {
        await syncPendingInspections(supabase)
      }
      const [pending, failed] = await Promise.all([getPendingCount(), getFailedCount()])
      setPendingCount(pending)
      setFailedCount(failed)
    }
    syncAndCount()
    window.addEventListener('online', syncAndCount)
    return () => window.removeEventListener('online', syncAndCount)
  }, [])

  // Requeue dead-lettered inspections (exhausted their auto-retries) and flush.
  const retryFailedSyncs = useCallback(async () => {
    if (retrying) return
    setRetrying(true)
    try {
      const failed = await getFailedInspections()
      await Promise.all(failed.map(f => retryFailedInspection(f._queueId)))
      if (navigator.onLine) await syncPendingInspections(supabase)
      const [pending, stillFailed] = await Promise.all([getPendingCount(), getFailedCount()])
      setPendingCount(pending)
      setFailedCount(stillFailed)
    } finally {
      setRetrying(false)
    }
  }, [retrying])

  return (
    <MotionConfig reducedMotion="user">
    <div
      className="h-screen min-h-0 flex flex-col overflow-hidden"
      style={{ background: '#f0f5f1', height: '100dvh' }}
    >
      <a href="#main-content" className="tp-skip-link">
        {tOr(t, 'shell.skipToContent', 'Skip to main content')}
      </a>
      {/* Fixed top header - light */}
      <header
        className="fixed top-0 left-0 right-0 z-30 flex items-center justify-between px-4"
        style={{
          height: 'calc(52px + env(safe-area-inset-top))',
          paddingTop: 'env(safe-area-inset-top)',
          background: 'rgba(255,255,255,0.97)',
          borderBottom: '1px solid rgba(var(--accent-rgb),0.15)',
          backdropFilter: 'blur(20px)',
          WebkitBackdropFilter: 'blur(20px)',
          boxShadow: '0 1px 12px rgba(0,0,0,0.06)',
        }}
      >
        <div className="flex items-center gap-2.5">
          <div
            className="w-7 h-7 rounded-lg flex items-center justify-center"
            style={{ background: 'rgba(var(--accent-rgb),0.1)', border: '1px solid rgba(var(--accent-rgb),0.22)' }}
          >
            <BrandIcon src={appIcon} custom={hasCustomIcon} size={16} />
          </div>
          <span
            className="font-extrabold text-sm tracking-tight"
            style={{ color: '#166534' }}
          >
            TyrePulse
          </span>
        </div>

        <div className="flex items-center gap-2">
          {pendingCount > 0 && (
            <span
              className="text-[9px] font-bold px-2 py-0.5 rounded-full"
              style={{ background: '#fef3c7', color: '#92400e', border: '1px solid #fde68a' }}
              title={`${pendingCount} inspection${pendingCount !== 1 ? 's' : ''} queued offline`}
            >
              ⏳ {pendingCount}
            </span>
          )}
          {failedCount > 0 && (
            <button
              type="button"
              onClick={retryFailedSyncs}
              disabled={retrying}
              className="text-[9px] font-bold px-2 py-0.5 rounded-full disabled:opacity-60"
              style={{ background: '#fee2e2', color: '#991b1b', border: '1px solid #fecaca' }}
              title={`${failedCount} inspection${failedCount !== 1 ? 's' : ''} failed to sync, tap to retry`}
            >
              {retrying ? '…' : `⚠ ${failedCount}`}
            </button>
          )}
          <LanguageSwitcher />
          <ThemeToggle
            size={15}
            className="tp-touch-target w-7 h-7 flex items-center justify-center rounded-lg text-gray-500 hover:text-green-600 transition-colors hover:bg-green-500/10"
          />
          <NavLink
            to="/alerts"
            className="tp-touch-target relative w-7 h-7 flex items-center justify-center rounded-lg transition-colors"
            style={{ color: '#6b7280' }}
            aria-label={`Alerts${alertCount > 0 ? ` (${alertCount})` : ''}`}
          >
            <Bell size={15} />
            {alertCount > 0 && (
              <span
                className="absolute -top-0.5 -end-0.5 min-w-[14px] h-[14px] flex items-center justify-center text-[8px] font-bold bg-red-500 text-white rounded-full px-0.5"
                style={{ boxShadow: '0 0 5px rgba(239,68,68,0.5)' }}
              >
                {alertCount > 9 ? '9+' : alertCount}
              </span>
            )}
          </NavLink>
          <span className="text-xs max-w-[84px] truncate" style={{ color: '#6b7280' }}>
            {profile?.full_name}
          </span>
          <button
            type="button"
            onClick={signOut}
            className="tp-touch-target w-7 h-7 flex items-center justify-center rounded-lg transition-colors"
            style={{ color: '#9ca3af' }}
            aria-label="Sign out"
          >
            <LogOut size={14} />
          </button>
        </div>
      </header>

      {/* Role-based first-run onboarding (field light theme) */}
      <OnboardingWizard />

      {/* Scrollable content */}
      <main
        id="main-content"
        tabIndex={-1}
        className="flex-1 min-h-0 min-w-0 overflow-auto overscroll-y-contain px-3 outline-none"
        style={{
          paddingTop: 'calc(52px + env(safe-area-inset-top))',
          paddingBottom: 'calc(66px + env(safe-area-inset-bottom))',
        }}
      >
        {children}
      </main>

      {/* Fixed bottom tab bar - light */}
      <nav
        className="fixed bottom-0 left-0 right-0 z-30"
        aria-label="Tyre Man navigation"
        style={{
          background: 'rgba(255,255,255,0.97)',
          borderTop: '1px solid rgba(var(--accent-rgb),0.15)',
          backdropFilter: 'blur(20px)',
          WebkitBackdropFilter: 'blur(20px)',
          paddingBottom: 'env(safe-area-inset-bottom)',
          boxShadow: '0 -2px 16px rgba(0,0,0,0.06)',
        }}
      >
        <div className="flex items-stretch h-[54px]">
          {tabs.map(({ to, label, tk, icon: Icon, end }) => (
            <NavLink
              key={to}
              to={to}
              end={end}
              style={({ isActive }) => ({
                color: isActive ? 'var(--accent)' : '#9ca3af',
              })}
              className="flex-1 flex flex-col items-center justify-center gap-0.5 transition-all duration-200 active:opacity-60"
            >
              {({ isActive }) => (
                <>
                  <div className="relative">
                    <Icon size={20} strokeWidth={isActive ? 2.2 : 1.7} />
                    {to === '/alerts' && alertCount > 0 && (
                      <span
                        className="absolute -top-1.5 -end-2 min-w-[15px] h-[15px] flex items-center justify-center text-[9px] font-bold bg-red-500 text-white rounded-full px-0.5"
                        style={{ boxShadow: '0 0 6px rgba(239,68,68,0.5)' }}
                      >
                        {alertCount > 9 ? '9+' : alertCount}
                      </span>
                    )}
                  </div>
                  <span className="text-[9.5px] font-semibold tracking-wide">{tk ? t(`shell.tabs.${tk}`) : label}</span>
                </>
              )}
            </NavLink>
          ))}
        </div>
      </nav>
    </div>
    </MotionConfig>
  )
}

// Desktop keeps the module rail visible when the contextual sidebar closes.
const SIDEBAR_EXPANDED = 280
const SIDEBAR_COLLAPSED = 0
// Mobile drawer: min(86vw, MOBILE_DRAWER_MAX) so it fits a 360px phone and does
// not sprawl on a tablet. Was a flat 240px on every device.
const MOBILE_DRAWER_MAX = 360

export default function Layout({ children }) {
  useAppShellScrollLock()
  // useRealtimeSync() REMOVED - it opened 12 postgres_changes subscriptions per open
  // tab and every one of them invalidated a TanStack Query key that NOTHING READS.
  // Measured: 231 pages, 0 call useQuery (only useBilling.js and the dead
  // useSupabaseQuery.js do), so ['tyres'], ['dashboard'], ['work-orders'] and the rest
  // have no reader. The cost was not free: Supabase Realtime decodes WAL and runs
  // realtime.apply_rls() per change PER SUBSCRIBER, and on this instance that WAL
  // decoder is the single largest database consumer by a factor of ~15 - 454,844 calls
  // and 1.19 BILLION buffer accesses over six days against a 256 MB shared_buffers.
  // The live features that genuinely need realtime keep their own subscriptions:
  // useRealtimeAlerts (alerts/notifications/tyre_records), AuthContext (profiles,
  // user_access_grants, module_permissions - the V227 live access refresh),
  // SettingsContext (system_config), WorkshopLive, UploadApprovals, ConsoleSystemHealth.
  // DO NOT re-add a global subscribe-to-everything hook. If a page needs live data,
  // subscribe in that page to that table and consume the payload.

  const auth = useAuth()
  const { profile, hasPermission, grantedModules, isSuperAdmin, moduleStatus } = auth
  const canLoadAlerts = moduleAvailable(auth, 'alerts')
  const alertModules = ['stock', 'corrective_actions', 'tyre_records', 'inspections'].filter(key => moduleAvailable(auth, key)).join(',')
  const { t, isRTL }                        = useLanguage()
  const { branding }                        = useTenant()
  // Org-assigned app icon (V120); falls back to the built-in mark so an
  // unbranded org renders exactly as before. A custom (usually navy/coloured)
  // logo is framed on a light chip via <BrandIcon> so it stays legible on the
  // dark/green badges.
  const customAppIcon = resolveBrandLogo(branding, 'app_icon')
  // Second fallback: the Console -> Report Colors company logo (same chain the
  // PDF reports use), so the org's real mark shows in the header without a
  // separate app-icon upload. Best-effort; the built-in mark still closes the chain.
  const [companyLogo, setCompanyLogo] = useState('')
  useEffect(() => {
    if (customAppIcon) return
    let on = true
    getCompanyLogo().then((url) => { if (on && url) setCompanyLogo(url) }).catch(() => {})
    return () => { on = false }
  }, [customAppIcon])
  const appIcon = customAppIcon || companyLogo || TpLogo
  const hasCustomIcon = Boolean(customAppIcon || companyLogo)
  // `contextKey` changes whenever the working context (country/region/site)
  // changes. It is folded into the routed content's React key below so pages
  // REMOUNT on a context switch. Without it a stale in-flight response can land
  // after the switch and paint the previous country's rows under the new label:
  // 0 pages use react-query and 188 of 247 have no cancellation guard, so this
  // one key is the honest fix rather than retrofitting every page.
  const { activeCountry, contextKey } = useSettings()
  const navigate     = useNavigate()
  const location     = useLocation()

  const { setOpen: setCmdOpen } = useCommandPalette()
  const { isEnabled: isFlagEnabled } = useFeatureFlags()

  const [isMobile, setIsMobile] = useState(
    () => typeof window !== 'undefined' && window.innerWidth < 768,
  )
  const [sidebarOpen, setSidebarOpen] = useState(
    () => typeof window !== 'undefined' ? window.innerWidth >= 768 : true,
  )
  const [collapsedGroups, setCollapsedGroups] = useState(new Set())
  const [selectedWorkspace, setSelectedWorkspace] = useState(null)
  const [moduleQuery, setModuleQuery] = useState('')
  const moduleSearchRef = useRef(null)
  const normalizedModuleQuery = moduleQuery.trim().toLocaleLowerCase()
  const helpWorkspace = location.pathname === '/help' && (!selectedWorkspace || selectedWorkspace === '__help')
  const [alertCount, setAlertCount]           = useState(0)
  // NOTE: there was a `hoveredItem` state here, set by onMouseEnter/onMouseLeave
  // on every nav link and READ BY NOTHING. Moving the mouse across the sidebar
  // therefore re-rendered this whole component, which re-ran the permission
  // filter over ~186 nav items on every frame of the movement. Deleted rather
  // than memoised: dead state is not worth keeping fast. If a hover effect is
  // ever wanted, do it in CSS (:hover) or inside the leaf NavLink, so it cannot
  // re-render the nav tree again.
  // Org-wide sidebar customization (super-admin Navigation Customizer). Loaded
  // once, best-effort; {} → applyNavLayout returns the built-in defaults, so this
  // is a no-op when no layout is configured. Applied BEFORE role/flag filtering
  // below, so gating still runs on the reordered/regrouped set.
  const [navLayout, setNavLayout]             = useState({})

  useEffect(() => {
    let alive = true
    getNavLayout().then((layout) => { if (alive) setNavLayout(layout || {}) }).catch(() => {})
    return () => { alive = false }
  }, [])

  const effectiveGroups = useMemo(() => applyNavLayout(NAV_GROUPS, navLayout), [navLayout])

  // Navigation search filters only the permission-checked catalogue below.
  const matchesModule = (item, group) => !normalizedModuleQuery || [
    navLabelFor(t, item.to, item.label), groupHeadingFor(t, group),
    item.parent && tOr(t, `nav.parents.${item.parent}`, item.parent),
  ].filter(Boolean).some(value => value.toLocaleLowerCase().includes(normalizedModuleQuery))

  useEffect(() => {
    setModuleQuery('')
    const activeGroup = effectiveGroups.find(group => group.items.some(item =>
      item.to === location.pathname || (item.to !== '/' && location.pathname.startsWith(`${item.to}/`)),
    ))
    setSelectedWorkspace(location.pathname === '/help' ? '__help' : activeGroup ? (activeGroup.key || activeGroup.label) : null)
    if (activeGroup) setCollapsedGroups(previous => {
      const next = new Set(previous)
      next.delete(activeGroup.key || activeGroup.label)
      return next
    })
  }, [location.pathname, effectiveGroups])

  // ── Favourites + recents ───────────────────────────────────────────────────
  // Storage holds ROUTES ONLY (see src/lib/navFavorites.js). Everything a
  // favourite renders - its label, its group, and whether the user may open it
  // at all - is resolved HERE, against the same `effectiveGroups` the sidebar
  // draws, so a renamed module cannot show a stale name, a route removed by the
  // Navigation Customizer disappears, and a module revoked in the access matrix
  // can never linger as a clickable shortcut.
  const [favorites, setFavorites] = useState(loadFavorites)
  const [favNote, setFavNote]     = useState('')

  // Route -> the live nav item + its group heading. Built from effectiveGroups
  // BEFORE permission filtering: the filter is applied by `canSeeRoute` below,
  // so there is exactly one permission rule rather than two that can drift.
  const navByRoute = useMemo(() => {
    const map = new Map()
    for (const group of effectiveGroups) {
      const heading = groupHeadingFor(t, group)
      for (const item of group.items || []) {
        if (!item?.to || map.has(item.to)) continue
        map.set(item.to, { item, groupAllowed: shouldShowGroup(group, profile), group: heading, label: navLabelFor(t, item.to, item.label) })
      }
    }
    return map
  }, [effectiveGroups, t, profile])

  // Shape navFavorites expects: { '/route': { label, group } }.
  const navIndex = useMemo(() => {
    const idx = {}
    for (const [route, entry] of navByRoute) idx[route] = { label: entry.label, group: entry.group }
    return idx
  }, [navByRoute])

  // THE permission predicate for a favourite is the sidebar's own
  // `shouldShowNavItem`, called with the same arguments. A favourite must never
  // become a way to reach something the sidebar would hide, so this deliberately
  // does not re-derive the rule. Boolean() matches the sidebar's own truthiness
  // filter exactly, and navFavorites requires a strict `true`.
  const canSeeRoute = useCallback((route) => {
    const entry = navByRoute.get(route)
    if (!entry) return false
    return Boolean(
      shouldShowNavItem(entry.item, profile, isFlagEnabled, hasPermission, grantedModules, isSuperAdmin, activeCountry, moduleStatus)
        && !isPathSwitchedOff(entry.item.to, moduleStatus),
    )
  }, [navByRoute, profile, isFlagEnabled, hasPermission, grantedModules, isSuperAdmin, activeCountry, moduleStatus])

  const workspaceNavigation = useMemo(() => [...navByRoute.values()]
    .filter(entry => entry.groupAllowed && canSeeRoute(entry.item.to))
    .map(entry => ({ ...entry.item, label: entry.label })), [navByRoute, canSeeRoute])

  const railGroups = effectiveGroups.filter(group => shouldShowGroup(group, profile)
    && group.items.some(item => canSeeRoute(item.to))).map(group => {
      const id = group.key || group.label
      const workspaceNames = {
        'Overview': ['overview', LayoutDashboard], 'Fleet & Assets': ['fleet', TruckIc],
        'Tyre Management': ['tyres', TyreIc], 'Workshop & Maintenance': ['workshop', Wrench],
        'Inspections & Compliance': ['inspections', ClipboardCheck], 'Drivers & Safety': ['drivers', Users],
        'Monitoring & Logistics': ['logistics', Navigation], 'Inventory & Procurement': ['inventory', Boxes],
        'Accidents & Claims': ['accidents', ShieldAlert], 'Finance & Commercial': ['finance', Wallet],
        'Analytics & Reports': ['reports', BarChart2], 'Automation': ['automation', Zap], 'Administration': ['admin', Settings],
      }
      const descriptor = workspaceNames[id]
      return { id, label: groupHeadingFor(t, group), shortLabel: descriptor ? tOr(t, `shell.workspaceNames.${descriptor[0]}`, groupHeadingFor(t, group)) : groupHeadingFor(t, group), icon: descriptor?.[1] || LayoutGrid }
    })
  const selectedGroup = !isMobile && railGroups.some(group => group.id === selectedWorkspace)
    ? effectiveGroups.find(group => (group.key || group.label) === selectedWorkspace) : null

  const favoriteItems = useMemo(
    () => visibleFavorites(favorites, navIndex, canSeeRoute)
      .map((f) => ({ ...f, icon: navByRoute.get(f.route)?.item?.icon })),
    [favorites, navIndex, canSeeRoute, navByRoute],
  )
  const favoriteSet = useMemo(() => new Set(favorites), [favorites])

  const toggleFav = useCallback((route) => {
    const wasPinned = favoriteSet.has(route)
    // At the cap navFavorites drops the OLDEST pin so the click still visibly
    // works. That is a pin quietly disappearing, so say it rather than let the
    // user discover it later.
    const willReplace = !wasPinned && favorites.length >= MAX_FAVORITES
    setFavorites(toggleFavorite(route))
    setFavNote(willReplace ? 'full' : '')
  }, [favoriteSet, favorites.length])

  // The "favourites are full" note is transient; it must not outlive the action.
  useEffect(() => {
    if (!favNote) return undefined
    const id = setTimeout(() => setFavNote(''), 5000)
    return () => clearTimeout(id)
  }, [favNote])

  // Record where the user has been. '/' and '/dashboard' are excluded inside
  // pushRecent - everyone lands there, so recording it would push out the real
  // signal. Recents are surfaced in the command palette, not as a second list.
  useEffect(() => { pushRecent(location.pathname) }, [location.pathname])

  // App version label (system_config.app_version). Read from the primed config
  // cache (SettingsContext primes it for authed pages); empty when unset.

  function toggleGroup(label) {
    setCollapsedGroups(prev => {
      const next = new Set(prev)
      if (next.has(label)) next.delete(label)
      else next.add(label)
      return next
    })
  }


  // Responsive breakpoint tracking
  useEffect(() => {
    const mq = window.matchMedia('(max-width: 767px)')
    const handler = e => {
      setIsMobile(e.matches)
      setSidebarOpen(!e.matches)
    }
    mq.addEventListener('change', handler)
    return () => mq.removeEventListener('change', handler)
  }, [])

  // Mobile drawer width. The drawer used to be a fixed 240px on every handset,
  // which is cramped on a 360px phone and wasteful on a tablet. Sized from the
  // viewport instead (min(86vw, 360px)), computed as a NUMBER because framer
  // animates the width and a CSS min() string would not tween. Tracked on
  // resize/orientation change so a rotation does not leave a stale width.
  const [viewportW, setViewportW] = useState(
    () => (typeof window !== 'undefined' ? window.innerWidth : SIDEBAR_EXPANDED),
  )
  useEffect(() => {
    const onResize = () => setViewportW(window.innerWidth)
    window.addEventListener('resize', onResize)
    window.addEventListener('orientationchange', onResize)
    return () => {
      window.removeEventListener('resize', onResize)
      window.removeEventListener('orientationchange', onResize)
    }
  }, [])
  const drawerWidth = Math.min(Math.round(viewportW * 0.86), MOBILE_DRAWER_MAX)

  // Lock body scroll when mobile sidebar is open
  useEffect(() => {
    if (isMobile && sidebarOpen) {
      document.body.style.overflow = 'hidden'
    } else {
      document.body.style.overflow = ''
    }
    return () => { document.body.style.overflow = '' }
  }, [isMobile, sidebarOpen])

  // On mobile, close sidebar on route change; on desktop, re-open ≥1024px
  useEffect(() => {
    if (isMobile) setSidebarOpen(false)
    else if (window.innerWidth >= 1024) setSidebarOpen(true)
  }, [location.pathname, isMobile])

  // Mobile drawer keyboard contract. The drawer is an overlay, so it must behave
  // like one: focus moves INTO it on open (the aside sits before the top bar in
  // the DOM, so Tab from the menu button would otherwise walk the page behind the
  // scrim), Escape closes it, and on close focus goes back to whatever opened it
  // when the drawer took focus with it - exactly the useAnchoredPopover rule, so
  // a keyboard user is never stranded on <body>. Closed, the aside is `inert`
  // below, so ~200 off-screen links stop being invisible tab stops.
  const asideRef = useRef(null)
  const drawerReturnRef = useRef(null)
  const drawerOpen = isMobile && sidebarOpen
  useEffect(() => {
    if (!drawerOpen || typeof document === 'undefined') return undefined
    drawerReturnRef.current = document.activeElement
    const raf = typeof requestAnimationFrame === 'function'
      ? requestAnimationFrame(() => {
        const aside = asideRef.current
        if (aside && !aside.contains(document.activeElement)) {
          aside.querySelector('nav a[href], nav button')?.focus?.()
        }
      })
      : null
    function onKey(e) { if (e.key === 'Escape') setSidebarOpen(false) }
    document.addEventListener('keydown', onKey)
    return () => {
      if (raf != null && typeof cancelAnimationFrame === 'function') cancelAnimationFrame(raf)
      document.removeEventListener('keydown', onKey)
      const back = drawerReturnRef.current
      drawerReturnRef.current = null
      const active = document.activeElement
      const orphaned = !active || active === document.body || asideRef.current?.contains(active)
      if (orphaned && back && back.isConnected && typeof back.focus === 'function') back.focus()
    }
  }, [drawerOpen])

  useEffect(() => {
    let cancelled = false
    setAlertCount(0)
    if (!canLoadAlerts || !alertModules) return
    async function fetchAlertCount() {
      // A hidden tab is a TV left on or a background window; refreshing a badge
      // nobody can see is pure cost. The visibility listener below catches up the
      // moment it is looked at again, so nothing goes stale in front of a user.
      if (typeof document !== 'undefined' && document.hidden) return
      try {
        const country = activeCountry !== 'All' ? activeCountry : null
        const dismissed = (() => {
          try { return new Set(JSON.parse(localStorage.getItem('tp_dismissed_alerts') || '[]')) }
          catch { return new Set() }
        })()
        const count = await detectAlertBadgeCount(supabase, country, dismissed, alertModules.split(','), {
          key: [profile?.id, country, alertModules, profile?.site, (profile?.sites || []).join(',')].join('|'),
          maxAgeMs: ALERT_BADGE_MAX_AGE_MS,
        })
        if (!cancelled) setAlertCount(count)
      } catch { /* ignore */ }
    }
    // Deferred off the cold-load path. The badge is a background number that no
    // one reads in the first second, and firing it during mount put its queries
    // in contention with the queries of the page the user actually opened.
    const kick = setTimeout(fetchAlertCount, 3000)
    const iv = setInterval(fetchAlertCount, 5 * 60 * 1000)
    document.addEventListener('visibilitychange', fetchAlertCount)
    return () => {
      cancelled = true
      clearTimeout(kick)
      clearInterval(iv)
      document.removeEventListener('visibilitychange', fetchAlertCount)
    }
  }, [activeCountry, canLoadAlerts, alertModules, profile?.id, profile?.site, profile?.sites])

  useEffect(() => {
    function onKeyDown(e) {
      if ((e.metaKey || e.ctrlKey) && e.key === 'k') { e.preventDefault(); setCmdOpen(v => !v) }
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [setCmdOpen])



  if (profile?.role === 'Tyre Man') {
    return <TyreManShell alertCount={alertCount} appIcon={appIcon} customAppIcon={hasCustomIcon ? appIcon : null}><WorkspaceNavigationContext.Provider value={workspaceNavigation}>{children}</WorkspaceNavigationContext.Provider></TyreManShell>
  }

  const navItemVariants = {
    hidden: { opacity: 0, x: -8 },
    visible: { opacity: 1, x: 0 },
  }

  return (
    // reducedMotion="user": framer-motion is JS-driven, so the CSS
    // prefers-reduced-motion rule in index.css never reached the sidebar slide,
    // the group accordions or the page-enter transition. This makes every motion
    // component in the shell honour the OS setting; nothing changes otherwise.
    <MotionConfig reducedMotion="user">
    <div className="flex h-screen min-h-0 overflow-hidden" style={{ background: 'transparent', height: '100dvh' }}>
      <a href="#main-content" className="tp-skip-link">
        {tOr(t, 'shell.skipToContent', 'Skip to main content')}
      </a>

      {/* ── Mobile backdrop ──────────────────────────────────────────────────── */}
      <AnimatePresence>
        {isMobile && sidebarOpen && (
          <motion.div
            key="mobile-backdrop"
            className="fixed inset-0 z-40"
            style={{ background: 'rgba(0,0,0,0.75)', backdropFilter: 'blur(4px)' }}
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.2 }}
            onClick={() => setSidebarOpen(false)}
          />
        )}
      </AnimatePresence>

      {!isMobile && <ModuleRail groups={railGroups} selected={selectedGroup ? selectedWorkspace : null}
        appIcon={appIcon} hasCustomIcon={hasCustomIcon} helpActive={helpWorkspace}
        onHelp={() => { setSelectedWorkspace('__help'); setSidebarOpen(true) }}
        onSelect={id => { setSelectedWorkspace(id); setModuleQuery(''); setSidebarOpen(true) }} />}

      {/* ── Sidebar ─────────────────────────────────────────────────────────── */}
      <motion.aside
        ref={asideRef}
        // Off-screen drawer: out of the tab order and the accessibility tree.
        inert={!sidebarOpen ? true : undefined}
        role={drawerOpen ? 'dialog' : undefined}
        aria-modal={drawerOpen ? true : undefined}
        aria-label={drawerOpen ? tOr(t, 'shell.menu', 'Menu') : undefined}
        // RTL: the drawer belongs to the start edge, which is the RIGHT in
        // Arabic, and it slides out towards that edge.
        className={`tp-workspace-sidebar min-h-0 flex-shrink-0 flex flex-col ${isMobile ? `fixed top-0 ${isRTL ? 'right-0' : 'left-0'} h-full z-50` : 'relative z-20'}`}
        animate={
          isMobile
            ? { x: sidebarOpen ? 0 : (isRTL ? drawerWidth : -drawerWidth), width: drawerWidth }
            : { width: sidebarOpen ? SIDEBAR_EXPANDED : SIDEBAR_COLLAPSED, x: 0 }
        }
        transition={{ duration: 0.28, ease: [0.22, 1, 0.36, 1] }}
        style={{ overflow: 'hidden' }}
      >
        {/* subtle inner glow at bottom of sidebar */}
        <div className="absolute bottom-0 left-0 right-0 h-32 pointer-events-none"
          style={{ background: 'linear-gradient(0deg, rgba(var(--accent-rgb),0.04) 0%, transparent 100%)' }} />

        {/* ── Logo row ──────────────────────────────────────────────────────── */}
        <div
          className={`flex items-center h-[64px] px-3 flex-shrink-0 ${!sidebarOpen ? 'justify-center' : ''}`}
          style={{ borderBottom: '1px solid rgba(var(--accent-rgb),0.1)' }}
        >
          <div className="tp-workspace-heading">
            {isMobile && <BrandIcon src={appIcon} custom={hasCustomIcon} size={24} />}
            <span>{helpWorkspace ? t('shell.helpHub.title') : selectedGroup ? groupHeadingFor(t, selectedGroup) : tOr(t, 'shell.allModules', 'All modules')}</span>
          </div>

          {isMobile && (
          <button
            type="button"
            onClick={() => setSidebarOpen(!sidebarOpen)}
            title={isMobile
              ? tOr(t, 'shell.closeMenu', 'Close menu')
              : (sidebarOpen ? tOr(t, 'shell.collapseSidebar', 'Collapse sidebar') : tOr(t, 'shell.expandSidebar', 'Expand sidebar'))}
            aria-label={isMobile
              ? tOr(t, 'shell.closeMenu', 'Close menu')
              : (sidebarOpen ? tOr(t, 'shell.collapseSidebar', 'Collapse sidebar') : tOr(t, 'shell.expandSidebar', 'Expand sidebar'))}
            aria-expanded={isMobile ? undefined : sidebarOpen}
            className="tp-touch-target flex-shrink-0 w-6 h-6 flex items-center justify-center rounded-lg text-gray-600 hover:text-[var(--brand-electric)] transition-all duration-200 hover:bg-[rgba(var(--accent-bright-rgb),0.1)]"
          >
            <motion.div animate={{ rotate: sidebarOpen ? 0 : 180 }} transition={{ duration: 0.22 }}>
              {sidebarOpen ? <X size={13} /> : <Menu size={13} />}
            </motion.div>
          </button>
          )}
        </div>

        {!helpWorkspace && <div className="tp-module-search-wrap">
          {sidebarOpen ? (
            <div className="tp-module-search">
              <Search size={15} aria-hidden="true" />
              <input
                ref={moduleSearchRef}
                type="search"
                value={moduleQuery}
                onChange={event => setModuleQuery(event.target.value)}
                onKeyDown={event => {
                  if (event.key === 'Escape' && moduleQuery) {
                    event.preventDefault()
                    event.stopPropagation()
                    setModuleQuery('')
                  }
                }}
                aria-label={tOr(t, 'shell.findModule', 'Find a module')}
                placeholder={tOr(t, 'shell.findModule', 'Find a module')}
              />
              {moduleQuery && <button type="button" onClick={() => { setModuleQuery(''); moduleSearchRef.current?.focus() }}
                aria-label={tOr(t, 'common.clearSearch', 'Clear search')}><X size={14} /></button>}
            </div>
          ) : (
            <button className="tp-rail-search" type="button"
              title={tOr(t, 'shell.findModule', 'Find a module')}
              aria-label={tOr(t, 'shell.findModule', 'Find a module')}
              onClick={() => { setSidebarOpen(true); requestAnimationFrame(() => moduleSearchRef.current?.focus()) }}>
              <Search size={17} />
            </button>
          )}
        </div>}

        {/* ── Nav ────────────────────────────────────────────────────────────── */}
        <nav
          aria-label={tOr(t, 'shell.primaryNav', 'Main navigation')}
          className="flex-1 min-h-0 overflow-y-auto overscroll-y-contain py-1.5 px-2"
          style={{ scrollbarWidth: 'thin' }}
        >
          {helpWorkspace ? <HelpNavigation /> : <>
          {/* ── Favourites ───────────────────────────────────────────────────
              Pinned at the top, above the groups, and only when the user has at
              least one favourite they can actually open. Collapsed (icon-only)
              sidebar skips it: there is no room for a second icon list and the
              star control needs a label to be meaningful. */}
          {sidebarOpen && !selectedGroup && !normalizedModuleQuery && favoriteItems.length > 0 && (
            <div className="mb-1" data-testid="nav-favorites">
              <p className="px-2.5 pt-2 pb-1.5 text-[9.5px] font-bold uppercase tracking-[0.11em] text-gray-700">
                {tOr(t, 'shell.pinned', 'Pinned')}
              </p>
              {favNote === 'full' && (
                <p className="px-2.5 pb-1.5 text-[9.5px] leading-snug" style={{ color: 'var(--text-dim)' }}>
                  {tOr(t, 'nav.favorites.full', 'Favourites are full, so the oldest pin was replaced.')}
                </p>
              )}
              {favoriteItems.map(({ route, label, group: favGroup, icon: FavIcon }) => (
                <div key={route} className="relative group/fav">
                  <NavLink
                    to={route}
                    end={route === '/'}
                    aria-current={navActive(route, true, location.search) ? 'page' : false}
                    title={favGroup ? `${favGroup}: ${label}` : label}
                    className={({ isActive }) =>
                      `relative flex items-center gap-2.5 ps-2.5 pe-7 py-[6.5px] rounded-xl text-[12.5px] font-medium
                       transition-all duration-150 mb-px group
                       ${navActive(route, isActive, location.search) ? 'text-[var(--accent-ink)]' : 'text-gray-600 hover:text-gray-200'}`
                    }
                    style={({ isActive }) => navActive(route, isActive, location.search) ? {
                      background: 'linear-gradient(135deg, rgba(var(--accent-rgb),0.16) 0%, rgba(var(--accent-rgb),0.07) 100%)',
                      border: '1px solid rgba(var(--accent-rgb),0.24)',
                    } : { border: '1px solid transparent' }}
                  >
                    {FavIcon
                      ? <FavIcon size={13.5} strokeWidth={1.8} className="flex-shrink-0" />
                      : <Star size={13.5} strokeWidth={1.8} className="flex-shrink-0" />}
                    <span className="truncate leading-none">{label}</span>
                  </NavLink>
                  <FavStar pinned label={label} t={t} onToggle={() => toggleFav(route)} />
                </div>
              ))}
              <div className="mt-1.5 mx-2.5" style={{ borderTop: '1px solid rgba(var(--accent-rgb),0.12)' }} />
            </div>
          )}

          {effectiveGroups.map((group) => {
            const { items } = group
            if (selectedGroup && !normalizedModuleQuery && group !== selectedGroup) return null
            // Stable identity = the group's default key (survives renames) for the
            // React key, collapse state, and translation lookup.
            const groupId = group.key || group.label
            if (!shouldShowGroup(group, profile)) return null
            const visibleItems = items.filter(item => shouldShowNavItem(item, profile, isFlagEnabled, hasPermission, grantedModules, isSuperAdmin, activeCountry, moduleStatus) && !isPathSwitchedOff(item.to, moduleStatus) && matchesModule(item, group))
            if (visibleItems.length === 0) return null
            const isCollapsed = !normalizedModuleQuery && collapsedGroups.has(groupId)
            const groupHeading = groupHeadingFor(t, group)
            return (
              <div key={groupId} className="mb-0.5">
                {sidebarOpen && (
                  <button
                    type="button"
                    onClick={() => toggleGroup(groupId)}
                    disabled={Boolean(normalizedModuleQuery)}
                    aria-expanded={!isCollapsed}
                    aria-controls={`nav-group-${groupDomId(groupId)}`}
                    className="w-full flex items-center justify-between px-2.5 pt-3 pb-1.5 group/sec cursor-pointer"
                  >
                    <span className="text-[9.5px] font-bold uppercase tracking-[0.11em] text-gray-700 group-hover/sec:text-gray-500 transition-colors">
                      {groupHeading}
                    </span>
                    <motion.div
                      animate={{ rotate: isCollapsed ? -90 : 0 }}
                      transition={{ duration: 0.18 }}
                    >
                      <ChevronDown size={9} className="text-gray-700 group-hover/sec:text-gray-500 transition-colors" />
                    </motion.div>
                  </button>
                )}

                <AnimatePresence initial={false}>
                  {(!isCollapsed || !sidebarOpen) && (
                    <motion.div
                      key={groupId + '-items'}
                      id={`nav-group-${groupDomId(groupId)}`}
                      initial={{ height: 0, opacity: 0 }}
                      animate={{ height: 'auto', opacity: 1 }}
                      exit={{ height: 0, opacity: 0 }}
                      transition={{ duration: 0.22, ease: [0.22, 1, 0.36, 1] }}
                      style={{ overflow: 'hidden' }}
                    >
                      {visibleItems.map(({ to, label: lbl, icon: Icon, end, parent }, _i) => {
                        const navLabel = navLabelFor(t, to, lbl)
                        // Items arrive already ordered by parent, so a sub-heading is
                        // drawn when the parent changes. Guarded by GROUP_PARENTS so a
                        // regrouped item cannot render a heading from another group.
                        // Context rules: a module that does not apply in the current
                        // working location is DIMMED, not removed, because "no data
                        // here yet" and "cannot apply here" look identical from the
                        // outside and hiding the first would stop the first record
                        // ever being entered. Only a rule that explicitly asks to
                        // hide removes an item, and none does today.
                        const _outOfContext = !isModuleInContext(to, activeCountry)
                        const _prevParent = _i > 0 ? visibleItems[_i - 1].parent : null
                        const _showParent = sidebarOpen && parent && parent !== _prevParent
                          && GROUP_PARENTS.get(groupId)?.has(parent)
                        return (
                        <Fragment key={to}>
                        {_showParent && (
                          <p className="px-3 pt-2 pb-1 text-[9px] font-semibold uppercase tracking-[0.09em]"
                             style={{ color: 'var(--text-dim)' }}>
                            {(() => {
                              // Same fallback contract as the group/item labels: an
                              // untranslated key renders the plain English heading
                              // rather than leaking "nav.parents.Registry".
                              const k = `nav.parents.${parent}`
                              const raw = t(k)
                              return (!raw || raw === k) ? parent : raw
                            })()}
                          </p>
                        )}
                        <div className="relative group/fav">
                        <NavLink
                          to={to}
                          aria-label={navLabel}
                          end={end}
                          // NavLink marks every `/stock?section=...` link as the
                          // current page (it compares the path only); light mode
                          // paints aria-current, so all Inventory items looked
                          // selected. Only the matching section is "page".
                          aria-current={navActive(to, true, location.search) ? 'page' : false}
                          title={_outOfContext
                            ? `${navLabel} - no data in ${activeCountry}`
                            : (!sidebarOpen ? navLabel : undefined)}
                          className={({ isActive: _ia }) =>
                            `relative flex items-center gap-2.5 py-[6.5px] rounded-xl text-[12.5px] font-medium
                             transition-all duration-150 mb-px group
                             ${sidebarOpen ? 'ps-2.5 pe-7' : 'px-2.5 justify-center'}
                             ${navActive(to, _ia, location.search) ? 'text-[var(--accent-ink)]' : 'text-gray-600 hover:text-gray-200'}`
                          }
                          // ONE style prop. There used to be two on this element:
                          // the out-of-context dimming came first and JSX let the
                          // later one silently replace it, so the documented
                          // "dimmed, not removed" state was never actually drawn.
                          style={({ isActive: _ia }) => ({
                            ...(navActive(to, _ia, location.search) ? {
                              background: 'linear-gradient(135deg, rgba(var(--accent-rgb),0.16) 0%, rgba(var(--accent-rgb),0.07) 100%)',
                              border: '1px solid rgba(var(--accent-rgb),0.24)',
                              boxShadow: '0 0 18px rgba(var(--accent-rgb),0.1), inset 0 1px 0 rgba(var(--accent-rgb),0.05)',
                            } : {
                              border: '1px solid transparent',
                            }),
                            ...(_outOfContext ? { opacity: 0.45 } : null),
                          })}
                        >
                          {({ isActive: _ia }) => { const isActive = navActive(to, _ia, location.search); return (
                            <>
                              {/* active indicator bar */}
                              {isActive && (
                                <motion.span
                                  layoutId="activeBar"
                                  className="absolute start-0 top-1/2 -translate-y-1/2 w-[3px] h-[52%] rounded-e-full"
                                  style={{
                                    background: 'linear-gradient(180deg, var(--accent-light), var(--accent-strong), var(--accent-deep))',
                                    boxShadow: '0 0 10px rgba(var(--accent-bright-rgb),0.8)',
                                  }}
                                  transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
                                />
                              )}

                              <NavEmoji
                                path={to}
                                fallback={Icon}
                                size={15}
                                tile={22}
                                fallbackProps={{ size: 13.5, strokeWidth: isActive ? 2.2 : 1.8 }}
                                className={`transition-colors duration-150 ${
                                  isActive
                                    ? 'text-[var(--accent-icon)]'
                                    : 'text-gray-600 group-hover:text-gray-300'
                                }`}
                              />

                              {sidebarOpen && (
                                <span className="truncate leading-none">{navLabel}</span>
                              )}

                              {to === '/alerts' && alertCount > 0 && (
                                <span
                                  className={`${sidebarOpen ? 'ms-auto' : 'absolute -top-0.5 -end-0.5'} text-[9.5px] font-bold bg-red-600 text-white rounded-full min-w-[15px] h-[15px] flex items-center justify-center px-1`}
                                  style={{ boxShadow: '0 0 10px rgba(239,68,68,0.7)' }}
                                >
                                  {alertCount > 9 ? '9+' : alertCount}
                                </span>
                              )}
                            </>
                          ) }}
                        </NavLink>
                        {sidebarOpen && (
                          <FavStar
                            pinned={favoriteSet.has(to)}
                            label={navLabel}
                            t={t}
                            onToggle={() => toggleFav(to)}
                          />
                        )}
                        </div>
                        </Fragment>
                        )
                      })}
                    </motion.div>
                  )}
                </AnimatePresence>
              </div>
            )
          })}

          {normalizedModuleQuery && !workspaceNavigation.some(item => {
            const entry = navByRoute.get(item.to)
            const group = effectiveGroups.find(candidate => candidate.items.some(nav => nav.to === item.to))
            return entry && group && matchesModule(entry.item, group)
          }) && <div className="tp-module-empty" role="status">
            <Search size={20} aria-hidden="true" />
            <p>{tOr(t, 'shell.noModules', 'No matching modules')}</p>
            <button type="button" onClick={() => setModuleQuery('')}>{tOr(t, 'common.clearSearch', 'Clear search')}</button>
          </div>}

          {/* NO System Console entry here - by explicit instruction the main
              app frontend never surfaces the console, not even to admins or
              super admins. The console is reached ONLY by opening /console
              directly, in its own tab, behind its own sign-in (see App.jsx
              ConsoleSurfaceGate). Do not re-add a console link to this nav. */}
          </>}
        </nav>
        {!helpWorkspace && (
        <div className="tp-sidebar-help">
          <NavLink to="/help" title={tOr(t, 'shell.helpCenter', 'Help Center')}
            aria-label={tOr(t, 'shell.helpCenter', 'Help Center')}>
            <LifeBuoy size={17} aria-hidden="true" />
            {sidebarOpen && <span>{tOr(t, 'shell.helpCenter', 'Help Center')}</span>}
            {sidebarOpen && <ChevronRight size={14} className="ms-auto rtl-flip" aria-hidden="true" />}
          </NavLink>
        </div>
        )}


        {/* The user footer (avatar, role, app version, theme, notifications,
            sign-out) moved into <ProfileMenu> in the top bar, so each of those
            controls exists exactly once in the shell. */}

      </motion.aside>

      {/* ── Top bar + main content ───────────────────────────────────────────
          The desktop app previously had NO top bar at all: search, country,
          language, theme, notifications, profile, version and sign-out were all
          inside the 240px sidebar, which also carries the whole nav. TopBar now
          owns the global controls (desktop AND mobile, replacing the old fixed
          52px mobile header), leaving the sidebar for navigation only. It sits
          as a sibling ABOVE <main> in a flex column, so it stays visible without
          needing position:fixed or a matching paddingTop on the scroll area. */}
      <div className="flex-1 flex flex-col min-w-0 min-h-0 overflow-hidden">
        <TopBar
          onToggleSidebar={() => setSidebarOpen(v => !v)}
          sidebarOpen={sidebarOpen}
          isMobile={isMobile}
          alertCount={alertCount}
          appIcon={appIcon}
          hasCustomIcon={hasCustomIcon}
        />

        <main
          id="main-content"
          tabIndex={-1}
          className="flex-1 min-w-0 min-h-0 overflow-y-auto overflow-x-hidden overscroll-y-contain outline-none"
          style={{
            scrollbarWidth: 'thin',
            paddingBottom: isMobile ? 'calc(54px + env(safe-area-inset-bottom))' : 0,
          }}
        >
          {/* ── Wayfinding bar: single global Back + breadcrumbs ────────────────
              The ONE canonical "Back to previous page" control for the whole app
              shell, so every routed page (including the many that do not use
              PageHeader) gets exactly one, consistently placed. Hidden on the
              top-level home/dashboard; the Back button itself is also hidden when
              there is no history to go back to (deep link / first page). */}
          {location.pathname !== '/' && location.pathname !== '/dashboard' && (
            <div className="w-full max-w-[1800px] mx-auto px-4 pt-4 sm:px-6 xl:px-8 2xl:px-10">
              <div className="flex items-center gap-2 min-w-0">
                {typeof window !== 'undefined' && window.history.length > 1 && (
                  <button
                    onClick={() => navigate(-1)}
                    title={t('common.back')}
                    aria-label={t('common.back')}
                    // One back control on desktop: the breadcrumb. The Back
                    // pill is the phone affordance only (below 768px).
                    className="md:hidden flex-shrink-0 inline-flex items-center gap-1.5 h-7 px-2 rounded-lg text-[12px] font-medium transition-colors hover:text-[var(--brand-electric)]"
                    style={{
                      color: 'var(--text-muted)',
                      background: 'rgba(var(--accent-rgb),0.05)',
                      border: '1px solid rgba(var(--accent-rgb),0.12)',
                    }}
                  >
                    <ArrowLeft size={13} aria-hidden="true" className="flex-shrink-0 rtl:rotate-180" />
                    <span className="hidden sm:inline">{t('common.back')}</span>
                  </button>
                )}
                <Breadcrumbs navGroups={NAV_GROUPS} t={t} className="tp-shell-crumb min-w-0 flex-1" />
              </div>
            </div>
          )}
          <motion.div
            // Route AND working context. Changing the context remounts the page
            // so a response that was already in flight cannot resolve into the
            // new context and paint the previous country's rows under the new
            // label. The route half is unchanged, so switching context keeps you
            // on the same module rather than bouncing you to the dashboard.
            key={`${location.pathname}|${contextKey ?? ''}`}
            initial={{ opacity: 1, y: 6 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.25, ease: [0.22, 1, 0.36, 1] }}
            className="px-4 py-5 sm:px-6 xl:px-8 2xl:px-10 max-w-[1800px] mx-auto"
          >
            <WorkspaceNavigationContext.Provider value={workspaceNavigation}>{children}</WorkspaceNavigationContext.Provider>
          </motion.div>
        </main>
      </div>


      {/* PWA */}
      <InstallPwaPrompt />

      {/* Mobile bottom navigation */}
      {isMobile && (
        <MobileBottomNav
          alertCount={alertCount}
          onMenuOpen={() => setSidebarOpen(true)}
        />
      )}


      {/* Command palette - Ctrl/Cmd+K */}
      <CommandPalette />

      {/* Role-based first-run onboarding */}
      <OnboardingWizard />

      {/* An inline search palette used to live here. It was ALREADY dead code
          on main: nothing ever set `searchOpen` to true. Removed along with
          the orphaned <GlobalSearch> mount so the shell has exactly ONE
          search surface, <CommandPalette>, which is the only one that reads
          the shared permission-gated RECORD_SOURCES. */}
    </div>
    </MotionConfig>
  )
}
