/**
 * On order and on the way for one stock item, shown in the item view: open
 * purchase order lines with the order's expected delivery date (late ones
 * flagged) and transfers dispatched but not yet received. Read only.
 */
import { useCallback, useEffect, useState } from 'react'
import { Loader2, Truck, ArrowLeftRight } from 'lucide-react'
import { useLanguage } from '../../contexts/LanguageContext'
import { toUserMessage } from '../../lib/safeError'
import { loadStockIncoming } from '../../lib/api/stockIncoming'
import { isOverdue } from '../../lib/stockIncoming'

const fmtQty = (v) => (Number.isFinite(Number(v)) ? Number(v).toLocaleString() : 'N/A')

export default function StockIncomingPanel({ itemId, uom }) {
  const { t, language } = useLanguage()
  const k = (key, vars) => t(`stock.incoming.${key}`, vars)
  const [state, setState] = useState({ loading: true, data: null, error: '' })
  const qty = (v) => (uom ? `${fmtQty(v)} ${uom}` : fmtQty(v))
  const day = (v) => (v ? new Date(v).toLocaleDateString(language === 'en' ? undefined : language) : '')

  const load = useCallback(async () => {
    setState((s) => ({ ...s, loading: true, error: '' }))
    try {
      setState({ loading: false, data: await loadStockIncoming(itemId), error: '' })
    } catch (e) {
      setState({ loading: false, data: null, error: toUserMessage(e, k('loadFailed')) })
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [itemId])

  useEffect(() => { load() }, [load])

  if (!itemId) return null
  const d = state.data
  return (
    <section aria-labelledby="stock-incoming-title" className="p-4 rounded-xl border border-[var(--border-subtle)] space-y-2">
      <h3 id="stock-incoming-title" className="font-semibold">{k('title')}</h3>
      {state.loading && !d && (
        <p className="text-sm text-[var(--text-secondary)] flex items-center gap-2">
          <Loader2 size={14} className="animate-spin" aria-hidden="true" /> {k('loading')}
        </p>
      )}
      {state.error && (
        <div role="alert" className="text-sm text-[var(--text-secondary)] flex flex-wrap items-center gap-2">
          {state.error}
          <button type="button" className="btn-secondary text-sm min-h-[44px]" onClick={load}>{k('retry')}</button>
        </div>
      )}
      {d && d.empty && <p className="text-sm text-[var(--text-secondary)]">{k('none')}</p>}
      {d && !d.empty && (
        <>
          <div className="flex flex-wrap gap-x-6 gap-y-1 text-sm font-medium">
            <span>{k('onOrder')}: {qty(d.onOrder)}</span>
            <span>{k('onTheWay')}: {qty(d.onTheWay)}</span>
            {d.nextExpected && <span>{k('nextExpected')}: {day(d.nextExpected)}</span>}
          </div>
          <ul className="divide-y divide-[var(--border-subtle)] text-sm">
            {d.orders.map((o) => {
              const late = isOverdue(o.expectedDate)
              return (
                <li key={o.id} className="py-2 flex items-start gap-3">
                  <Truck size={16} aria-hidden="true" className="mt-0.5 shrink-0" />
                  <div className="flex-1 min-w-0">
                    <div className="font-medium break-words">{[o.poNumber, o.supplier].filter(Boolean).join(' · ')}</div>
                    <div className={late ? 'text-red-500' : 'text-[var(--text-secondary)]'}>
                      {o.expectedDate
                        ? `${k('expected')}: ${day(o.expectedDate)}${late ? ` · ${k('late')}` : ''}`
                        : [o.orderDate ? `${k('ordered')}: ${day(o.orderDate)}` : null, k('noExpectedDate')].filter(Boolean).join(' · ')}
                      {o.site ? ` · ${o.site}` : ''}
                    </div>
                  </div>
                  <span className="font-semibold tabular-nums">{fmtQty(o.qtyOpen)}</span>
                </li>
              )
            })}
            {d.transfers.map((tr) => (
              <li key={tr.id} className="py-2 flex items-start gap-3">
                <ArrowLeftRight size={16} aria-hidden="true" className="mt-0.5 shrink-0" />
                <div className="flex-1 min-w-0">
                  <div className="font-medium break-words">
                    {[tr.ref, (tr.fromSite || tr.toSite) ? k('fromTo', { from: tr.fromSite || '-', to: tr.toSite || '-' }) : null].filter(Boolean).join(' · ')}
                  </div>
                  <div className="text-[var(--text-secondary)]">
                    {[tr.dispatchedAt ? `${k('dispatched')}: ${day(tr.dispatchedAt)}` : null, k('noExpectedArrival')].filter(Boolean).join(' · ')}
                  </div>
                </div>
                <span className="font-semibold tabular-nums">{fmtQty(tr.qtyInTransit)}</span>
              </li>
            ))}
          </ul>
        </>
      )}
    </section>
  )
}
