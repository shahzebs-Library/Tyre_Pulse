/// A Store Keeper's request to correct the stock at ONE location (site,
/// store, bin), with photos, decided by a different person.
///
/// Pure model and rules (no I/O), shared by the phone screens, the outbox and
/// the tests. The server (`inv_entry_correction_request` /
/// `inv_entry_correction_decide`, migration
/// 20261129120000_inv_entry_correction_requests.sql) repeats every check and
/// is the boundary; on approval IT posts the stock movement, so nothing here
/// ever changes stock.
library;

import 'package:flutter/foundation.dart' show immutable;

/// Why the quantity is wrong. The wire value is the server's reason_code.
enum StockCorrectionReason {
  miscounted('miscounted'),
  foundElsewhere('found_elsewhere'),
  damaged('damaged'),
  missing('missing'),
  wrongItem('wrong_item'),
  entryError('entry_error'),
  other('other');

  const StockCorrectionReason(this.wire);
  final String wire;

  static StockCorrectionReason? parse(String? raw) {
    for (final StockCorrectionReason r in values) {
      if (r.wire == raw) return r;
    }
    return null;
  }
}

/// Where the request started. The server re-reads the location from it.
enum StockCorrectionSource {
  location('location'),
  countLine('count_line'),
  stockMovement('stock_movement');

  const StockCorrectionSource(this.wire);
  final String wire;
}

/// At most this many photos per request (the server refuses more).
const int stockCorrectionMaxPhotos = 6;

/// The storage path of photo [n] (1-based) of request [clientUuid]: exactly
/// what the server accepts (`<org>/stock_corrections/<client_uuid>/<n>.jpg`).
String stockCorrectionPhotoPath(String orgId, String clientUuid, int n) =>
    '$orgId/stock_corrections/$clientUuid/$n.jpg';

/// Parses a typed quantity ("7", "2.5", "2,5"). Null when blank or not a
/// number. Pure, for tests.
num? parseCorrectionQty(String raw) {
  final String t = raw.trim().replaceAll(',', '.');
  if (t.isEmpty) return null;
  return num.tryParse(t);
}

/// One request, ready to save on the phone and send. Pure.
@immutable
final class StockCorrectionDraft {
  const StockCorrectionDraft({
    required this.source,
    required this.proposedQty,
    required this.reason,
    this.sourceId,
    this.sourceClientUuid,
    this.stockId,
    this.itemId,
    this.locationId,
    this.currentQty,
    this.note = '',
    this.moveToLocationId,
    this.moveQty,
    this.moveCurrentQty,
  });

  factory StockCorrectionDraft.fromJson(Map<String, Object?> j) {
    num? n(Object? v) => v is num ? v : num.tryParse('${v ?? ''}');
    String? s(Object? v) {
      final String t = '${v ?? ''}'.trim();
      return t.isEmpty ? null : t;
    }

    return StockCorrectionDraft(
      source: StockCorrectionSource.values.firstWhere(
        (StockCorrectionSource x) => x.wire == j['source_kind'],
        orElse: () => StockCorrectionSource.location,
      ),
      sourceId: s(j['source_id']),
      sourceClientUuid: s(j['source_client_uuid']),
      stockId: s(j['stock_id']),
      itemId: s(j['item_id']),
      locationId: s(j['location_id']),
      currentQty: n(j['current_qty']),
      proposedQty: n(j['proposed_qty']) ?? 0,
      reason: StockCorrectionReason.parse(s(j['reason_code'])) ??
          StockCorrectionReason.other,
      note: s(j['reason']) ?? '',
      moveToLocationId: s(j['move_to_location_id']),
      moveQty: n(j['move_qty']),
      moveCurrentQty: n(j['move_current_qty']),
    );
  }

  final StockCorrectionSource source;
  final String? sourceId;
  final String? sourceClientUuid;
  final String? stockId;
  final String? itemId;
  final String? locationId;

  /// The quantity the person saw at the location. Null only for a blind
  /// count line (the counter never sees the system quantity).
  final num? currentQty;

  /// The quantity counted at the location now.
  final num proposedQty;
  final StockCorrectionReason reason;
  final String note;

  /// Stock found at a second location (optional).
  final String? moveToLocationId;
  final num? moveQty;
  final num? moveCurrentQty;

  bool get hasMove => (moveToLocationId ?? '').isNotEmpty;

  /// Proposed minus current; null when the current quantity is hidden.
  num? get difference {
    final num? c = currentQty;
    return c == null ? null : proposedQty - c;
  }

  /// A copy key for the first problem, or null when it can be saved. The
  /// server repeats every check.
  String? validate({required int photoCount}) {
    if ((stockId ?? '').isEmpty &&
        ((itemId ?? '').isEmpty || (locationId ?? '').isEmpty) &&
        (sourceId ?? '').isEmpty &&
        (sourceClientUuid ?? '').isEmpty) {
      return 'corr_failed';
    }
    if (proposedQty < 0 || proposedQty > 1000000) return 'corr_qtyInvalid';
    final String n = note.trim();
    if (reason == StockCorrectionReason.other && n.length < 3) {
      return 'corr_reasonRequired';
    }
    if (n.length > 1000) return 'corr_reasonTooLong';
    if (hasMove) {
      final num? q = moveQty;
      if (q == null || q <= 0 || q > 1000000) return 'corr_moveQtyInvalid';
      if (moveToLocationId == locationId) return 'corr_moveSame';
      if (moveCurrentQty == null) return 'corr_failed';
    } else if (moveQty != null) {
      return 'corr_movePick';
    }
    if (currentQty != null && currentQty == proposedQty && !hasMove) {
      return 'corr_noChange';
    }
    if (photoCount < 1) return 'corr_photoRequired';
    if (photoCount > stockCorrectionMaxPhotos) return 'corr_photoTooMany';
    return null;
  }

