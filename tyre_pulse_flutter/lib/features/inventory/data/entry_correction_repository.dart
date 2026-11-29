/// "Request correction" on a count line already sent, or a stock movement
/// already posted.
///
/// This never edits the entry. It records a request
/// (`inv_entry_correction_request`, migration
/// 20261129120000_inv_entry_correction_requests.sql) that a DIFFERENT person
/// with "adjustment_approve" reads and decides; the stock is then corrected
/// through the existing governed paths (recount, discrepancy review, movement
/// reversal). The counter can never overwrite their own count.
///
/// Online only: whether an open request already exists, and whether the
/// entry is still the caller's, are live server facts. Until the migration is
/// applied the RPC is missing, which [SupabaseFailure.isSchemaMismatch]
/// reports and the screen shows as "not set up yet".
library;

import 'package:flutter/foundation.dart' show immutable;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/network/supabase_gateway.dart';

abstract final class EntryCorrectionRpcs {
  static const String request = 'inv_entry_correction_request';
}

/// What the entry is.
enum EntryCorrectionTarget {
  countLine('count_line'),
  stockMovement('stock_movement');

  const EntryCorrectionTarget(this.wire);
  final String wire;
}

/// One request, ready to send. Pure, for tests.
@immutable
final class EntryCorrectionDraft {
  const EntryCorrectionDraft({
    required this.target,
    required this.reason,
    this.targetId,
    this.targetClientUuid,
    this.proposedQty,
  });

  final EntryCorrectionTarget target;

  /// The server row id (a movement), or null for a count line the phone
  /// knows only by its own [targetClientUuid].
  final String? targetId;
  final String? targetClientUuid;
  final String reason;
  final num? proposedQty;

  /// A copy key for the first problem, or null when it can be sent. The
  /// server repeats every check.
  String? validate() {
    final String r = reason.trim();
    if (r.length < 3) return 'corr_reasonRequired';
    if (r.length > 1000) return 'corr_reasonTooLong';
    final num? q = proposedQty;
    if (q != null && (q < 0 || q > 1000000)) return 'corr_qtyInvalid';
    if ((targetId ?? '').isEmpty && (targetClientUuid ?? '').isEmpty) {
      return 'corr_failed';
    }
    return null;
  }

  Map<String, Object?> toPayload(String clientUuid) => <String, Object?>{
        'client_uuid': clientUuid,
        'target_kind': target.wire,
        if ((targetId ?? '').isNotEmpty) 'target_id': targetId,
        if ((targetClientUuid ?? '').isNotEmpty)
          'target_client_uuid': targetClientUuid,
        'reason': reason.trim(),
        if (proposedQty != null) 'proposed_qty': proposedQty,
      };
}

/// The server's answer.
@immutable
final class EntryCorrectionOutcome {
  const EntryCorrectionOutcome({
    required this.id,
    required this.status,
    this.replayed = false,
  });

  factory EntryCorrectionOutcome.fromJson(Object? value) {
    final Map<String, dynamic> m =
        value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
    return EntryCorrectionOutcome(
      id: m['id']?.toString() ?? '',
      status: m['status']?.toString() ?? 'submitted',
      replayed: m['replayed'] == true,
    );
  }

  final String id;
  final String status;
  final bool replayed;
}

abstract interface class EntryCorrectionRepository {
  Future<EntryCorrectionOutcome> request(
    EntryCorrectionDraft draft, {
    required String clientUuid,
  });
}

final class SupabaseEntryCorrectionRepository
    with SupabaseGateway
    implements EntryCorrectionRepository {
  SupabaseEntryCorrectionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<EntryCorrectionOutcome> request(
    EntryCorrectionDraft draft, {
    required String clientUuid,
  }) =>
      guard<EntryCorrectionOutcome>(
        () async {
          final Object? r = await _client.rpc<Object?>(
            EntryCorrectionRpcs.request,
            params: <String, Object?>{'p_payload': draft.toPayload(clientUuid)},
          );
          return EntryCorrectionOutcome.fromJson(r);
        },
        timeout: const Duration(seconds: 30),
      );
}

/// Maps a server refusal to a copy key. Pure, for tests.
String entryCorrectionFailureKey(Object error) {
  if (error is SupabaseFailure) {
    if (error.isSchemaMismatch) return 'corr_notSetUp';
    if (error.isConnectivity) return 'corr_offline';
  }
  final String m =
      (error is SupabaseFailure ? error.rawMessage ?? '' : '').toLowerCase();
  if (m.contains('already open')) return 'corr_alreadyOpen';
  if (m.contains('only the person')) return 'corr_notYours';
  if (m.contains('already closed')) return 'corr_countClosed';
  if (m.contains('already reversed')) return 'corr_alreadyReversed';
  if (m.contains('not found')) return 'corr_notFound';
  return 'corr_failed';
}
