/// Everything this feature reads from or writes to Supabase directly: the site
/// list, pushing a completed handover, reading them back for the history and
/// detail screens, and the two-stage sign-off through
/// `decide_handover_approval`.
///
/// Modelled on `inspection_remote_repository.dart` and
/// `inspection_approval_repository.dart`. Vehicle picking is NOT duplicated
/// here - the wizard consumes `features/assets`' own fleet list, the same way
/// the inspection port does, rather than re-querying `vehicle_fleet` a second,
/// possibly-drifting way.
///
/// # Why the sign-off goes through an RPC, never a direct table update
///
/// `decide_handover_approval` (SECURITY DEFINER) derives the signer identity
/// from `auth.uid()`, enforces the rung order, refuses an unsigned or out-of-
/// order sign-off, and raises an "already decided" conflict when two signers
/// race the same row. A direct `.update()` would trust the client for who
/// signed and could skip a rung - the same reasoning the inspection and
/// checklist decisions use. The `guard_handover_approval_stages` BEFORE UPDATE
/// trigger additionally refuses a forged `approval_status` change made through
/// a plain PostgREST update, so the RPC is the only sign-off path.
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/network/supabase_gateway.dart';
import 'package:tyre_pulse/core/network/supabase_tables.dart';
import 'package:tyre_pulse/features/handover/domain/handover_damage_marker.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_late_photos.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';

/// The `.or(...)` filter that scopes a queue to [country], or null for the
/// whole (RLS-bounded) queue. Mirrors `inspectionApprovalCountryFilter`: a null
/// row `country` is visible to everyone under the RESTRICTIVE country RLS, so a
/// signer with no country (or several) must see the whole queue rather than an
/// empty one. `'All'` is also treated as "no filter".
String? handoverCountryFilter(String? country) {
  final String trimmed = country?.trim() ?? '';
  if (trimmed.isEmpty || trimmed == 'All') return null;
  return 'country.eq.$trimmed,country.is.null';
}

/// What a supervisor or incharge decided, and what they typed while deciding.
final class HandoverDecision {
  const HandoverDecision({
    required this.handoverId,
    required this.approved,
    this.signatureDataUrl,
    this.note,
  });

  final String handoverId;
  final bool approved;

  /// A drawn signature `data:` URL. `decide_handover_approval` refuses an
  /// APPROVAL without one; a rejection needs none but DOES need a [note].
  final String? signatureDataUrl;

  /// The reason for a rejection (required by the RPC), optional on approval.
  final String? note;
}

/// The narrow surface this feature needs from Supabase. Abstract so the wizard,
/// the sync engine and the detail screen can be tested against a fake.
abstract interface class HandoverRemoteRepository {
  /// Distinct, active site names, optionally scoped to [country]. Best-effort:
  /// returns `[]` rather than throwing, so a field user is never blocked from
  /// starting because the site picker failed to populate.
  Future<List<String>> listSites({String? country});

  /// Pushes [payload] as a real `handover_reports` row, upserting on
  /// `client_uuid` so a retried write can never create a duplicate. Throws
  /// [SupabaseFailure] on any failure - the sync engine decides from there
  /// whether that means "queue it" or "genuinely rejected".
  Future<void> upsertHandover({
    required HandoverPayload payload,
    required String clientUuid,
  });

  /// One handover by its server row id. Null when it does not exist or is not
  /// readable under RLS.
  Future<HandoverRecord?> byId(String id);

  /// This user's own submitted handovers, newest first, bounded to [limit].
  Future<List<HandoverRecord>> myHandovers({
    required String createdBy,
    int limit = 100,
  });

  /// Handovers awaiting a sign-off (supervisor or incharge rung), newest first,
  /// bounded to [limit]. For a signer's queue. Country is a convenience scope,
  /// not a security boundary - RLS is.
  Future<List<HandoverRecord>> pendingHandovers({
    String? country,
    int limit = 100,
  });

  /// Approves, moves on, or returns the handover named by [input.handoverId]
  /// via `decide_handover_approval`. Throws on any failure - including a server
  /// refusal such as "already decided" - so the caller surfaces it as a
  /// decision that did NOT happen, never a silent success.
  Future<void> decide(HandoverDecision input);

