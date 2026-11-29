/// Vehicle washing - driver-captured wash records.
///
/// Ported from `mobile/lib/wash.ts` (`mobile/` is READ-ONLY reference
/// material - see `AGENTS.md` rule "Never edit them from this project"),
/// which itself states it "mirrors lib/meterLogs.ts" - see
/// `features/meter_logs/data/meter_log_repository.dart`'s own library
/// comment for the reasoning shared between the two: reads go direct to
/// Supabase (org/country/site RLS enforced server-side); the WRITE routes
/// through the shared offline command queue (`WASH_RECORD`, an ordinary
/// idempotent insert command already declared in
/// `lib/core/sync/command_registry.dart` - not a bespoke queue) so a wash
/// logged with no signal is never lost.
///
/// # `cost` / `water_liters` / `duration_min` are deliberately never written
///
/// `wash_records` and `CommandType.washRecord`'s field allow-list both still
/// carry these three columns, but `mobile/lib/wash.ts`'s own comment on
/// `submitWash` says plainly: "cost / water_liters / duration_min are no
/// longer written (removed per field feedback)". This repository follows
/// that instruction exactly - it never populates those three keys - rather
/// than reintroducing input for them. This is a disclosed, intentional gap
/// matching the reference source, not an oversight; `WashingScreen` carries
/// no controls for them either.
///
/// # `wash_date` is locked to today; `wash_time` is captured automatically
///
/// [submitWash] always dates the record today (a caller-supplied
/// [SubmitWashInput.washDate] is accepted only for parity with the
/// reference's own optional override - `WashingScreen` never offers a way
/// to set one) and computes `wash_time` as the device's LOCAL `HH:MM` at the
/// moment of the call - never user-editable, mirroring `submitWash`'s own
/// comment: "Time is captured automatically at save (local HH:MM), never
/// user-editable."
///
/// # Why there is no "synced / pending" distinction here either
///
/// Same reasoning as `meter_log_repository.dart`'s own library comment:
/// `QueuedCommandRepository.enqueue` never attempts an online write, so this
/// Flutter port cannot honestly report the RN reference's synchronous
/// online/offline outcome. `WashingScreen` reports a single "saved" outcome,
/// matching this codebase's own established convention
/// (`checklist_fill_controller.dart`'s `submit()`).
library;

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/database/dao/queue_dao.dart'
    show QueuedMediaAttachment;
import 'package:tyre_pulse/core/network/settle_all.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart'
    show SupabaseFailure;
import 'package:tyre_pulse/core/network/supabase_gateway.dart';
import 'package:tyre_pulse/core/network/supabase_tables.dart';
import 'package:tyre_pulse/core/sync/command_registry.dart';
import 'package:tyre_pulse/core/sync/module_photo_command_pusher.dart'
    show modulePhotoFileName;
import 'package:tyre_pulse/core/sync/queued_command_repository.dart';
import 'package:tyre_pulse/core/sync/supabase_command_pusher.dart'
    show moduleMediaBucket, washMediaPrefix;
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart'
    show PagedRows, fetchAllPages;
import 'package:tyre_pulse/features/washing/data/wash_record.dart';
import 'package:uuid/uuid.dart';

const String _washBaseColumns = 'id,asset_no,vehicle_type,wash_date,wash_time,'
    'wash_type,site,bay,washed_by,water_liters,cost,duration_min,'
    'odometer_km,status,notes,photos,created_at,created_by,entry_name,entry_username,wash_details,captured_at';

/// Supervisor verification and next-due columns
/// (`supabase/migrations/20261127182119_wash_supervisor_verification.sql`).
/// Read with a fallback to [_washBaseColumns]: PostgREST refuses the whole
/// request for an unknown column, so history keeps working on a database
/// that has not received that migration yet.
const String _washVerificationColumns =
    ',verification_status,verified_by,verified_at,verification_note,next_wash_due';

/// PostgREST codes for a column the server does not carry yet.
const Set<String> _washMissingColumnCodes = <String>{
  '42703', // undefined_column
  'PGRST204', // column not in the schema cache
};

/// True only when the read was refused because a column does not exist on
/// this database (a server without the verification migration). A missing
/// TABLE, a permission refusal or a network failure is NOT this.
bool isWashMissingColumn(Object error) {
  final String? code = switch (error) {
    SupabaseFailure(:final String? code) => code,
    PostgrestException(:final String? code) => code,
    _ => null,
  };
  return _washMissingColumnCodes.contains((code ?? '').trim().toUpperCase());
}

