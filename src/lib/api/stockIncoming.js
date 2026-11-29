/**
 * Reads what is coming for one stock item (open PO lines + transfers on the
 * way). Read only, through RLS: an order or transfer outside the viewer's
 * country / site scope comes back without its embed and is left out. No price
 * is read.
 */
import { supabase, toServiceError } from './_client'
import { buildIncoming } from '../stockIncoming'

export async function loadStockIncoming(itemId) {
  if (!itemId) return buildIncoming([], [])
  const [orders, transfers] = await Promise.all([
    supabase.from('purchase_order_lines')
      .select('id,qty_ordered,qty_accepted,status,po:purchase_orders(po_number,status,order_date,expected_delivery,site,supplier_name,vendor_name)')
      .eq('item_id', itemId)
      .not('status', 'in', '(received,closed,cancelled)')
      .order('id').limit(50),
    supabase.from('stock_transfer_lines')
      .select('id,qty_dispatched,qty_received,qty_returned,transfer:stock_transfers(ref,status,site,to_site,dispatched_at)')
      .eq('item_id', itemId)
      .order('id').limit(50),
  ])
  if (orders.error) throw toServiceError(orders.error)
  if (transfers.error) throw toServiceError(transfers.error)
  return buildIncoming(orders.data || [], transfers.data || [])
}