  /// The signed-in user's display name (`full_name` else `username`), for the
  /// "signing as" line. Best-effort: null on any failure or nothing found.
  Future<String?> currentUserDisplayName(String userId);

  /// Active drivers in the register (RLS scoped), for the party pickers.
  /// Best-effort: `[]` on failure so the typed-name path still works.
  Future<List<HandoverDriverOption>> listDrivers({String? country});

  /// The row a queued submission created, found by its idempotency key.
  Future<HandoverRecord?> byClientUuid(String clientUuid);

  /// Records one party's signature through `sign_handover`. Online only:
  /// throws [SupabaseFailure] (cause `offline` when there is no connection).
  Future<HandoverSignResult> sign(HandoverSignInput input);

  /// The driver-register id linked to the signed-in account
  /// (`driver_account_links`), or null. Null only means the screen asks for
  /// the on-behalf confirmation; the server decides.
  Future<String?> myLinkedDriverId(String userId);

  /// The latest engine-hours reading of [assetNo] (`engine_hours_logs`), or
  /// null when there is none or it cannot be read. Never throws: the wizard
  /// only uses it to refuse an hour meter below what is on record.
  Future<double?> latestEngineHours(String assetNo, {String? country});

  /// What the last handover of [assetNo] left behind, through
  /// `get_vehicle_open_handover_issues`. Never throws: a server without that
  /// function, or no connection, comes back as a status the wizard explains.
  Future<HandoverOpenIssuesResult> openIssues(String assetNo);

  /// The receiver's accept / accept-with-notes / refuse, through
  /// `decide_handover_receipt`. Never throws: a refusal, a missing function or
  /// no connection all come back as [HandoverReceiptResult.reason].
  Future<HandoverReceiptResult> decideReceipt(HandoverReceiptInput input);

  /// Writes photo references that finished uploading AFTER the row was
  /// saved, onto the row created under [clientUuid]. Throws
  /// [SupabaseFailure] on failure (for example once the record is signed and
  /// frozen) so the caller keeps the photos queued.
  Future<void> attachPhotos({
    required String clientUuid,
    required List<String> photos,
    required List<HandoverDamageMarker> damages,
    required List<HandoverCheckEntry> checklist,
  });
}

/// How a [HandoverRemoteRepository.openIssues] read ended.
enum HandoverOpenIssuesStatus {
  /// Read fine; [HandoverOpenIssuesResult.issues] may still be null when the
  /// vehicle has no earlier handover.
  loaded,

  /// The server does not have the function yet.
  unavailable,

  /// No connection.
  offline,

  /// Anything else; the wizard lets the driver continue.
  failed,
}

final class HandoverOpenIssuesResult {
  const HandoverOpenIssuesResult(this.status, [this.issues]);
  final HandoverOpenIssuesStatus status;
  final HandoverOpenIssues? issues;
}

final class HandoverReceiptInput {
  const HandoverReceiptInput({
    required this.handoverId,
    required this.decision,
    this.note,
    this.reviewedOpenIssues = false,
  });
  final String handoverId;
  final HandoverReceiverDecision decision;
  final String? note;
  final bool reviewedOpenIssues;

  Map<String, Object?> toParams() => <String, Object?>{
        'p_id': handoverId,
        'p_decision': decision.key,
        'p_note': (note ?? '').trim().isEmpty ? null : note!.trim(),
        'p_reviewed_open_issues': reviewedOpenIssues,
      };
}

final class HandoverReceiptResult {
  const HandoverReceiptResult({required this.ok, this.reason, this.message});

  final bool ok;

  /// The server's reason code (`reason_required`, `forbidden`,
  /// `already_decided`, `review_open_issues`, ...) or `unavailable` /
  /// `offline` / `failed` from the client.
  final String? reason;

  /// A user-safe sentence for a client-side failure, when there is one.
  final String? message;
}

/// A driver from the register.
final class HandoverDriverOption {
  const HandoverDriverOption({
    required this.id,
    required this.name,
    this.employeeId,
    this.site,
  });
  final String id;
  final String name;
  final String? employeeId;
  final String? site;

  String get label =>
      employeeId == null || employeeId!.isEmpty ? name : '$name · $employeeId';
}

