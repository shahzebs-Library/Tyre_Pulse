// Review screenshots of the accident screens for the layout pass (not a
// golden). Skipped unless TP_LAYOUT_SHOTS is set; see
// test/features/layout_shots/shot_harness.dart.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/accidents/accidents_providers.dart';
import 'package:tyre_pulse/features/accidents/data/accident_claim_repository.dart';
import 'package:tyre_pulse/features/accidents/data/accident_report_repository.dart';
import 'package:tyre_pulse/features/accidents/data/accident_report_vehicle_photo.dart';
import 'package:tyre_pulse/features/accidents/data/accident_repository.dart';
import 'package:tyre_pulse/features/accidents/data/accident_tasks_repository.dart';
import 'package:tyre_pulse/features/accidents/domain/accident_models.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_case_screen.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_claims_screen.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_dashboard_screen.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_detail_screen.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_my_tasks_screen.dart';
import 'package:tyre_pulse/features/accidents/presentation/accident_report_screen.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';

import '../layout_shots/shot_harness.dart';
import 'presentation/accident_case_workspace_fakes.dart';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: 'reporter-1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.admin)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'workspace-1',
  companyId: 'workspace-1',
  activeCountry: 'KSA',
  fullName: 'Fleet Reporter',
);

const AccidentRecord _rearEnd = AccidentRecord(
  id: 'acc-1',
  referenceNo: 'ACC-2026-0182',
  assetNo: 'Mixer 3208',
  site: 'Diriyah',
  incidentDate: '2026-05-11 08:15',
  location: 'Gate 4',
  accidentType: 'rear_end',
  severity: 'moderate',
  status: 'under_review',
  reporterName: 'Ahmed K.',
  caseStatus: 'under_insurance_review',
  workflowStage: 'insurance',
  nextStep: 'Register insurance claim',
  expectedReleaseDate: '2026-09-03',
);

const AccidentRecord _rollover = AccidentRecord(
  id: 'acc-rollover',
  referenceNo: 'ACC-2026-0183',
  assetNo: 'Pump 3012',
  site: 'Qiddiya',
  incidentDate: '2026-05-12',
  accidentType: 'rollover',
  severity: 'severe',
  status: 'closed',
);

const AccidentRecord _legacy = AccidentRecord(
  id: 'acc-legacy',
  referenceNo: 'ACC-2025-0010',
  assetNo: 'Loader 12',
  site: 'NHC',
  incidentDate: '2025-02-01',
  accidentType: 'collision',
  severity: 'minor',
  status: 'reported',
  closureLevel: 'legacy_closed',
);

const AccidentCaseSnapshot _snapshot = AccidentCaseSnapshot(
  accident: _rearEnd,
  provisioned: true,
  workstreams: <AccidentWorkstream>[
    AccidentWorkstream(
      id: 'ws-evidence',
      key: 'incident_evidence',
      status: 'completed',
      required: true,
    ),
    AccidentWorkstream(
      id: 'ws-insurance',
      key: 'insurance',
      status: 'in_progress',
      required: true,
      team: 'Insurance Team',
    ),
  ],
);

final class _Repo implements AccidentRepository {
  @override
  Future<AccidentListPage> list({
    required int offset,
    required int pageSize,
    String? country,
    String? reporterId,
    Set<String> assignedAccidentIds = const <String>{},
  }) async =>
      AccidentListPage(
        items: offset == 0
            ? const <AccidentRecord>[_rearEnd, _rollover, _legacy]
            : const <AccidentRecord>[],
        hasMore: false,
      );

  @override
  Future<AccidentRecord?> byId(String id) async => _rearEnd;

  @override
  Future<AccidentCaseSnapshot?> caseById(String id, {String? country}) async =>
      _snapshot;
}

AccidentTask _task(
  String id, {
  bool mine = true,
  bool overdue = false,
  String sla = 'none',
  num days = 1,
}) =>
    AccidentTask.fromRow(<String, dynamic>{
      'workstream_id': id,
      'accident_id': '00000000-0000-0000-0000-0000000000$id',
      'workstream_key': 'repair',
      'workstream_name': 'Repair',
      'reference_no': 'ACC-$id',
      'asset_no': 'TM$id',
      'site': 'NHC',
      'assigned_to_me': mine,
      'overdue': overdue,
      'sla_state': sla,
      'days_in_step': days,
      'owner_role': 'PMV Manager',
    });

final class _Reports implements AccidentReportRepository {
  @override
  Future<Set<String>> submit({
    required WorkspaceContext workspace,
    required SubmitAccidentReportInput input,
  }) async =>
      const <String>{};
}

final class _NoPhotos implements AccidentVehiclePhotoSource {
  @override
  Future<Map<String, String>> uploadedPhotoPaths() async =>
      const <String, String>{};
  @override
  Future<String> signedUrl(String path) async => throw StateError(path);
}

const VehicleAsset _pump = VehicleAsset(
  id: 'pump-5-axle',
  assetNo: 'CP3012',
  make: 'SANY',
  model: 'SYG5360THB',
  vehicleType: 'SANY Concrete Pump 5 axle',
  site: 'Diriyah',
  status: 'Active',
  operatorName: 'Driver One',
  currentKm: 128400,
  registrationNo: 'ABC 1234',
);

List<Override> _common() => <Override>[
      ...accidentCaseWorkspaceOverrides(workspace: _workspace),
      accidentRepositoryProvider.overrideWithValue(_Repo()),
      accidentMyTasksProvider.overrideWith(
        (Ref ref) async => AccidentTasksResult(
          available: true,
          tasks: sortAccidentTasks(<AccidentTask>[
            _task('01', sla: 'running', days: 3),
            _task('02', overdue: true, sla: 'breached', days: 9),
            _task('03', mine: false, sla: 'warning'),
          ]),
        ),
      ),
      accidentClaimRepositoryProvider.overrideWithValue(
        AccidentClaimRepository(
          (String id) async => null,
          (String name, Map<String, dynamic> params) async => null,
        ),
      ),
      accidentReportRepositoryProvider.overrideWithValue(_Reports()),
      accidentVehiclePhotoSourceProvider.overrideWithValue(_NoPhotos()),
      vehicleFleetListProvider.overrideWith(
        (Ref ref) async => const VehicleFleetListLoaded(
          assets: <VehicleAsset>[_pump],
          truncated: false,
        ),
      ),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'accidents_dashboard',
    overrides: _common,
    home: () => const AccidentDashboardScreen(route: AccidentDashboardRoute()),
  );
  layoutShot(
    'accidents_my_tasks',
    overrides: _common,
    home: () => const AccidentMyTasksScreen(route: AccidentTasksRoute()),
  );
  layoutShot(
    'accidents_claims',
    overrides: _common,
    home: () => const AccidentClaimsScreen(accidentId: 'acc-1'),
  );
  layoutShot(
    'accidents_detail',
    overrides: _common,
    height: 1400,
    home: () => const AccidentDetailScreen(
      route: AccidentDetailRoute(accidentId: AccidentId('acc-1')),
    ),
  );
  layoutShot(
    'accidents_case',
    overrides: _common,
    height: 1400,
    home: () => const AccidentCaseScreen(
      route: AccidentCaseRoute(accidentId: AccidentId('acc-1')),
    ),
  );
  layoutShot(
    'accidents_report',
    overrides: _common,
    height: 1400,
    home: () => const AccidentReportScreen(route: AccidentReportRoute()),
  );
}
