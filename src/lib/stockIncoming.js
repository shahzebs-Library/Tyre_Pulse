/**
 * What is coming for one stock item: open purchase order lines (on order, with
 * the order's expected delivery date) and transfers dispatched but not yet
 * received (on the way). Pure, mirrored on the phone in
 * tyre_pulse_flutter/lib/features/stock_count/domain/stock_incoming.dart.
 *
 * The expected date is purchase_orders.expected_delivery. A transfer records
 * only when it was dispatched, never an expected arrival, so none is invented.
 */
export const OPEN_PO_STATUSES = ['Approved', 'Ordered', 'Partial Delivery']
export const CLOSED_PO_LINE_STATUSES = ['received', 'closed', 'cancelled']
export const IN_TRANSIT_STATUSES = ['dispatched', 'in_transit', 'partially_received']

const num = (v) => (Number.isFinite(Number(v)) ? Number(v) : 0)
const text = (v) => (v === null || v === undefined || String(v).trim() === '' ? null : String(v).trim())

export function incomingOrderLine(row) {
  const po = row?.po || null
  if (!po || !OPEN_PO_STATUSES.includes(po.status)) return null
  if (CLOSED_PO_LINE_STATUSES.includes(row.status)) return null
  const open = num(row.qty_ordered) - num(row.qty_accepted)
  if (open <= 0) return null
  return {
    id: row.id,
    qtyOpen: open,
    poNumber: text(po.po_number),
    supplier: text(po.supplier_name) || text(po.vendor_name),
    site: text(po.site),
    orderDate: text(po.order_date),
    expectedDate: text(po.expected_delivery),
    status: po.status,
  }
}

export function incomingTransferLine(row) {
  const tr = row?.transfer || null
  if (!tr || !IN_TRANSIT_STATUSES.includes(tr.status)) return null
  const left = num(row.qty_dispatched) - num(row.qty_received) - num(row.qty_returned)
  if (left <= 0) return null
  return {
    id: row.id,
    qtyInTransit: left,
    ref: text(tr.ref),
    fromSite: text(tr.site),
    toSite: text(tr.to_site),
    dispatchedAt: text(tr.dispatched_at),
  }
}

/** Late when the expected day is before today (a date-only compare). */
export function isOverdue(expectedDate, today = new Date()) {
  if (!expectedDate) return false
  const day = today.toISOString().slice(0, 10)
  return String(expectedDate).slice(0, 10) < day
}

export function buildIncoming(orderRows = [], transferRows = []) {
  const orders = (orderRows || []).map(incomingOrderLine).filter(Boolean)
    .sort((a, b) => {
      if (!a.expectedDate && !b.expectedDate) return 0
      if (!a.expectedDate) return 1
      if (!b.expectedDate) return -1
      return a.expectedDate.localeCompare(b.expectedDate)
    })
  const transfers = (transferRows || []).map(incomingTransferLine).filter(Boolean)
    .sort((a, b) => String(a.dispatchedAt || '').localeCompare(String(b.dispatchedAt || '')))
  const onOrder = orders.reduce((s, o) => s + o.qtyOpen, 0)
  const onTheWay = transfers.reduce((s, t) => s + t.qtyInTransit, 0)
  const nextExpected = orders.map((o) => o.expectedDate).filter(Boolean).sort()[0] || null
  return { orders, transfers, onOrder, onTheWay, nextExpected, empty: !orders.length && !transfers.length }
}
