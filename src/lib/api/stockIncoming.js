/**
 * Reads what is coming for one stock item (open PO lines + transfers on the
 * way). Read only, through RLS: an order or transfer outside the viewer's
 * country / site scope comes back without its embed and is left out. No price
 * is read.
 */
import { supabase, toServiceError, fetchAllOrThrow } from './_client'
import { buildIncoming, OPEN_PO_STATUSES, CLOSED_PO_LINE_STATUSES, IN_TRANSIT_STATUSES } from '../stockIncoming'

const MAX_LINES = 5000

export async function loadStockIncoming(itemId) {
  if (!itemId) return buildIncoming([], [])
  // The parent status is filtered on the server (inner embed), so finished
  // orders and transfers cannot use up the read before the open ones; every
  // matching line is then paged in.
  const [orders, transfers] = await Promise.all([
    fetchAllOrThrow((from, to) => supabase.from('purchase_order_lines')
      .select('id,qty_ordered,qty_accepted,status,po:purchase_orders!inner(po_number,status,order_date,expected_delivery,site,supplier_name,vendor_name)')
      .eq('item_id', itemId)
      .not('status', 'in', `(${CLOSED_PO_LINE_STATUSES.join(',')})`)
      .in('po.status', OPEN_PO_STATUSES)
      .order('id').range(from, to), { max: MAX_LINES }),
    fetchAllOrThrow((from, to) => supabase.from('stock_transfer_lines')
      .select('id,qty_dispatched,qty_received,qty_returned,transfer:stock_transfers!inner(ref,status,site,to_site,dispatched_at)')
      .eq('item_id', itemId)
      .in('transfer.status', IN_TRANSIT_STATUSES)
      .order('id').range(from, to), { max: MAX_LINES }),
  ])
  // A cut list would understate what is coming, so say so instead.
  if (orders.truncated || transfers.truncated) {
    throw toServiceError(new Error('Too many open lines for this item to total.'))
  }
  return buildIncoming(orders, transfers)
}
