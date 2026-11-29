// Layout-pass review screenshots of the handover screens (history, detail,
// wizard step 1). Not a golden. Runs only when TP_LAYOUT_SHOTS is set; see
// test/features/layout_shots/shot_harness.dart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/handover/data/handover_draft_store.dart';
import 'package:tyre_pulse/features/handover/data/handover_remote_repository.dart';
import 'package:tyre_pulse/features/handover/data/handover_submission_queue.dart';
import 'package:tyre_pulse/features/handover/domain/handover_draft.dart';
import 'package:tyre_pulse/features/handover/domain/handover_record.dart';
import 'package:tyre_pulse/features/handover/domain/queued_handover.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_detail_screen.dart';
import 'package:tyre_pulse/features/handover/presentation/handover_history_screen.dart';
import 'package:tyre_pulse/features/handover/presentation/new_handover_screen.dart';

import '../layout_shots/shot_harness.dart';

const String _me = 'c2f9a806-1d9c-4c3a-9a38-0bd7fefb087e';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: _me,
  role: UserRole.known(RoleId.manager),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.manager)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  activeCountry: 'KSA',
  fullName: 'Demo Manager',
);

HandoverRecord _record(String id, Map<String, Object?> extra) =>
    HandoverRecord.fromRow(<String, dynamic>{
      'id': id,
      'country': 'KSA',
      'created_by': _me,
      ...extra,
    });

final List<HandoverRecord> _mine = <HandoverRecord>[
  _record('h1', <String, Object?>{
    'asset_no': 'TM514',
    'document_no': 'HO-2026-0141',
    'handover_type': 'shift_change',
    'approval_status': 'pending',
    'handover_at': '2026-11-28T06:10:00Z',
    'damage_count': 2,
    'receiver_decision': 'accepted_with_notes',
  }),
  _record('h2', <String, Object?>{
    'asset_no': 'MP083',
    'document_no': 'HO-2026-0139',
    'handover_type': 'to_workshop',
    'approval_status': 'approved',
    'handover_at': '2026-11-27T14:40:00Z',
  }),
  _record('h3', <String, Object?>{
    'asset_no': 'WL207',
    'document_no': 'HO-2026-0133',
    'handover_type': 'driver_to_driver',
    'approval_status': 'rejected',
    'handover_at': '2026-11-26T09:05:00Z',
    'fit_to_drive': false,
    'receiver_decision': 'refused',
  }),
];

final HandoverRecord _detail = _record('h1', <String, Object?>{
  'asset_no': 'TM514',
  'document_no': 'HO-2026-0141',
  'handover_type': 'shift_change',
  'approval_status': 'pending',
  'handover_at': '2026-11-28T06:10:00Z',
  'from_driver': 'Omar Outgoing',
  'to_driver': 'Ali Incoming',
  'odometer_km': 84990,
  'fuel_level_pct': 62,
  'shift': 'day',
  'site': 'NHC',
  'fit_to_drive': true,
  'receiver_decision': 'accepted_with_notes',
  'receiver_note': 'Left mirror loose',
  'notes': 'Mixer drum washed. Small dent on rear left.',
  'checklist': <Map<String, Object?>>[
    <String, Object?>{'key': 'tyres_wheel_nuts', 'result': 'ok'},
    <String, Object?>{'key': 'lights_indicators', 'result': 'ok'},
    <String, Object?>{
      'key': 'mirrors',
      'result': 'defect',
      'note': 'Left mirror loose',
    },
    <String, Object?>{'key': 'brakes_air', 'result': 'na'},
  ],
  'equipment': <Map<String, Object?>>[
    <String, Object?>{'key': 'fire_extinguisher', 'present': true},
    <String, Object?>{'key': 'warning_triangle', 'present': false},
  ],
  'damages': <Map<String, Object?>>[
    <String, Object?>{
      'view': 'left',
      'type': 'dent',
      'level': 'minor',
      'note': 'Rear left panel',
      'x': 0.5,
      'y': 0.5,
    },
  ],
});