/// What the device collected for one signature.
final class HandoverSignInput {
  const HandoverSignInput({
    required this.handoverId,
    required this.party,
    required this.signature,
    this.signerName,
    this.latitude,
    this.longitude,
    this.accuracyMeters,
    this.locationStatus,
    this.onBehalf = false,
  });
  final String handoverId;

  /// Sent as `p_on_behalf`: true whenever the account is not the party's own
  /// linked driver. Only a supervisor-level account is accepted with it.
  final bool onBehalf;
  final HandoverParty party;

  /// A `data:image/png;base64,...` URL from the signature pad.
  final String signature;
  final String? signerName;
  final double? latitude;
  final double? longitude;
  final double? accuracyMeters;

  /// `denied` or `unavailable` when there is no fix.
  final String? locationStatus;

  Map<String, Object?> toParams() => <String, Object?>{
        'p_id': handoverId,
        'p_party': party.key,
        'p_signature': signature,
        'p_signer_name': signerName,
        'p_latitude': latitude,
        'p_longitude': longitude,
        'p_accuracy_m': accuracyMeters,
        'p_location_status':
            latitude == null || longitude == null ? locationStatus : null,
        'p_on_behalf': onBehalf,
      };
}

/// The server's answer: who it recorded and when (server time).
final class HandoverSignResult {
  const HandoverSignResult({this.signedName, this.signedAt, this.status});
  final String? signedName;
  final String? signedAt;
  final String? status;
}

