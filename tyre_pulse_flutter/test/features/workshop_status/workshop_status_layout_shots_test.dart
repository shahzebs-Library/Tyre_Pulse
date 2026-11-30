// Review screenshots of the workshop status screens (layout pass). Not a
// golden. Runs only with TP_LAYOUT_SHOTS set; see
// ../layout_shots/shot_harness.dart.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/workshop_status/data/workshop_intake_repository.dart';
import 'package:tyre_pulse/features/workshop_status/data/workshop_status_repository.dart';
import 'package:tyre_pulse/features/workshop_status/domain/workshop_intake.dart';
import 'package:tyre_pulse/features/workshop_status/domain/workshop_status_record.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_intake_screen.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_status_detail_screen.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_status_list_screen.dart';
import 'package:tyre_pulse/features/workshop_status/workshop_status_providers.dart';

import '../layout_shots/shot_harness.dart';

final List<WorkshopStatusRecord> _records = <WorkshopStatusRecord>[
  WorkshopStatusRecord.fromRow(const <String, dynamic>{
    'id': 'r1',
    'asset_no': 'TM514',
    'site': 'NHC',
    'current_stage': 'Waiting for Parts',
    'ooc_since': '2026-10-01',
    'responsible_user_id': 'me',
    'updated_at': '2026-10-07T08:12:33.123456+00:00',
  }),
  WorkshopStatusRecord.fromRow(const <String, dynamic>{
    'id': 'r3',
    'asset_no': 'MP083',
    'site': 'NHC',
    'current_stage': 'Under Repair',
    'ooc_since': '2026-10-05',
    'responsible_user_id': 'me',
    'last_manual_update_at': '2026-10-07T06:00:00+00:00',
    'updated_at': '2026-10-07T06:00:00+00:00',
  }),
  WorkshopStatusRecord.fromRow(const <String, dynamic>{
    'id': 'r2',
    'asset_no': 'MP200',
    'site': 'RUMAH',
    'updated_at': '2026-10-07T08:00:00+00:00',
  }),
];

final class _Repo implements WorkshopStatusRepository {
  @override
  Future<WorkshopStatusList> listActive({String? country}) async =>
      WorkshopStatusList(records: _records, truncated: false);

  @override
  Future<WorkshopStatusRecord?> fetch(String id) async =>
      _records.firstWhere((WorkshopStatusRecord r) => r.id == id);

  @override
  Future<WorkshopStatusPermissions> myPermissions() async =>
      const WorkshopStatusPermissions(view: true, update: true, assign: true);

  @override
  Future<void> update({
    required String recordId,
    required Map<String, String?> patch,
    required String? expectedUpdatedAt,
  }) async {}
}

final class _Intake implements WorkshopIntakeRepository {
  @override
  Future<WorkshopIntakePermissions> myPermissions() async =>
      const WorkshopIntakePermissions(intake: true, intakeConfirm: true);

  @override
  Future<List<WorkshopIntakeRecord>> listWaiting({
    required String userId,
    String? country,
  }) async =>
      <WorkshopIntakeRecord>[
        WorkshopIntakeRecord.fromRow(const <String, dynamic>{
          'id': 'a',
          'asset_no': 'TM701',
          'site': 'NHC',
          'confirm_status': 'pending_confirm',
          'intake_source': 'sheet',
          'routed_to': <String>['me'],
          'current_active': true,
          'submitted_by': 'other',
          'submitted_by_name': 'Ali',
          'priority': 'High',
          'complaint': 'Brake noise',
        }),
        WorkshopIntakeRecord.fromRow(const <String, dynamic>{
          'id': 'b',
          'asset_no': 'TM628',
          'confirm_status': 'pending_confirm',
          'intake_source': 'phone',
          'routed_to': <String>['me'],
          'current_active': true,
          'submitted_by': 'me',
          'submitted_by_name': 'Me',
        }),
      ];

  @override
  Future<Object?> addVehicle({
    required String country,
    required Map<String, String> fields,
    required String clientKey,
  }) async =>
      null;

  @override
  Future<IntakeVehicleLookup> lookupVehicle({
    required String country,
    required String assetNo,
  }) async =>
      const IntakeVehicleLookup(sites: <String>['NHC']);

  @override
  Future<Object?> confirm(List<String> ids) async => null;

  @override
  Future<void> returnToSender({
    required String id,
    required String reason,
  }) async {}
}

List<Override> _status() => <Override>[
      workshopStatusRepositoryProvider.overrideWithValue(_Repo()),
      workshopStatusUserIdProvider.overrideWithValue('me'),
      workshopStatusClockProvider
          .overrideWithValue(() => DateTime(2026, 10, 7, 15)),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'workshop_status_list',
    overrides: _status,
    home: () => const WorkshopStatusListScreen(route: WorkshopStatusRoute()),
  );
  layoutShot(
    'workshop_status_detail',
    height: 1800,
    overrides: _status,
    home: () => WorkshopStatusDetailScreen(record: _records.first),
  );
  layoutShot(
    'workshop_intake',
    height: 1400,
    overrides: () => <Override>[
      workshopIntakeRepositoryProvider.overrideWithValue(_Intake()),
      workshopStatusUserIdProvider.overrideWithValue('me'),
      activeCountryProvider.overrideWithValue('KSA'),
    ],
    home: () => const WorkshopIntakeScreen(),
  );
}
