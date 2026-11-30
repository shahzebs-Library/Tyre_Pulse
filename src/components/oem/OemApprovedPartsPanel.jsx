/**
 * Approved OEM parts: every oem_part_references row a SECOND person approved.
 * Select a row for its detail (OemPartDetail). Tick several rows to raise DRAFT
 * requisitions, one per part, through the existing requisitions service with the
 * ERP item set (item_id). Nothing is created as a new material, and a draft
 * still goes through the normal requisition approval.
 */
import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { RefreshCw, ClipboardList } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'
import { KitTable } from '../commandCenter/kit'
import { listApprovedOemParts, createRequisitionsForParts } from '../../lib/api/materialLinks'
import { toUserMessage } from '../../lib/inventory/errorText'
import { formatQty } from '../../lib/inventory/inventoryMoney'
import { namedSite } from '../../lib/inventory/stockReconcile'
import { useInvQuery, ErrorNote, NotSetUp, Note, SectionCard, SearchBox, Field, fmtDate } from '../inventory/InvUi'
import OemPartDetail from './OemPartDetail'
import NumberInput from '../ui/NumberInput'

export default function OemApprovedPartsPanel({ scope, can }) {
  const { t } = useLanguage()
  const country = scope?.country && scope.country !== 'All' ? scope.country : undefined
  const q = useInvQuery(() => listApprovedOemParts({ country }), [country])
  const [search, setSearch] = useState('')
  const [openId, setOpenId] = useState(null)
  const [picked, setPicked] = useState(() => new Set())
  const [form, setForm] = useState({ quantity: '1', neededBy: '', site: namedSite(scope?.site) || '', notes: '' })
  const [busy, setBusy] = useState(false)
  const [result, setResult] = useState(null)
  const [error, setError] = useState(null)
  const canRequest = typeof can === 'function' ? (can('procure') || can('issue') || can('view')) : false

  const rows = useMemo(() => {
    const all = q.data?.rows || []
    const s = search.trim().toLowerCase()
    if (!s) return all
    return all.filter((r) => [r.oem_part_no, r.manufacturer, r.item_code, r.item_name].some((v) => String(v || '').toLowerCase().includes(s)))
  }, [q.data, search])

  const toggle = (id) => setPicked((p) => { const n = new Set(p); if (n.has(id)) n.delete(id); else n.add(id); return n })
  const selection = (q.data?.rows || []).filter((r) => picked.has(r.id))
  const open = (q.data?.rows || []).find((r) => r.id === openId) || null

  const raise = async () => {
    setBusy(true); setError(null); setResult(null)
    try {
      const res = await createRequisitionsForParts(
        selection.map((r) => ({ item_id: r.item_id, item_code: r.item_code, item_name: r.item_name, oem_part_no: r.oem_part_no, country: r.item_country || r.country })),
        { quantity: form.quantity, neededBy: form.neededBy || null, site: namedSite(form.site), notes: form.notes || null },
      )
      setResult(res)
      if (res.created.length) setPicked(new Set())
    } catch (err) {
      setError(toUserMessage(err))
    } finally { setBusy(false) }
  }

  const columns = [
    { key: 'pick', header: '', sortable: false, cell: (r) => (
      <input type="checkbox" checked={picked.has(r.id)} onChange={() => toggle(r.id)} onClick={(e) => e.stopPropagation()}
        aria-label={t('wmsparts.approved.selectAria', { part: r.oem_part_no })} />
    ) },
    { key: 'oem_part_no', header: t('wmsparts.approved.col.oem'), cell: (r) => <strong dir="ltr">{r.oem_part_no}</strong> },
    { key: 'manufacturer', header: t('wmsparts.approved.col.manufacturer'), cell: (r) => r.manufacturer || <span className="cc-na">{t('wmsparts.common.notRecorded')}</span> },
    { key: 'item_code', header: t('wmsparts.approved.col.erpItem'), cell: (r) => <span><span dir="ltr">{r.item_code || t('wmsparts.common.unknown')}</span> <span className="cc-card-sub" style={{ display: 'block' }}>{r.item_name || ''}</span></span> },
    { key: 'country', header: t('wmsparts.common.country'), cell: (r) => r.country || r.item_country || <span className="cc-na">{t('wmsparts.common.notRecorded')}</span> },
    { key: 'approved_at', header: t('wmsparts.common.approved'), cell: (r) => (r.approved_at ? fmtDate(r.approved_at) : <span className="cc-na">{t('wmsparts.common.notRecorded')}</span>) },
  ]

  return (
    <div className="inv-hub">
      <SectionCard
        title={`${t('wmsparts.approved.title')}${q.data ? ` (${formatQty(q.data.rows.length)})` : ''}`}
        sub={t('wmsparts.approved.sub')}
        action={(
          <button type="button" className="cc-btn-ghost" onClick={q.retry} disabled={q.loading}>
            <RefreshCw size={14} aria-hidden="true" /> {t('wmsparts.common.refresh')}
          </button>
        )}>
        {q.error ? <ErrorNote error={q.error} onRetry={q.retry} />
          : q.data?.status === 'not_provisioned' ? <NotSetUp what={t('wmsparts.approved.title')} />
            : (
              <>
                {q.data?.truncated && <Note tone="warn">{t('wmsparts.approved.truncated')}</Note>}
                <div className="inv-toolbar">
                  <SearchBox pad="mixed" value={search} onChange={setSearch} placeholder={t('wmsparts.approved.searchPh')} label={t('wmsparts.approved.search')} />
                </div>
                <div className="inv-scroll">
                  <KitTable compact scroll columns={columns} rows={rows} loading={q.loading && !q.data}
                    empty={q.data?.rows?.length
                      ? t('wmsparts.approved.noMatch')
                      : t('wmsparts.approved.empty')}
                    onRowClick={(r) => setOpenId(r.id === openId ? null : r.id)} />
                </div>
              </>
            )}
      </SectionCard>

      {selection.length > 0 && (
        <SectionCard title={t(selection.length === 1 ? 'wmsparts.approved.requestOne' : 'wmsparts.approved.requestMany', { n: selection.length })}
          sub={t('wmsparts.approved.requestSub')}>
          {!canRequest ? <Note tone="warn">{t('wmsparts.approved.noPermission')}</Note> : (
            <>
              <div className="inv-form-grid" style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fill, minmax(180px, 1fr))', gap: 10 }}>
                <Field label={t('wmsparts.approved.qtyEach')}>
                  <NumberInput className="inv-input" type="number" min="1" step="1" value={form.quantity}
                    onChange={(e) => setForm((f) => ({ ...f, quantity: e.target.value }))} />
                </Field>
                <Field label={t('wmsparts.approved.neededBy')}>
                  <input className="inv-input" type="date" value={form.neededBy} onChange={(e) => setForm((f) => ({ ...f, neededBy: e.target.value }))} />
                </Field>
                <Field label={t('wmsparts.common.site')}>
                  <input className="inv-input" value={form.site} onChange={(e) => setForm((f) => ({ ...f, site: e.target.value }))} />
                </Field>
                <Field label={t('wmsparts.common.note')} full>
                  <input className="inv-input" value={form.notes} onChange={(e) => setForm((f) => ({ ...f, notes: e.target.value }))} />
                </Field>
              </div>
              <div className="inv-actions" style={{ marginTop: 10 }}>
                <button type="button" className="inv-btn-accent" disabled={busy} onClick={raise}>
                  <ClipboardList size={14} aria-hidden="true" /> {busy ? t('wmsparts.approved.creating') : t('wmsparts.approved.create')}
                </button>
                <button type="button" className="cc-btn-ghost" onClick={() => setPicked(new Set())}>{t('wmsparts.approved.clear')}</button>
              </div>
            </>
          )}
          {error && <ErrorNote error={error} />}
        </SectionCard>
      )}
      {result && (
        <Note tone={result.failed.length ? 'warn' : 'good'}
          action={result.created.length ? <Link className="cc-btn-ghost" to="/requisitions">{t('wmsparts.approved.openRequisitions')}</Link> : null}>
          {t(result.created.length === 1 ? 'wmsparts.approved.createdOne' : 'wmsparts.approved.createdMany', { n: result.created.length })}
          {result.failed.length ? ` ${t('wmsparts.approved.failed', { n: result.failed.length, list: result.failed.map((f) => `${f.item} (${toUserMessage(f.error)})`).join('; ') })}` : ''}
        </Note>
      )}

      {open && <OemPartDetail reference={open} onClose={() => setOpenId(null)} />}
    </div>
  )
}
