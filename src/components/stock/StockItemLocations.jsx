/**
 * Stock item window: "Stock at each location" and the correction requests on
 * this item.
 *
 * Every stock_records row of the item the viewer may see (RLS): site, the store
 * (root location), the bin, quantity, condition, last counted and last moved,
 * plus a total. Below it the stock correction requests sent from the phone.
 * Each part shows its own loading / empty / error / not-set-up state.
 * The quantity table scrolls inside its own box so a 390 px screen never
 * scrolls sideways.
 */
import { useCallback, useEffect, useMemo, useState } from 'react'
import { Loader2, MapPin } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'
import { toUserMessage } from '../../lib/inventory/errorText'
import { getItemStockByLocation, listItemCorrections } from '../../lib/api/inventory'
import { buildItemLocationRows } from '../../lib/inventory/stockCorrections'
import { CorrectionCard } from '../inventory/CorrectionRequestsPanel'

const fmtQty = (v, language) => (Number.isFinite(Number(v)) ? Number(v).toLocaleString(language === 'en' ? undefined : language) : '-')

function useLoad(loader, deps) {
  const [state, setState] = useState({ loading: true, data: null, error: '' })
  const run = useCallback(async () => {
    setState((s) => ({ ...s, loading: true, error: '' }))
    try {
      setState({ loading: false, data: await loader(), error: '' })
    } catch (e) {
      setState({ loading: false, data: null, error: toUserMessage(e) })
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps)
  useEffect(() => { run() }, [run])
  return { ...state, retry: run }
}

function StateLine({ loading, error, onRetry, loadingText, retryText }) {
  if (error) {
    return (
      <div role="alert" className="text-sm text-[var(--text-secondary)] flex flex-wrap items-center gap-2">
        {error}
        <button type="button" className="btn-secondary text-sm min-h-[44px]" onClick={onRetry}>{retryText}</button>
      </div>
    )
  }
  if (loading) {
    return (
      <p className="text-sm text-[var(--text-secondary)] flex items-center gap-2" role="status">
        <Loader2 size={14} className="animate-spin" aria-hidden="true" /> {loadingText}
      </p>
    )
  }
  return null
}

export default function StockItemLocations({ itemId, uom }) {
  const { t, language } = useLanguage()
  const k = (key, vars) => t(`stock.locations.${key}`, vars)
  const kc = (key, vars) => t(`stock.corrections.${key}`, vars)
  const day = (v) => (v ? new Date(v).toLocaleDateString(language === 'en' ? 'en-GB' : language, { day: '2-digit', month: 'short', year: 'numeric' }) : k('never'))
  const cond = (c) => {
    if (!c) return '-'
    const key = `stock.conditions.${c}`
    const v = t(key)
    return v && v !== key ? v : c.replace(/_/g, ' ')
  }

  const stock = useLoad(() => getItemStockByLocation(itemId), [itemId])
  const corr = useLoad(() => listItemCorrections(itemId), [itemId])
  const built = useMemo(() => (stock.data?.status === 'ok'
    ? buildItemLocationRows(stock.data.records, stock.data.locations)
    : { rows: [], total: 0 }), [stock.data])

  if (!itemId) return null
  const qty = (v) => (uom ? `${fmtQty(v, language)} ${uom}` : fmtQty(v, language))
  const th = 'px-2 py-2 font-medium text-[var(--text-secondary)] whitespace-nowrap'
  const td = 'px-2 py-2 align-top'

  return (
    <>
      <section aria-labelledby="stock-locations-title" className="p-4 rounded-xl border border-[var(--border-subtle)] space-y-2 min-w-0">
        <h3 id="stock-locations-title" className="font-semibold flex items-center gap-2">
          <MapPin size={16} aria-hidden="true" /> {k('title')}
        </h3>
        <StateLine loading={stock.loading && !stock.data} error={stock.error} onRetry={stock.retry}
          loadingText={k('loading')} retryText={k('retry')} />
        {stock.data?.status === 'not_provisioned' && <p className="text-sm text-[var(--text-secondary)]">{k('notSetUp')}</p>}
        {stock.data?.status === 'ok' && built.rows.length === 0 && (
          <p className="text-sm text-[var(--text-secondary)]">{k('empty')}</p>
        )}
        {built.rows.length > 0 && (
          <div className="inv-xscroll" style={{ overflowX: 'auto', maxWidth: '100%' }} role="region" aria-labelledby="stock-locations-title" tabIndex={0}>
            <table className="w-full text-sm" style={{ minWidth: 560 }}>
              <thead>
                <tr className="text-start border-b border-[var(--border-subtle)]">
                  <th scope="col" className={`${th} text-start`}>{k('site')}</th>
                  <th scope="col" className={`${th} text-start`}>{k('store')}</th>
                  <th scope="col" className={`${th} text-start`}>{k('bin')}</th>
                  <th scope="col" className={`${th} text-end`}>{k('qty')}</th>
                  <th scope="col" className={`${th} text-start`}>{k('condition')}</th>
                  <th scope="col" className={`${th} text-start`}>{k('lastCounted')}</th>
                  <th scope="col" className={`${th} text-start`}>{k('lastMoved')}</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--border-subtle)]">
                {built.rows.map((r) => (
                  <tr key={r.id}>
                    <td className={td} dir="auto">{r.site || '-'}</td>
                    <td className={td} dir="auto">{r.store || k('noLocation')}</td>
                    <td className={td} dir="auto">{r.bin || (r.store ? <span className="text-[var(--text-secondary)]">{k('onStore')}</span> : '-')}</td>
                    <td className={`${td} text-end tabular-nums font-semibold whitespace-nowrap`}><bdi>{qty(r.qty)}</bdi></td>
                    <td className={td}>{cond(r.condition)}</td>
                    <td className={`${td} whitespace-nowrap`}>{day(r.lastCounted)}</td>
                    <td className={`${td} whitespace-nowrap`}>{day(r.lastMoved)}</td>
                  </tr>
                ))}
              </tbody>
              <tfoot>
                <tr className="border-t border-[var(--border-subtle)] font-semibold">
                  <td className={td} colSpan={3}>{k('total')}</td>
                  <td className={`${td} text-end tabular-nums whitespace-nowrap`}><bdi>{qty(built.total)}</bdi></td>
                  <td className={td} colSpan={3} />
                </tr>
              </tfoot>
            </table>
          </div>
        )}
      </section>

      <section aria-labelledby="stock-corrections-title" className="p-4 rounded-xl border border-[var(--border-subtle)] space-y-2 min-w-0 cc">
        <h3 id="stock-corrections-title" className="font-semibold">{kc('title')}</h3>
        <StateLine loading={corr.loading && !corr.data} error={corr.error} onRetry={corr.retry}
          loadingText={kc('loading')} retryText={kc('retry')} />
        {corr.data?.status === 'not_provisioned' && <p className="text-sm text-[var(--text-secondary)]">{kc('notSetUp')}</p>}
        {corr.data?.status === 'ok' && corr.data.rows.length === 0 && (
          <p className="text-sm text-[var(--text-secondary)]">{kc('empty')}</p>
        )}
        {corr.data?.status === 'ok' && corr.data.rows.length > 0 && (
          <div className="inv-corr-list">
            {corr.data.rows.map((r) => <CorrectionCard key={r.id} r={r} showItem={false} />)}
          </div>
        )}
      </section>
    </>
  )
}
