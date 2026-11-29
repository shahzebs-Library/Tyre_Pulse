import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/database/app_database.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/sync/command_registry.dart';
import 'package:tyre_pulse/core/sync/queued_command_repository.dart';
import 'package:tyre_pulse/core/sync/sync_engine.dart';
import 'package:tyre_pulse/core/sync/sync_outcome.dart';
import 'package:tyre_pulse/core/sync/sync_workspace_id.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';

import '../database/database_test_support.dart';

/// Regression: `QueuedCommandRepository.enqueue` used to drop
/// [expectedPriorStatusPayloadKey] (it is not a column, so it is not in any
/// allow-list), and the sync engine then failed every optimistic-status
/// command forever. This drives the REAL enqueue path into the REAL engine.

const UserRole _role = UserRole.known(RoleId.reporter);

WorkspaceContext _workspace() => const WorkspaceContext(
      userId: testUser,
      role: _role,
      effectivePermissions: AccessState(role: _role),
      countryScope: CountryScope.none,
      siteScope: SiteScope.none,
      companyId: workspaceA,
      tenantId: workspaceA,
      activeCountry: 'KSA',
    );

class _Call {
  _Call(this.spec, this.payload, this.matchValue, this.expectedPriorStatus);
  final CommandSpec spec;
  final Map<String, Object?> payload;
  final String? matchValue;
  final String? expectedPriorStatus;
}

class _RecordingPusher implements CommandPusher {
  final List<_Call> calls = <_Call>[];

  @override
  Future<List<Map<String, Object?>>> push({
    required CommandSpec spec,
    required Map<String, Object?> payload,
    String? matchValue,
    String? expectedPriorStatus,
  }) async {
    calls.add(_Call(spec, payload, matchValue, expectedPriorStatus));
    return <Map<String, Object?>>[
      <String, Object?>{'id': matchValue},
    ];
  }
}

class _NoUploads implements MediaUploader {
  @override
  Future<MediaUploadResult> upload({
    required String bucket,
    required String localPath,
    required String fileName,
  }) =>
      throw StateError('no media expected');
}

void main() {
  late AppDatabase db;

  setUp(() => db = newMemoryDatabase());
  tearDown(() async => db.close());

  final Map<CommandType, Map<String, Object?>> cases =
      <CommandType, Map<String, Object?>>{
    CommandType.workOrderStatus: <String, Object?>{
      'id': 'row-1',
      'status': 'In Progress',
      'started_at': '2026-11-29T08:00:00.000',
      expectedPriorStatusPayloadKey: 'Open',
    },
    CommandType.correctiveActionStatus: <String, Object?>{
      'id': 'row-1',
      'status': 'closed',
      'closed_at': '2026-11-29T08:00:00.000',
      expectedPriorStatusPayloadKey: 'open',
    },
    CommandType.checklistAssignmentStatus: <String, Object?>{
      'id': 'row-1',
      'status': 'completed',
      'completed_at': '2026-11-29T08:00:00.000',
      expectedPriorStatusPayloadKey: 'pending',
    },
  };

  for (final MapEntry<CommandType, Map<String, Object?>> c in cases.entries) {
    test(
        '${c.key.wireName}: enqueue keeps the prior status and the engine '
        'sends a filtered PATCH', () async {
      final WorkspaceContext workspace = _workspace();
      final EnqueueResult result =
          await QueuedCommandRepository(db.queueDao).enqueue(
        type: c.key,
        payload: c.value,
        workspace: workspace,
        now: testNow,
        entityId: 'row-1',
      );
      expect(result.droppedFields, isEmpty);

      final _RecordingPusher pusher = _RecordingPusher();
      final SyncEngine engine = SyncEngine(
        queueDao: db.queueDao,
        mediaDao: db.mediaDao,
        pusher: pusher,
        uploader: _NoUploads(),
        holderId: 'test',
      );
      final SyncRunSummary summary = await engine.runOnce(
        workspaceId: workspaceIdFor(workspace),
        now: testNow,
      );

      expect(summary.synced, 1, reason: 'the command must not fail');
      final _Call call = pusher.calls.single;
      expect(call.matchValue, 'row-1');
      expect(call.expectedPriorStatus, c.value[expectedPriorStatusPayloadKey]);
      expect(call.payload.containsKey(expectedPriorStatusPayloadKey), isFalse);
      expect(call.payload.containsKey('id'), isFalse);
      expect(call.payload['status'], c.value['status']);
    });
  }
}
