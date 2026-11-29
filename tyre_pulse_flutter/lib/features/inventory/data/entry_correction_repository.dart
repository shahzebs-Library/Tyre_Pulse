/// "Correct stock here": the server calls for stock corrections per location.
///
/// | Action | RPC | Who |
/// |---|---|---|
/// | Ask for a correction (with photos) | `inv_entry_correction_request` | store roles that count or receive |
/// | Approve / reject | `inv_entry_correction_decide` | a DIFFERENT person with adjustment_approve (and Admin) |
/// | Withdraw own request | `inv_entry_correction_cancel` | the requester |
/// | Requests for an item / open requests | `inv_entry_correction_list` | requester and approvers in scope (RLS) |
///
/// Migration 20261129120000_inv_entry_correction_requests.sql. On approval
/// the SERVER posts the movement in the same transaction and refuses when the
/// stock at the location changed since the request; the phone never changes
/// stock itself. Until the migration is applied the RPCs are missing, which
/// [SupabaseFailure.isSchemaMismatch] reports and the screens show as "not
/// set up yet".
library;

import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/network/supabase_gateway.dart';
import 'package:tyre_pulse/features/inventory/data/inventory_backend.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';

abstract final class EntryCorrectionRpcs {
  static const String request = 'inv_entry_correction_request';
  static const String decide = 'inv_entry_correction_decide';
  static const String cancel = 'inv_entry_correction_cancel';
  static const String list = 'inv_entry_correction_list';
}

/// The server's answer to a request.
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
  /// Sends one request ([payload] already carries client_uuid and photos).
  Future<EntryCorrectionOutcome> request(Map<String, Object?> payload);

  Future<void> decide({
    required String id,
    required bool approve,
    String? note,
  });

  Future<void> cancel(String id);

  /// Requests for [itemId], or every request with [status] the caller may
  /// read (the approver's queue).
  Future<List<StockCorrectionRequest>> list({String? itemId, String? status});

  /// Uploads one photo; an object already at [path] counts as uploaded.
  Future<void> uploadPhoto(String path, Uint8List bytes);

  /// The quantity on hand of one stock line now, or null when unreadable.
  Future<num?> currentQty(String stockId);
}

final class SupabaseEntryCorrectionRepository
    with SupabaseGateway
    implements EntryCorrectionRepository {
  SupabaseEntryCorrectionRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<EntryCorrectionOutcome> request(Map<String, Object?> payload) =>
      guard<EntryCorrectionOutcome>(
        () async => EntryCorrectionOutcome.fromJson(
          await _client.rpc<Object?>(
            EntryCorrectionRpcs.request,
            params: <String, Object?>{'p_payload': payload},
          ),
        ),
        timeout: const Duration(seconds: 30),
      );

  @override
  Future<void> decide({
    required String id,
    required bool approve,
    String? note,
  }) =>
      guard<void>(
        () async {
          await _client.rpc<Object?>(
            EntryCorrectionRpcs.decide,
            params: <String, Object?>{
              'p_payload': <String, Object?>{
                'id': id,
                'decision': approve ? 'approve' : 'reject',
                if ((note ?? '').trim().isNotEmpty) 'note': note!.trim(),
              },
            },
          );
        },
        timeout: const Duration(seconds: 30),
      );

  @override
  Future<void> cancel(String id) => guard<void>(() async {
        await _client.rpc<Object?>(
          EntryCorrectionRpcs.cancel,
          params: <String, Object?>{
            'p_payload': <String, Object?>{'id': id},
          },
        );
      });

  @override
  Future<List<StockCorrectionRequest>> list({
    String? itemId,
    String? status,
  }) =>
      guard<List<StockCorrectionRequest>>(() async {
        final Object? r = await _client.rpc<Object?>(
          EntryCorrectionRpcs.list,
          params: <String, Object?>{
            'p_payload': <String, Object?>{
              if ((itemId ?? '').isNotEmpty) 'item_id': itemId,
              if ((status ?? '').isNotEmpty) 'status': status,
              'limit': 100,
            },
          },
        );
        return parseStockCorrectionRequests(r);
      });

  @override
  Future<void> uploadPhoto(String path, Uint8List bytes) =>
      guard<void>(() async {
        try {
          await _client.storage.from(inventoryPhotoBucket).uploadBinary(
                path,
                bytes,
                fileOptions: const FileOptions(
                  contentType: 'image/jpeg',
                  upsert: false,
                ),
              );
        } on StorageException catch (e) {
          final String m = e.message.toLowerCase();
          if (e.statusCode == '409' ||
              m.contains('already exists') ||
              m.contains('duplicate')) {
            return;
          }
          rethrow;
        }
      });

  @override
  Future<num?> currentQty(String stockId) => guard<num?>(() async {
        final List<Map<String, dynamic>> rows = await _client
            .from('stock_records')
            .select('qty_on_hand')
            .eq('id', stockId)
            .limit(1);
        if (rows.isEmpty) return null;
        final Object? v = rows.first['qty_on_hand'];
        return v is num ? v : num.tryParse('${v ?? ''}');
      });
}

/// Parses the list RPC's json array. Pure, for tests.
List<StockCorrectionRequest> parseStockCorrectionRequests(Object? r) {
  if (r is! List) return const <StockCorrectionRequest>[];
  return r
      .whereType<Map<Object?, Object?>>()
      .map(
        (Map<Object?, Object?> m) => StockCorrectionRequest.fromJson(
          m.map((Object? k, Object? v) => MapEntry('$k', v)),
        ),
      )
      .toList(growable: false);
}

/// Maps a server refusal to a copy key. Pure, for tests.
String entryCorrectionFailureKey(Object error) {
  if (error is SupabaseFailure) {
    if (error.isSchemaMismatch) return 'corr_notSetUp';
    if (error.isConnectivity) return 'corr_offline';
  }
  final String m =
      (error is SupabaseFailure ? error.rawMessage ?? '' : '').toLowerCase();
  if (m.contains('stock changed since this request')) return 'corr_stale';
  if (m.contains('stock changed since you opened')) return 'corr_changed';
  if (m.contains('already open')) return 'corr_alreadyOpen';
  if (m.contains('your own')) return 'corr_ownRequest';
  if (m.contains('only an admin')) return 'corr_adminOnly';
  if (m.contains('adjustment_approve')) return 'corr_noApprove';
  if (m.contains('already decided')) return 'corr_alreadyDecided';
  if (m.contains('only the person')) return 'corr_notYours';
  if (m.contains('photo')) return 'corr_photoFailed';
  if (m.contains('same as the system')) return 'corr_noChange';
  if (m.contains('why the correction is rejected')) return 'corr_rejectNote';
  if (m.contains('scope')) return 'corr_scope';
  if (m.contains('not found')) return 'corr_notFound';
  return 'corr_failed';
}

/// True when a failure means "keep it on the phone and try again later"
/// rather than a refusal the person must act on.
bool entryCorrectionIsRetryable(Object error) =>
    error is SupabaseFailure &&
    (error.isConnectivity || error.isSchemaMismatch);