  /// The payload stored in the outbox (no photos yet: their paths are added
  /// when they are uploaded).
  Map<String, Object?> toJson() => <String, Object?>{
        'source_kind': source.wire,
        if ((sourceId ?? '').isNotEmpty) 'source_id': sourceId,
        if ((sourceClientUuid ?? '').isNotEmpty)
          'source_client_uuid': sourceClientUuid,
        if ((stockId ?? '').isNotEmpty) 'stock_id': stockId,
        if ((itemId ?? '').isNotEmpty) 'item_id': itemId,
        if ((locationId ?? '').isNotEmpty) 'location_id': locationId,
        if (currentQty != null) 'current_qty': currentQty,
        'proposed_qty': proposedQty,
        'reason_code': reason.wire,
        if (note.trim().isNotEmpty) 'reason': note.trim(),
        if (hasMove) ...<String, Object?>{
          'move_to_location_id': moveToLocationId,
          'move_qty': moveQty,
          'move_current_qty': moveCurrentQty,
        },
      };

  /// What the server receives.
  Map<String, Object?> toPayload(String clientUuid, List<String> photoPaths) =>
      <String, Object?>{
        'client_uuid': clientUuid,
        ...toJson(),
        'photos': photoPaths,
      };
}

/// A request as the server returns it (`inv_entry_correction_list`).
@immutable
final class StockCorrectionRequest {
  const StockCorrectionRequest({
    required this.id,
    required this.status,
    required this.currentQty,
    required this.proposedQty,
    this.itemCode,
    this.itemName,
    this.site,
    this.locationCode,
    this.locationName,
    this.moveToCode,
    this.moveToName,
    this.moveQty,
    this.reasonCode,
    this.reason,
    this.photos = const <String>[],
    this.requestedByName,
    this.requestedAt,
    this.decidedByName,
    this.decidedAt,
    this.decisionNote,
    this.mine = false,
  });

  factory StockCorrectionRequest.fromJson(Map<String, Object?> j) {
    num n(Object? v) => v is num ? v : (num.tryParse('${v ?? ''}') ?? 0);
    num? nn(Object? v) => v == null ? null : n(v);
    String? s(Object? v) {
      final String t = '${v ?? ''}'.trim();
      return t.isEmpty ? null : t;
    }

    DateTime? d(Object? v) => v == null ? null : DateTime.tryParse('$v');
    final Object? ph = j['photos'];
    return StockCorrectionRequest(
      id: '${j['id'] ?? ''}',
      status: s(j['status']) ?? 'submitted',
      currentQty: n(j['current_qty']),
      proposedQty: n(j['proposed_qty']),
      itemCode: s(j['item_code']),
      itemName: s(j['item_name']),
      site: s(j['site']),
      locationCode: s(j['location_code']),
      locationName: s(j['location_name']),
      moveToCode: s(j['move_to_code']),
      moveToName: s(j['move_to_name']),
      moveQty: nn(j['move_qty']),
      reasonCode: s(j['reason_code']),
      reason: s(j['reason']),
      photos: ph is List
          ? ph
              .map((Object? e) => '$e')
              .where((String e) => e.isNotEmpty)
              .toList()
          : const <String>[],
      requestedByName: s(j['requested_by_name']),
      requestedAt: d(j['requested_at']),
      decidedByName: s(j['decided_by_name']),
      decidedAt: d(j['decided_at']),
      decisionNote: s(j['decision_note']),
      mine: j['mine'] == true,
    );
  }

  final String id;
  final String status;
  final num currentQty;
  final num proposedQty;
  final String? itemCode;
  final String? itemName;
  final String? site;
  final String? locationCode;
  final String? locationName;
  final String? moveToCode;
  final String? moveToName;
  final num? moveQty;
  final String? reasonCode;
  final String? reason;
  final List<String> photos;
  final String? requestedByName;
  final DateTime? requestedAt;
  final String? decidedByName;
  final DateTime? decidedAt;
  final String? decisionNote;
  final bool mine;

  num get difference => proposedQty - currentQty;
  bool get open => status == 'submitted';

  /// True when the signed-in person may decide it: not their own, still
  /// open, and they hold adjustment_approve. The server stays the boundary.
  bool decidableBy({required bool canApprove}) => canApprove && open && !mine;
}

/// Signed difference text ("+3", "-2", "0"). Pure, for tests.
String formatCorrectionDifference(num d) {
  String q(num v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';
  if (d > 0) return '+${q(d)}';
  if (d < 0) return '-${q(-d)}';
  return '0';
}
