// Review screenshots of the Maintenance Control Center (layout pass). Not a
// golden. Runs only with TP_LAYOUT_SHOTS set; see
// test/features/layout_shots/shot_harness.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/notifications/notifications_providers.dart';
import 'package:tyre_pulse/features/preventive_maintenance/data/maintenance_work_order_repository.dart';
import 'package:tyre_pulse/features/preventive_maintenance/data/pm_repository.dart';
import 'package:tyre_pulse/features/preventive_maintenance/domain/maintenance_work_order.dart';
import 'package:tyre_pulse/features/preventive_maintenance/domain/pm_plan.dart';
import 'package:tyre_pulse/features/preventive_maintenance/pm_providers.dart';
import 'package:tyre_pulse/features/preventive_maintenance/presentation/pm_screen.dart';

import '../layout_shots/shot_harness.dart';

final DateTime _now = DateTime(2026, 9, 15, 9);

final class _Plans implements PmRepository {
  @override
  Future<List<PmPlan>> listActive({String? country}) async => <PmPlan>[
        PmPlan(
          id: 'overdue',
          name: 'Mixer 3821 10,000 km service',
          assetNo: 'TM-3821',
          assetCategory: 'Transit Mixer',
          site: 'Qiddiya',
          status: 'active',
          meterSource: 'odometer',
          priority: 'high',
          nextDue: _now.subtract(const Duration(days: 4)),
          nextDueMeter: 128500,
        ),
        PmPlan(
          id: 'soon',
          name: 'Pump 3012 quarterly service',
          assetNo: 'CP-3012',
          assetCategory: 'Concrete Pump',
          site: 'Diriyah',
          status: 'active',
          meterSource: 'engine_hours',
          nextDue: _now.add(const Duration(days: 8)),
          nextDueMeter: 3150,
        ),
        PmPlan(
          id: 'ok',
          name: 'Loader 509 annual service',
          assetNo: 'WL-0509',
          assetCategory: 'Wheel Loader',
          site: 'Qiddiya',
          status: 'active',
          nextDue: _now.add(const Duration(days: 60)),
        ),
      ];

  @override
  Future<void> recordService(RecordPmServiceInput input) async {}
}

final class _Orders implements MaintenanceWorkOrderRepository {
  @override
  Future<int> countOpenBreakdowns({String? country}) async => 1;

  @override
  Future<int> countActiveWorkOrders({String? country}) async => 32;

  @override
  Future<List<MaintenanceWorkOrder>> listOpenForQueue({
    String? country,
    int limit = 25,
  }) async =>
      <MaintenanceWorkOrder>[
        MaintenanceWorkOrder(
          id: 'repair',
          workOrderNo: 'GCKR/JC/0102',
          assetNo: 'TM-3999',
          assetCategory: 'TR-MIXER',
          workType: 'Repair',
          status: 'Assigned',
          priority: 'Medium',
          site: 'NHC',
          openedAt: _now.subtract(const Duration(days: 1)),
        ),
        MaintenanceWorkOrder(
          id: 'breakdown',
          workOrderNo: 'GCKR/JC/0101',
          assetNo: 'CP-07',
          assetCategory: 'PUMPS',
          workType: 'Emergency',
          status: 'In Progress',
          priority: 'High',
          site: 'Al Quoz Site',
          openedAt: _now.subtract(const Duration(days: 2)),
          targetCompletion: _now.subtract(const Duration(days: 1)),
          assignedOwnerId: 'tech-1',
          technicianName: 'Khalid R.',
        ),
      ];
}

const AccessState _admin = AccessState(role: UserRole.known(RoleId.admin));

List<Override> _overrides() => <Override>[
      pmClockProvider.overrideWithValue(() => _now),
      pmRepositoryProvider.overrideWithValue(_Plans()),
      maintenanceWorkOrderRepositoryProvider.overrideWithValue(_Orders()),
      accessStateProvider.overrideWithValue(_admin),
      workspaceContextProvider.overrideWithValue(
        const WorkspaceContext(
          userId: 'user-1',
          role: UserRole.known(RoleId.admin),
          effectivePermissions: _admin,
          countryScope: CountryScope.none,
          siteScope: SiteScope.none,
          companyId: 'org-1',
          tenantId: 'org-1',
          fullName: 'Mohammed Saleh',
        ),
      ),
      unreadNotificationsCountProvider.overrideWithValue(
        const AsyncData<int>(2),
      ),
    ];

Widget _home() =>
    const PreventiveMaintenanceScreen(route: PreventiveMaintenanceRoute());

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot('pm_screen', overrides: _overrides, home: _home, height: 1600);
  layoutShot(
    'pm_record_sheet',
    overrides: _overrides,
    home: _home,
    before: (WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('pm.record.overdue')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('pm.record.overdue')));
    },
  );
}
