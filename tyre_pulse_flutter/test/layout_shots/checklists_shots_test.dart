// Layout screenshots of the checklist hub.
// ignore_for_file: unused_element_parameter

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/module_registry.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/checklists/checklists_providers.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_draft_repository.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_remote_models.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_remote_repository.dart';
import 'package:tyre_pulse/features/checklists/domain/checklist_field.dart';
import 'package:tyre_pulse/features/checklists/domain/checklist_template.dart';
import 'package:tyre_pulse/features/checklists/presentation/checklists_home_screen.dart';
import 'package:tyre_pulse/features/home/domain/home_work.dart';
import 'package:tyre_pulse/features/home/home_providers.dart';

import 'shot_harness.dart';

const WorkspaceContext _workspace = WorkspaceContext(
  userId: 'operator-1',
  role: UserRole.known(RoleId.inspector),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.inspector)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'org-1',
  companyId: 'org-1',
  activeCountry: 'UAE',
  fullName: 'Imran Nadeem',
);

const VehicleAsset _pumpVehicle = VehicleAsset(
  id: 'vehicle-cp-045',
  assetNo: 'CP-045',
  make: 'SANY',
  model: 'SYG5360THB',
  vehicleType: 'Concrete Pump',
  site: 'Dubai Industrial City',
  currentKm: 68420,
);

const ChecklistTemplateRecord _template = ChecklistTemplateRecord(
  template: ChecklistTemplate(
    id: 'pre-start',
    name: 'Pre-start equipment checklist',
    fields: <ChecklistField>[
      ChecklistField(id: 'brakes', type: 'boolean', label: 'Brakes'),
    ],
  ),
  description: 'Daily equipment safety check',
  category: 'Safety',
  status: 'published',
);

const ChecklistAssignmentRecord _assignment = ChecklistAssignmentRecord(
  id: 'assignment-1',
  templateId: 'pre-start',
  templateName: 'Pre-start equipment checklist',
  site: 'Dubai Industrial City',
  assetNo: 'CP-045',
  dueDate: 'Due now',
  status: 'overdue',
);

final class _ChecklistRemoteFake implements ChecklistRemoteRepository {
  const _ChecklistRemoteFake({
    this.assignments = const <ChecklistAssignmentRecord>[_assignment],
  });

  final List<ChecklistAssignmentRecord> assignments;

  @override
  Future<List<ChecklistTemplateRecord>> listTemplates({
    String? country,
    String? role,
    bool isSuperAdmin = false,
  }) async =>
      const <ChecklistTemplateRecord>[_template];

  @override
  Future<List<ChecklistAssignmentRecord>> listAssignments({
    String? country,
    String? role,
    bool isSuperAdmin = false,
  }) async =>
      assignments;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _ChecklistDraftFake implements ChecklistDraftRepository {
  @override
  Future<List<ChecklistDraftHeader>> draftsForUser(String userId) async =>
      const <ChecklistDraftHeader>[];

  @override
  Future<bool> hasContent(String draftKey) async => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}


void main() {
  setUpAll(loadShotFonts);

  testWidgets('checklists hub', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final List<Override> overrides = <Override>[
      workspaceContextProvider.overrideWithValue(_workspace),
      checklistRemoteRepositoryProvider
          .overrideWithValue(const _ChecklistRemoteFake()),
      checklistDraftRepositoryProvider.overrideWithValue(_ChecklistDraftFake()),
      vehicleDetailProvider('CP-045').overrideWith(
        (Ref ref) async => const VehicleDetailLoaded(_pumpVehicle),
      ),
      checklistPendingSyncCountProvider.overrideWith((Ref ref) async => 0),
      canAccessModuleProvider(ModuleKey.scan).overrideWith((Ref ref) => true),
      canAccessModuleProvider(ModuleKey.inspect)
          .overrideWith((Ref ref) => true),
      canAccessModuleProvider(ModuleKey.vehicles)
          .overrideWith((Ref ref) => true),
      canAccessModuleProvider(ModuleKey.meter).overrideWith((Ref ref) => true),
      canAccessModuleProvider(ModuleKey.approvals)
          .overrideWith((Ref ref) => true),
      homeCanSignInspectionApprovalsProvider.overrideWith((Ref ref) => true),
      homePendingInspectionApprovalsProvider.overrideWith(
        (Ref ref) async => const HomePendingApprovals(count: 2),
      ),
      lastChecklistOdometerProvider('CP-045').overrideWith(
        (Ref ref) async => null,
      ),
      lastChecklistEngineHoursProvider('CP-045')
          .overrideWith((Ref ref) async => 1234.0),
    ];
    await shoot(
      tester,
      name: 'checklists_hub',
      overrides: overrides,
      home: () => const ChecklistsHomeScreen(),
    );
  });
}