/// Runs [read] with the [full] column list and, only when that is refused
/// for a missing column, once more with [base]. Every other failure is
/// rethrown, so verification data is never silently dropped.
Future<({String columns, T rows})> readWithWashColumnFallback<T>(
  Future<T> Function(String columns) read, {
  required String full,
  required String base,
}) async {
  try {
    return (columns: full, rows: await read(full));
  } on Object catch (error) {
    if (!isWashMissingColumn(error)) rethrow;
    return (columns: base, rows: await read(base));
  }
}

/// Roles allowed to verify a wash. Mirrors `wash_verifier_role()` in the
/// migration above; the server re-checks every call.
const Set<String> kWashVerifierRoleNames = <String>{
  'admin',
  'manager',
  'director',
  'fleet supervisor',
  'maintenance supervisor',
  'workshop supervisor',
};

bool isWashVerifierRole(String? roleName) =>
    kWashVerifierRoleNames.contains((roleName ?? '').trim().toLowerCase());

/// Local (device-timezone) `YYYY-MM-DD`. This feature's own copy of the same
/// small technique `meter_log_repository.dart`'s `todayIsoDate` provides -
/// see that function's own doc comment for why no timezone correction is
/// needed in Dart, unlike the ported `todayISODate()`.
String todayIsoDate() {
  final DateTime now = DateTime.now();
  final String y = now.year.toString().padLeft(4, '0');
  final String m = now.month.toString().padLeft(2, '0');
  final String d = now.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Local `HH:MM`, mirroring `submitWash`'s own `now.getHours()`/
/// `now.getMinutes()` - both already local-time getters in JavaScript, so
/// this needs no UTC round trip either.
String _nowLocalHhMm() {
  final DateTime now = DateTime.now();
  final String h = now.hour.toString().padLeft(2, '0');
  final String m = now.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// What [WashRepository.submitWash] actually sent.
final class SubmitWashInput {
  const SubmitWashInput({
    required this.assetNo,
    this.vehicleType,
    this.site,
    this.country,
    this.washedBy,
    this.washDate,
    this.washType,
    this.status,
    this.bay,
    this.odometerKm,
    this.notes,
    this.photoLocalPaths = const <String>[],
    this.washDetails,
  });

  final String assetNo;
  final String? vehicleType;
  final String? site;
  final String? country;

  /// The operator's name. `washed_by` on the row.
  final String? washedBy;

  /// `YYYY-MM-DD`. Defaults to [todayIsoDate] when null - see the library
  /// comment on why `WashingScreen` never supplies one of its own.
  final String? washDate;

  /// One of [kWashTypes]. Required to submit - validated by the caller
  /// before this is constructed.
  final String? washType;

  /// One of [kWashStatusChoices]. Falls back to [kWashDefaultStatus] when
  /// blank, mirroring `submitWash`'s own
  /// `input.status?.trim() || 'In Progress'`.
  final String? status;

  final String? bay;
  final num? odometerKm;
  final String? notes;

  /// Up to [WashPhotoCapture.maxPhotos] local file paths, in display order.
  final List<String> photoLocalPaths;
  final Map<String, dynamic>? washDetails;
}

/// The narrow surface this feature needs from Supabase. Abstract so a
/// screen/controller can be tested against a fake, mirroring
/// `MeterLogRepository`'s own split.
abstract interface class WashRepository {
  /// Recent wash records (this org, country/site scoped by RLS), newest
  /// first, bounded to [limit] (matches the TS source's own default of
  /// 200 - it is also the source the "due for wash" list is derived from,
  /// which needs enough history to see every asset's most recent wash).
  /// Throws on failure, mirroring `listRecentWashes`'s own `if (error)
  /// throw error`.
  Future<List<WashRecord>> listRecentWashes({int limit = 200});

  /// Logs a vehicle wash for [workspace]. Never throws for an ordinary
  /// offline condition, for the same reason
  /// `MeterLogRepository.submitMeterReading` does not.
  Future<Set<String>> submitWash({
    required WorkspaceContext workspace,
    required SubmitWashInput input,
  });

  /// The signed-in user's display name (`full_name` else `username`), used
  /// only to pre-fill the "Operator name" field - mirroring
  /// `mobile/app/(app)/washing.tsx`'s own `useState(profile?.full_name ??
  /// '')`. [WorkspaceContext] does not carry a display name itself (only
  /// `WorkspaceProfile`, an earlier/raw shape, does), so this repository
  /// reads `profiles` directly - the SAME columns, the SAME best-effort
  /// contract, and the SAME reasoning
  /// `InspectionApprovalRepository.currentUserDisplayName`
  /// (`lib/features/approvals/data/inspection_approval_repository.dart`)
  /// already establishes for the identical need on a sibling feature:
  /// returns `null` on any failure or when nothing is found, and a missing
  /// display name must never block logging a wash.
  Future<String?> currentUserDisplayName(String userId);

  /// Records a supervisor's verification through the `verify_wash_record`
  /// RPC, which stamps the verifier and time server-side and refuses the
  /// person who logged the wash. Throws on refusal or failure.
  Future<void> verifyWash(String washId, {String? note});
}

final class SupabaseWashRepository
    with SupabaseGateway
    implements WashRepository {
  SupabaseWashRepository(this._client, this._commands);

  final SupabaseClient _client;
  final QueuedCommandRepository _commands;

  static const Uuid _uuid = Uuid();

  /// PostgREST's own per-response cap.
  static const int _washPageSize = 1000;

  /// The complete-history bound the screen has always enforced.
  static const int _washHistoryLimit = 20000;

  @override
  Future<List<WashRecord>> listRecentWashes({int limit = 200}) async {
    String columns = _washBaseColumns + _washVerificationColumns;
    Future<List<Map<String, dynamic>>> page(String select, int from, int to) =>
        guard<List<Map<String, dynamic>>>(
          () => _client
              .from(SupabaseTables.washRecords)
              .select(select)
              .order('wash_date', ascending: false, nullsFirst: false)
              .order('created_at', ascending: false)
              .order('id')
              .range(from, to),
        );

    // The first page doubles as the column probe: when the verification
    // columns are not on this database yet the read is refused as a missing
    // column, and it is asked again with the base columns. Any other failure
    // (offline, permission, timeout) is reported, never hidden behind a
    // quieter read that drops the verification data. That saves the separate one-row
    // probe round trip the history used to pay on every open.
    final ({String columns, List<Map<String, dynamic>> rows}) probe =
        await readWithWashColumnFallback<List<Map<String, dynamic>>>(
      (String select) => page(select, 0, _washPageSize - 1),
      full: columns,
      base: _washBaseColumns,
    );
    columns = probe.columns;
    final List<Map<String, dynamic>> first = probe.rows;

    // Fetch complete history; never derive due status or staff totals from a
    // silent 200-row cap. Bound runaway history explicitly. Pages are the
    // server's full 1,000 rows and the rest go out three at a time, so a
    // long history costs a few round trips instead of one per 500 rows.
    final PagedRows<Map<String, dynamic>> paged =
        await fetchAllPages<Map<String, dynamic>>(
      (int from, int to) async =>
          from == 0 ? first : await page(columns, from, to),
      pageSize: _washPageSize,
      maxRows: _washHistoryLimit,
      concurrency: 3,
    );
    if (paged.truncated) {
      throw StateError('Wash history exceeds the complete-history limit.');
    }
    final List<Map<String, dynamic>> rows = paged.rows;
    final missing = rows
        .where(
          (r) =>
              r['created_by'] != null &&
              r['entry_name'] == null &&
              r['entry_username'] == null,
        )
        .toList();
    // Name look-ups for older rows, 500 ids per call, all at once.
    final List<List<Map<String, dynamic>>> chunks =
        <List<Map<String, dynamic>>>[
      for (var start = 0; start < missing.length; start += 500)
        missing.sublist(
          start,
          (start + 500) < missing.length ? start + 500 : missing.length,
        ),
    ];
    final List<Future<dynamic>> lookups = <Future<dynamic>>[
      for (final List<Map<String, dynamic>> chunk in chunks)
        guard<dynamic>(
          () => _client.rpc(
            'wash_entry_people',
            params: {'p_ids': chunk.map((r) => r['id']).toList()},
          ),
        ),
    ];
    if (lookups.length > 1) await settleAll(lookups);
    for (int i = 0; i < chunks.length; i++) {
      final result = await lookups[i];
      final people = {
        for (final p in (result as List<dynamic>).cast<Map<String, dynamic>>())
          p['id']: p,
      };
      for (final row in chunks[i]) {
        row['entry_name'] = people[row['created_by']]?['full_name'];
        row['entry_username'] = people[row['created_by']]?['username'];
      }
    }
    final List<Object?> verifiers = <Object?>{
      for (final Map<String, dynamic> r in rows)
        if (r['verified_by'] != null) r['verified_by'],
    }.toList();
    if (verifiers.isNotEmpty) {
      try {
        // Verifier names come from `profiles` (bounded list); a reader who
        // cannot see that profile simply gets no name.
        final List<Map<String, dynamic>> people =
            await guard<List<Map<String, dynamic>>>(
          () => _client
              .from(SupabaseTables.profiles)
              .select('id,full_name,username')
              .inFilter('id', verifiers.take(500).toList()),
        );
        final Map<Object?, String?> names = <Object?, String?>{
          for (final Map<String, dynamic> p in people)
            p['id']: (p['full_name'] as String?)?.trim().isNotEmpty == true
                ? p['full_name'] as String
                : p['username'] as String?,
        };
        for (final Map<String, dynamic> r in rows) {
          r['verified_by_name'] = names[r['verified_by']];
        }
      } on Object {
        // Names are a nicety; the verification status still shows.
      }
    }
    return <WashRecord>[
      for (final Map<String, dynamic> row in rows) WashRecord.fromRow(row),
    ];
  }

  @override
  Future<Set<String>> submitWash({
    required WorkspaceContext workspace,
    required SubmitWashInput input,
  }) async {
    // Refuse loss of evidence before enqueueing, even on an older registry.
    final allowed =
        CommandRegistry.specFor(CommandType.washRecord).fieldAllowList;
    if (input.washDetails != null && !allowed.contains('wash_details')) {
      throw StateError('This build cannot queue washing evidence.');
    }
    final String asset = input.assetNo.trim();
    final String date = input.washDate ?? todayIsoDate();
    final List<String> photos = <String>[
      for (final String path in input.photoLocalPaths)
        if (path.trim().isNotEmpty) path,
    ];
    final String status = _trimmedOrNull(input.status) ?? kWashDefaultStatus;

    final EnqueueResult result = await _commands.enqueue(
      type: CommandType.washRecord,
      payload: <String, Object?>{
        'asset_no': asset,
        'vehicle_type': _trimmedOrNull(input.vehicleType),
        'site': _trimmedOrNull(input.site),
        'country': input.country,
        'created_by': workspace.userId,
        'captured_at': DateTime.now().toUtc().toIso8601String(),
        if (input.washDetails != null) 'wash_details': input.washDetails,
        'washed_by': _trimmedOrNull(input.washedBy),
        'wash_date': date,
        'wash_time': _nowLocalHhMm(),
        'wash_type': _trimmedOrNull(input.washType),
        'bay': _trimmedOrNull(input.bay),
        'odometer_km': input.odometerKm,
        'status': status,
        'notes': _trimmedOrNull(input.notes),
        'photos': photos.isEmpty ? null : photos,
        // Deliberately absent: cost, water_liters, duration_min. See the
        // library comment.
      },
      workspace: workspace,
      now: DateTime.now(),
      attachments: <QueuedMediaAttachment>[
        for (int i = 0; i < photos.length; i++)
          QueuedMediaAttachment(
            localPath: photos[i],
            // Lands under tyre-photos/modules/wash/<user>/ - the same place
            // the web app uploads wash photos - and the payload's local path
            // is swapped for its tp-storage reference at push time
            // (`ModulePhotoCommandPusher`).
            fileName: modulePhotoFileName(
              prefix: washMediaPrefix,
              unique: _uuid.v4(),
              localName: _basename(photos[i]),
            ),
            orderIndex: i,
            bucket: moduleMediaBucket,
          ),
      ],
      country: input.country ?? workspace.activeCountry,
      // One wash per asset per day from this device, plus a random suffix
      // so a genuine second wash the same day still records - see
      // `MeterLogRepository._freshSuffix`'s own doc comment for why the
      // suffix needs no RN-runtime compatibility shim in Dart, and why it
      // is safe to mint exactly once here.
      idempotencyKey: 'wash_${asset}_${date}_${_uuid.v4().substring(0, 8)}',
    );

    return result.droppedFields;
  }

  @override
  Future<void> verifyWash(String washId, {String? note}) async {
    await guard<dynamic>(
      () => _client.rpc(
        'verify_wash_record',
        params: <String, Object?>{'p_id': washId, 'p_note': note},
      ),
    );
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

  static String _basename(String path) {
    final int slash = path.lastIndexOf(RegExp(r'[\\/]'));
    return slash < 0 ? path : path.substring(slash + 1);
  }
}

String? _trimmedOrNull(String? raw) {
  final String trimmed = raw?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
