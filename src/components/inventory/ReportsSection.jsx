/**
 * Inventory reports: Excel and PDF through the shared export engine
 * (exportUtils + loadAutoTable). Every file carries a report reference, the
 * filters it was run with and the snapshot time. Exports are bounded (with a
 * stated truncation) and go through the export policy + audit in exportUtils.
 */
import { useState } from 'react'
import { FileSpreadsheet, FileText } from 'lucide-react'
import DateField from '../ui/DateField'
import { useLanguage } from '../../contexts/LanguageContext'
import { useSettings } from '../../contexts/SettingsContext'
import { loadReportRows, SNAPSHOT_MAX } from '../../lib/api/inventory'
import {
  REPORTS, reportByKey, makeReportRef, describeFilters, exportRowsFor, reportHeaders, valueLabel, pdfTable, reportDownloadName,
} from '../../lib/inventory/reportCatalog'
import { toUserMessage } from '../../lib/inventory/errorText'
import { Denied, ErrorNote, Note, SectionCard, StatusPill, fmtDateTime } from './InvUi'

const STATUS_OPTIONS = {
  audits: ['draft', 'in_progress', 'reconciliation', 'approval', 'closed'],
  discrepancies: ['open', 'investigating', 'proposed', 'approved', 'posted', 'closed'],
}

export default function ReportsSection({ scope, can }) {
  const { t } = useLanguage()
  const { appSettings } = useSettings()
  const [key, setKey] = useState('register')
  const [from, setFrom] = useState('')
  const [to, setTo] = useState('')
  const [status, setStatus] = useState('all')
  const [busy, setBusy] = useState('')
  const [err, setErr] = useState('')
  const [last, setLast] = useState(null)
  const report = reportByKey(key)

  if (!can('export')) return <Denied capLabel={t('inventory.caps.export')} />

  const run = async (format) => {
    setBusy(format); setErr('')
    try {
      const filters = { country: scope.country || 'All', site: scope.site, status, from: report.dated ? from : '', to: report.dated ? to : '' }
      const res = await loadReportRows(report.source, filters)
      if (res.status === 'not_provisioned') { setErr(t('inventory.reports.notSetUp')); return }
      const now = new Date()
      const ref = makeReportRef(key, now)
      const filterText = describeFilters(filters, t, report)
      const snapshot = fmtDateTime(now)
      const rows = exportRowsFor(report, res.rows, t)
      const title = `${t(report.titleKey)} (${ref})`
      const { exportToExcel, exportToPdf } = await import('../../lib/exportUtils')
      const filename = reportDownloadName('Inventory', t(report.titleKey), ref)
      const keys = report.columns.map(([k]) => k)
      const headers = reportHeaders(report, t)
      const truncatedText = t('inventory.reports.truncated', { max: SNAPSHOT_MAX })
      const note = `${filterText} | ${t('inventory.reports.meta.snapshotShort', { snapshot })}${res.truncated ? ` | ${truncatedText}` : ''}`
      if (format === 'xlsx') {
        await exportToExcel(rows, keys, headers, filename, t('inventory.reports.meta.sheet'), {
          title, company: appSettings?.company_name || '', numericSummary: false,
          meta: {
            [t('inventory.reports.meta.ref')]: ref,
            [t('inventory.reports.meta.filters')]: filterText,
            [t('inventory.reports.meta.snapshot')]: snapshot,
            [t('inventory.reports.meta.truncated')]: res.truncated
              ? t('inventory.reports.meta.truncatedYes', { max: SNAPSHOT_MAX }) : t('inventory.reports.evidence.no'),
          },
        })
      } else {
        const pdf = pdfTable(report, rows, headers)
        await exportToPdf(pdf.rows, pdf.columns, title, filename, 'landscape', appSettings?.company_name || '', { subtitleNote: note, numericSummary: false })
      }
      setLast({ ref, rows: rows.length, truncated: res.truncated, snapshot, filterText, format })
    } catch (e) {
      setErr(toUserMessage(e))
    } finally { setBusy('') }
  }

  return (
    <div className="inv-hub">
      <SectionCard title={t('inventory.reports.title')} sub={t('inventory.reports.sub')}>
        <div className="cc-filters">
          <label className="cc-field">
            <span>{t('inventory.reports.report')}</span>
            <select className="cc-select" value={key} onChange={(e) => { setKey(e.target.value); setStatus('all') }}>
              {REPORTS.map((r) => <option key={r.key} value={r.key}>{t(r.titleKey)}</option>)}
            </select>
          </label>
          {STATUS_OPTIONS[key] && (
            <label className="cc-field">
              <span>{t('inventory.common.status')}</span>
              <select className="cc-select" value={status} onChange={(e) => setStatus(e.target.value)}>
                <option value="all">{t('inventory.common.all')}</option>
                {STATUS_OPTIONS[key].map((s) => <option key={s} value={s}>{valueLabel(t, report.values.status, s)}</option>)}
              </select>
            </label>
          )}
          {report.dated && (
            <>
              <label className="cc-field"><span>{t('inventory.common.from')}</span><DateField value={from} onChange={setFrom} /></label>
              <label className="cc-field"><span>{t('inventory.common.to')}</span><DateField value={to} onChange={setTo} /></label>
            </>
          )}
        </div>
        <p className="cc-card-sub" style={{ margin: '10px 0' }}>{t('inventory.reports.scope')}: {describeFilters({ country: scope.country || 'All', site: scope.site, status, from: report.dated ? from : '', to: report.dated ? to : '' }, t, report)}</p>
        <div className="inv-actions">
          <button type="button" className="cc-btn-primary" disabled={!!busy} onClick={() => run('xlsx')}>
            <FileSpreadsheet size={14} aria-hidden="true" /> {busy === 'xlsx' ? t('inventory.reports.building') : t('inventory.actions.excel')}
          </button>
          <button type="button" className="cc-btn-ghost" disabled={!!busy} onClick={() => run('pdf')}>
            <FileText size={14} aria-hidden="true" /> {busy === 'pdf' ? t('inventory.reports.building') : t('inventory.actions.pdf')}
          </button>
        </div>
        {err && <ErrorNote error={err} />}
        {last && (
          <Note tone={last.truncated ? 'warn' : 'good'} title={t('inventory.reports.done', { ref: last.ref })}>
            {t('inventory.reports.doneBody', { rows: last.rows, snapshot: last.snapshot })}
            {last.truncated && <> <StatusPill value="truncated" tone="warning" label={t('inventory.reports.truncated', { max: SNAPSHOT_MAX })} /></>}
          </Note>
        )}
      </SectionCard>
      <Note>{t('inventory.reports.currencyRule')}</Note>
    </div>
  )
}
