/// What is coming for one stock item: open purchase order lines (on order,
/// with the order's expected delivery date) and transfers dispatched but not
/// yet received (on the way).
///
/// Read only. The expected delivery date is the purchase order's
/// (`purchase_orders.expected_delivery`, set by the buyer); a transfer
/// records only when it was dispatched, never an expected arrival, so the
/// phone says so instead of inventing one. Pure, for tests.
library;

import 'package:flutter/foundation.dart';

num _num(Object? v) => v is num ? v : num.tryParse('${v ?? ''}') ?? 0;
String? _text(Object? v) {
  final String s = '${v ?? ''}'.trim();
  return s.isEmpty || s == 'null' ? null : s;
}

DateTime? _date(Object? v) => DateTime.tryParse(_text(v) ?? '');

/// Purchase order states in which the goods are still expected.
const Set<String> openPurchaseOrderStatuses = <String>{
  'Approved',
  'Ordered',
  'Partial Delivery',
};

/// Purchase order line states that are finished.
const Set<String> closedPurchaseOrderLineStatuses = <String>{
  'received',
  'closed',
  'cancelled',
};

/// Transfer states in which units have left and not yet arrived.
const Set<String> inTransitTransferStatuses = <String>{
  'dispatched',
  'in_transit',
  'partially_received',
};

@immutable
final class IncomingOrderLine {
  const IncomingOrderLine({
    required this.lineId,
    required this.qtyOpen,
    this.poNumber,
    this.supplier,
    this.site,
    this.orderDate,
    this.expectedDate,
    this.status,
  });

  /// Null when the line is not open (finished, or nothing left to arrive).
  static IncomingOrderLine? fromJson(Map<String, Object?> j) {
    final Object? poRaw = j['po'];
    final Map<String, Object?> po =
        poRaw is Map ? Map<String, Object?>.from(poRaw) : <String, Object?>{};
    final String? poStatus = _text(po['status']);
    if (poStatus == null || !openPurchaseOrderStatuses.contains(poStatus)) {
      return null;
    }
    if (closedPurchaseOrderLineStatuses.contains(_text(j['status']))) {
      return null;
    }
    final num open = _num(j['qty_ordered']) - _num(j['qty_accepted']);
    if (open <= 0) return null;
    return IncomingOrderLine(
      lineId: '${j['id'] ?? ''}',
      qtyOpen: open,
      poNumber: _text(po['po_number']),
      supplier: _text(po['supplier_name']) ?? _text(po['vendor_name']),
      site: _text(po['site']),
      orderDate: _date(po['order_date']),
      expectedDate: _date(po['expected_delivery']),
      status: poStatus,
    );
  }

  final String lineId;
  final num qtyOpen;
  final String? poNumber;
  final String? supplier;
  final String? site;
  final DateTime? orderDate;

  /// The order's expected delivery date; null when the buyer did not set one.
  final DateTime? expectedDate;
  final String? status;

  /// True when the expected date has passed and the goods are still open.
  bool overdue(DateTime today) {
    final DateTime? e = expectedDate;
    if (e == null) return false;
    return DateTime(e.year, e.month, e.day)
        .isBefore(DateTime(today.year, today.month, today.day));
  }
}

@immutable
final class IncomingTransferLine {
  const IncomingTransferLine({
    required this.lineId,
    required this.qtyInTransit,
    this.ref,
    this.fromSite,
    this.toSite,
    this.dispatchedAt,
  });

  /// Null when nothing is left on the way.
  static IncomingTransferLine? fromJson(Map<String, Object?> j) {
    final Object? tRaw = j['transfer'];
    final Map<String, Object?> t =
        tRaw is Map ? Map<String, Object?>.from(tRaw) : <String, Object?>{};
    if (!inTransitTransferStatuses.contains(_text(t['status']))) return null;
    final num left = _num(j['qty_dispatched']) -
        _num(j['qty_received']) -
        _num(j['qty_returned']);
    if (left <= 0) return null;
    return IncomingTransferLine(
      lineId: '${j['id'] ?? ''}',
      qtyInTransit: left,
      ref: _text(t['ref']),
      fromSite: _text(t['site']),
      toSite: _text(t['to_site']),
      dispatchedAt: _date(t['dispatched_at']),
    );
  }

  final String lineId;
  final num qtyInTransit;
  final String? ref;
  final String? fromSite;
  final String? toSite;
  final DateTime? dispatchedAt;
}

@immutable
final class StockIncoming {
  const StockIncoming({
    this.orders = const <IncomingOrderLine>[],
    this.transfers = const <IncomingTransferLine>[],
  });

  /// Builds the view from the raw rows, soonest expected first (no date
  /// last), transfers oldest dispatch first.
  factory StockIncoming.fromRows({
    required List<Map<String, Object?>> orderRows,
    required List<Map<String, Object?>> transferRows,
  }) {
    final List<IncomingOrderLine> orders = <IncomingOrderLine>[
      for (final Map<String, Object?> r in orderRows)
        if (IncomingOrderLine.fromJson(r) case final IncomingOrderLine o) o,
    ]..sort((IncomingOrderLine a, IncomingOrderLine b) {
        final DateTime? x = a.expectedDate;
        final DateTime? y = b.expectedDate;
        if (x == null && y == null) return 0;
        if (x == null) return 1;
        if (y == null) return -1;
        return x.compareTo(y);
      });
    final List<IncomingTransferLine> transfers = <IncomingTransferLine>[
      for (final Map<String, Object?> r in transferRows)
        if (IncomingTransferLine.fromJson(r) case final IncomingTransferLine t)
          t,
    ]..sort((IncomingTransferLine a, IncomingTransferLine b) {
        final DateTime? x = a.dispatchedAt;
        final DateTime? y = b.dispatchedAt;
        if (x == null || y == null) return 0;
        return x.compareTo(y);
      });
    return StockIncoming(orders: orders, transfers: transfers);
  }

  final List<IncomingOrderLine> orders;
  final List<IncomingTransferLine> transfers;

  num get onOrder =>
      orders.fold<num>(0, (num s, IncomingOrderLine o) => s + o.qtyOpen);
  num get onTheWay => transfers.fold<num>(
        0,
        (num s, IncomingTransferLine t) => s + t.qtyInTransit,
      );

  /// The soonest expected delivery among the open orders, if any is set.
  DateTime? get nextExpected {
    DateTime? best;
    for (final IncomingOrderLine o in orders) {
      final DateTime? e = o.expectedDate;
      if (e != null && (best == null || e.isBefore(best))) best = e;
    }
    return best;
  }

  bool get isEmpty => orders.isEmpty && transfers.isEmpty;
}