final class _Remote implements HandoverRemoteRepository {
  @override
  Future<List<HandoverRecord>> myHandovers({
    required String createdBy,
    int limit = 50,
  }) async =>
      _mine;

  @override
  Future<List<HandoverRecord>> pendingHandovers({
    String? country,
    int limit = 50,
  }) async =>
      _mine;

  @override
  Future<HandoverRecord?> byId(String id) async => _detail;

  @override
  Future<String?> currentUserDisplayName(String userId) async =>
      'Demo Manager';

  @override
  Future<String?> myLinkedDriverId(String userId) async => null;

  @override
  Future<List<HandoverDriverOption>> listDrivers({String? country}) async =>
      const <HandoverDriverOption>[];

  @override
  Future<List<String>> listSites({String? country}) async =>
      const <String>['NHC', 'DEMO PLANT'];

  @override
  Future<HandoverOpenIssuesResult> openIssues(String assetNo) async =>
      const HandoverOpenIssuesResult(HandoverOpenIssuesStatus.loaded);

  @override
  Future<double?> latestEngineHours(String assetNo, {String? country}) async =>
      null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Drafts implements HandoverDraftStore {
  @override
  Future<void> clear(String userKey) async {}
  @override
  Future<HandoverDraft?> read(String userKey) async => null;
  @override
  Future<void> save(String userKey, HandoverDraft draft) async {}
}

final class _Queue implements HandoverSubmissionQueue {
  @override
  Future<HandoverQueueReadResult> list() async =>
      const HandoverQueueReadResult.ok(<QueuedHandover>[]);
  @override
  Future<int> pendingCount() async => 0;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _Fleet implements VehicleFleetSource {
  @override
  Future<Map<String, dynamic>?> fetchByAssetNo({
    required String assetNo,
    required String? country,
    String? organisationId,
  }) async =>
      null;
  @override
  Future<List<Map<String, dynamic>>> fetchPage({
    required int from,
    required int to,
    required String? country,
  }) async =>
      const <Map<String, dynamic>>[];
}

List<Override> _overrides() => <Override>[
      workspaceContextProvider.overrideWithValue(_workspace),
      handoverRemoteRepositoryProvider.overrideWithValue(_Remote()),
      handoverSubmissionQueueProvider.overrideWithValue(_Queue()),
      handoverDraftStoreProvider.overrideWithValue(_Drafts()),
      vehicleFleetRepositoryProvider
          .overrideWithValue(VehicleFleetRepository(_Fleet())),
      vehicleFleetListProvider.overrideWith(
        (Ref ref) async => VehicleFleetListLoaded(
          assets: <VehicleAsset>[
            VehicleAsset.fromRow(<String, dynamic>{
              'id': 'v-TM514',
              'asset_no': 'TM514',
              'vehicle_type': 'TR-MIXER',
              'site': 'NHC',
              'country': 'KSA',
              'current_km': 84990,
            }),
          ],
          truncated: false,
        ),
      ),
    ];

void main() {
  setUpAll(() async {
    final Directory docs = Directory.systemTemp.createTempSync('handover_lay');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (MethodCall call) async => docs.path,
    );
    await loadLayoutShotFonts();
  });

  layoutShot(
    'handover_history',
    overrides: _overrides,
    home: () => const HandoverHistoryScreen(),
  );
  layoutShot(
    'handover_detail',
    overrides: _overrides,
    home: () => const HandoverDetailScreen(
      route: HandoverDetailRoute(handoverId: HandoverId('h1')),
    ),
    height: 1600,
  );
  layoutShot(
    'handover_new_step1',
    overrides: _overrides,
    home: () => const NewHandoverScreen(
      route: NewHandoverRoute(assetNo: AssetNo('TM514')),
    ),
    height: 1400,
  );
}