final class SupabaseHandoverRemoteRepository
    with SupabaseGateway
    implements HandoverRemoteRepository {
  SupabaseHandoverRemoteRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<String>> listSites({String? country}) async {
    try {
      return await guard<List<String>>(() async {
        var query = _client
            .from(SupabaseTables.sites)
            .select('name')
            .eq('active', true);
        if (country != null && country.isNotEmpty) {
          query = query.eq('country', country);
        }
        final List<Map<String, dynamic>> rows = await query.order('name');
        final List<String> names = <String>[];
        final Set<String> seen = <String>{};
        for (final row in rows) {
          final Object? name = row['name'];
          if (name is String && name.trim().isNotEmpty && seen.add(name)) {
            names.add(name);
          }
        }
        return names;
      });
    } on Object {
      return const <String>[];
    }
  }

  @override
  Future<void> upsertHandover({
    required HandoverPayload payload,
    required String clientUuid,
  }) async {
    final Map<String, Object?> full = payload.toRow();
    final Map<String, Object?> legacy = HandoverPayload.legacyRow(full);
    final Object? legacySignature = full['signature_url'];
    final bool hasLegacySignature =
        legacySignature != null && '$legacySignature'.trim().isNotEmpty;
    Map<String, Object?> withoutAuth(Map<String, Object?> row) =>
        <String, Object?>{
          for (final MapEntry<String, Object?> e in row.entries)
            if (!HandoverPayload.authorizationKeys.contains(e.key))
              e.key: e.value,
        };

    // Each step runs only when the previous one failed on a column the
    // server does not know, newest server first:
    //  1. everything;
    //  2. without the full-handover columns (20261128150000 not applied);
    //  3. without the authorization-paper columns too (20261126171000 not
    //     applied). That server cannot collect the two drivers' signatures,
    //     so an unsigned paper would reach the supervisor as if signed: only
    //     a row that carries the legacy signature may take this step.
    final List<Map<String, Object?>> rows = <Map<String, Object?>>[
      full,
      legacy,
      if (HandoverPayload.authorizationKeys.any(legacy.containsKey) &&
          hasLegacySignature)
        withoutAuth(legacy),
    ];
    SupabaseFailure? last;
    for (final Map<String, Object?> row in rows) {
      try {
        await _upsertByClientUuid(row, clientUuid);
        return;
      } on SupabaseFailure catch (failure) {
        last = failure;
        if (failure.cause == SupabaseFailureCause.onConflictInferenceFailed) {
          break; // client_uuid exists but has no unique index yet.
        }
        if (failure.cause != SupabaseFailureCause.schemaMismatch) rethrow;
        if (_mentionsClientUuid(failure)) break;
      }
    }
    // The server has no usable `client_uuid` yet (every phone handover failed
    // on this before 20261128150000). Write once, keyed on the handover's own
    // stable identity instead: the same device user, vehicle and handover
    // time can only ever be this one submission.
    final SupabaseFailure failure = last!;
    if (!_mentionsClientUuid(failure) &&
        failure.cause != SupabaseFailureCause.onConflictInferenceFailed) {
      throw failure;
    }
    for (final Map<String, Object?> row in rows.skip(1)) {
      try {
        await _insertOnce(row);
        return;
      } on SupabaseFailure catch (next) {
        if (next.cause != SupabaseFailureCause.schemaMismatch) rethrow;
      }
    }
    throw failure;
  }

  Future<void> _upsertByClientUuid(
    Map<String, Object?> row,
    String clientUuid,
  ) =>
      guard<void>(() async {
        await _client.from(SupabaseTables.handoverReports).upsert(
          <String, Object?>{...row, 'client_uuid': clientUuid},
          onConflict: 'client_uuid',
          ignoreDuplicates: true,
        );
      });

  Future<void> _insertOnce(Map<String, Object?> row) => guard<void>(() async {
        final Object? createdBy = row['created_by'];
        if (createdBy != null) {
          final List<Map<String, dynamic>> existing = await _client
              .from(SupabaseTables.handoverReports)
              .select('id')
              .eq('created_by', '$createdBy')
              .eq('asset_no', '${row['asset_no']}')
              .eq('handover_at', '${row['handover_at']}')
              .limit(1);
          if (existing.isNotEmpty) return; // An earlier attempt landed.
        }
        await _client.from(SupabaseTables.handoverReports).insert(row);
      });

  static bool _mentionsClientUuid(SupabaseFailure failure) =>
      (failure.rawMessage ?? '').toLowerCase().contains('client_uuid');

  @override
  Future<void> attachPhotos({
    required String clientUuid,
    required List<String> photos,
    required List<HandoverDamageMarker> damages,
    required List<HandoverCheckEntry> checklist,
  }) async {
    // Read the row as stored and fill only the photo references that are
    // still empty: after signing the server refuses any other change to
    // checklist / defects / damages, and refuses a shorter photos list.
    Future<Map<String, dynamic>?> read(String columns) =>
        guard<Map<String, dynamic>?>(
          () => _client
              .from(SupabaseTables.handoverReports)
              .select(columns)
              .eq('client_uuid', clientUuid)
              .maybeSingle(),
        );
    Map<String, dynamic>? stored;
    try {
      stored = await read('photos,damages,checklist,defects');
    } on SupabaseFailure catch (failure) {
      if (failure.cause != SupabaseFailureCause.schemaMismatch ||
          _mentionsClientUuid(failure)) {
        rethrow;
      }
      // A server before the full handover: no checklist / defects columns.
      stored = await read('photos,damages');
    }
    if (stored == null) return;
    final Map<String, Object?> values = latePhotoUpdate(
      stored: Map<String, Object?>.from(stored),
      photos: photos,
      damages: damages,
      checklist: checklist,
    );
    if (values.isEmpty) return;
    await guard<void>(() async {
      await _client
          .from(SupabaseTables.handoverReports)
          .update(values)
          .eq('client_uuid', clientUuid);
    });
  }

  @override
  Future<double?> latestEngineHours(String assetNo, {String? country}) async {
    final String asset = assetNo.trim();
    if (asset.isEmpty) return null;
    try {
      final List<Map<String, dynamic>> rows =
          await guard<List<Map<String, dynamic>>>(() {
        PostgrestFilterBuilder<List<Map<String, dynamic>>> q = _client
            .from(SupabaseTables.engineHoursLogs)
            .select('engine_hours')
            .eq('asset_no', asset);
        final String c = (country ?? '').trim();
        if (c.isNotEmpty && c != 'All') q = q.eq('country', c);
        return q.order('reading_date', ascending: false).limit(1);
      });
      final Object? h = rows.isEmpty ? null : rows.first['engine_hours'];
      return h is num && h > 0 ? h.toDouble() : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<HandoverOpenIssuesResult> openIssues(String assetNo) async {
    final String asset = assetNo.trim();
    if (asset.isEmpty) {
      return const HandoverOpenIssuesResult(HandoverOpenIssuesStatus.loaded);
    }
    try {
      final Object? result = await guard<Object?>(
        () => _client.rpc<Object?>(
          'get_vehicle_open_handover_issues',
          params: <String, Object?>{'p_asset_no': asset},
        ),
      );
      return HandoverOpenIssuesResult(
        HandoverOpenIssuesStatus.loaded,
        HandoverOpenIssues.fromJson(result),
      );
    } on SupabaseFailure catch (failure) {
      return HandoverOpenIssuesResult(
        switch (failure.cause) {
          SupabaseFailureCause.schemaMismatch =>
            HandoverOpenIssuesStatus.unavailable,
          SupabaseFailureCause.offline ||
          SupabaseFailureCause.timeout =>
            HandoverOpenIssuesStatus.offline,
          _ => HandoverOpenIssuesStatus.failed,
        },
      );
    } on Object {
      return const HandoverOpenIssuesResult(HandoverOpenIssuesStatus.failed);
    }
  }

  @override
  Future<HandoverReceiptResult> decideReceipt(
    HandoverReceiptInput input,
  ) async {
    try {
      final Object? result = await guard<Object?>(
        () => _client.rpc<Object?>(
          'decide_handover_receipt',
          params: input.toParams(),
        ),
      );
      if (result is Map && result['ok'] == true) {
        return const HandoverReceiptResult(ok: true);
      }
      return HandoverReceiptResult(
        ok: false,
        reason: result is Map ? '${result['reason'] ?? 'failed'}' : 'failed',
      );
    } on SupabaseFailure catch (failure) {
      return HandoverReceiptResult(
        ok: false,
        reason: switch (failure.cause) {
          SupabaseFailureCause.schemaMismatch => 'unavailable',
          SupabaseFailureCause.offline ||
          SupabaseFailureCause.timeout =>
            'offline',
          _ => 'failed',
        },
        message: failure.error.message,
      );
    } on Object {
      return const HandoverReceiptResult(ok: false, reason: 'failed');
    }
  }

  /// Runs [read] with the authorization columns, and once more with the
  /// legacy list when the server has not had that migration applied.
  /// Tries the newest column list first and steps back one migration at a
  /// time (full handover, then the authorization paper) on a server that
  /// does not have those columns yet.
  Future<T> _withColumns<T>(Future<T> Function(String columns) read) async {
    const List<String> lists = <String>[
      '$handoverRecordColumns,$handoverAuthorizationColumns,'
          '$handoverFullColumns',
      '$handoverRecordColumns,$handoverAuthorizationColumns',
      handoverRecordColumns,
    ];
    for (int i = 0; i < lists.length - 1; i++) {
      try {
        return await guard<T>(() => read(lists[i]));
      } on SupabaseFailure catch (failure) {
        if (failure.cause != SupabaseFailureCause.schemaMismatch) rethrow;
      }
    }
    return guard<T>(() => read(lists.last));
  }

  @override
  Future<HandoverRecord?> byId(String id) async {
    final Map<String, dynamic>? row = await _withColumns(
      (String columns) => _client
          .from(SupabaseTables.handoverReports)
          .select(columns)
          .eq('id', id)
          .maybeSingle(),
    );
    if (row == null) return null;
    return HandoverRecord.fromRow(row);
  }

  @override
  Future<HandoverRecord?> byClientUuid(String clientUuid) async {
    final Map<String, dynamic>? row = await _withColumns(
      (String columns) => _client
          .from(SupabaseTables.handoverReports)
          .select(columns)
          .eq('client_uuid', clientUuid)
          .maybeSingle(),
    );
    if (row == null) return null;
    return HandoverRecord.fromRow(row);
  }

  @override
  Future<List<HandoverDriverOption>> listDrivers({String? country}) async {
    try {
      return await guard<List<HandoverDriverOption>>(() async {
        // The register holds hundreds of drivers and the server caps every
        // response at 1000 rows, so read it in pages; a driver who is cut off
        // cannot be picked and the not-the-signing-driver check is lost.
        const int pageSize = 1000;
        const int maxRows = 10000;
        final List<Map<String, dynamic>> rows = <Map<String, dynamic>>[];
        for (int from = 0; from < maxRows; from += pageSize) {
          var query = _client
              .from('drivers')
              .select('id,driver_id,driver_name,site,country,status');
          if (country != null && country.isNotEmpty && country != 'All') {
            query = query.eq('country', country);
          }
          final List<Map<String, dynamic>> page = await query
              .order('driver_name', ascending: true)
              .order('id', ascending: true)
              .range(from, from + pageSize - 1);
          rows.addAll(page);
          if (page.length < pageSize) break;
        }
        return <HandoverDriverOption>[
          for (final Map<String, dynamic> r in rows)
            if ((r['driver_name'] as Object?)?.toString().trim().isNotEmpty ??
                false)
              if ('${r['status'] ?? 'active'}'.toLowerCase() != 'inactive')
                HandoverDriverOption(
                  id: '${r['id']}',
                  name: '${r['driver_name']}'.trim(),
                  employeeId: (r['driver_id'] as Object?)?.toString(),
                  site: (r['site'] as Object?)?.toString(),
                ),
        ];
      });
    } on Object {
      return const <HandoverDriverOption>[];
    }
  }

  @override
  Future<String?> myLinkedDriverId(String userId) async {
    if (userId.isEmpty) return null;
    try {
      final Map<String, dynamic>? row = await guard<Map<String, dynamic>?>(
        () => _client
            .from('driver_account_links')
            .select('driver_id')
            .eq('user_id', userId)
            .maybeSingle(),
      );
      final Object? id = row?['driver_id'];
      return id == null ? null : '$id';
    } on Object {
      return null;
    }
  }

  @override
  Future<HandoverSignResult> sign(HandoverSignInput input) async {
    final Object? result = await guard<Object?>(
      () => _client.rpc<Object?>(
        SupabaseRpcs.signHandover,
        params: input.toParams(),
      ),
    );
    if (result is Map) {
      return HandoverSignResult(
        signedName: (result['signed_name'] as Object?)?.toString(),
        signedAt: (result['signed_at'] as Object?)?.toString(),
        status: (result['status'] as Object?)?.toString(),
      );
    }
    return const HandoverSignResult();
  }

  @override
  Future<List<HandoverRecord>> myHandovers({
    required String createdBy,
    int limit = 100,
  }) async {
    final List<Map<String, dynamic>> rows =
        await _withColumns<List<Map<String, dynamic>>>(
      (String columns) async => await _client
          .from(SupabaseTables.handoverReports)
          .select(columns)
          .eq('created_by', createdBy)
          .order('created_at', ascending: false)
          .limit(limit),
    );
    return <HandoverRecord>[
      for (final row in rows) HandoverRecord.fromRow(row),
    ];
  }

  @override
  Future<List<HandoverRecord>> pendingHandovers({
    String? country,
    int limit = 100,
  }) async {
    final List<Map<String, dynamic>> rows =
        await _withColumns<List<Map<String, dynamic>>>((String columns) async {
      var query =
          _client.from(SupabaseTables.handoverReports).select(columns).inFilter(
        'approval_status',
        <String>['pending_supervisor', 'pending_incharge'],
      );
      final String? filter = handoverCountryFilter(country);
      if (filter != null) {
        query = query.or(filter);
      }
      return await query.order('created_at', ascending: false).limit(limit);
    });
    return <HandoverRecord>[
      for (final row in rows) HandoverRecord.fromRow(row),
    ];
  }

  @override
  Future<void> decide(HandoverDecision input) async {
    final String? note = _trimmedOrNull(input.note);
    await guard<void>(() async {
      await _client.rpc<Object?>(
        SupabaseRpcs.decideHandoverApproval,
        params: <String, Object?>{
          'p_id': input.handoverId,
          'p_approved': input.approved,
          'p_signature': input.signatureDataUrl,
          'p_note': note,
        },
      );
    });
  }

  @override
  Future<String?> currentUserDisplayName(String userId) async {
    if (userId.isEmpty) return null;
    try {
      final Map<String, dynamic>? row = await guard<Map<String, dynamic>?>(
        () => _client
            .from(SupabaseTables.profiles)
            .select('full_name,username')
            .eq('id', userId)
            .maybeSingle(),
      );
      if (row == null) return null;
      final String full =
          (row['full_name'] as Object?)?.toString().trim() ?? '';
      if (full.isNotEmpty) return full;
      final String username =
          (row['username'] as Object?)?.toString().trim() ?? '';
      return username.isEmpty ? null : username;
    } on Object {
      return null;
    }
  }

  static String? _trimmedOrNull(String? raw) {
    final String trimmed = raw?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }
}
