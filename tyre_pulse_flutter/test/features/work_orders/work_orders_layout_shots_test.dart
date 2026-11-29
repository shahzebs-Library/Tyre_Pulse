// Layout-pass review screenshots of the work order screens (list, detail).
// Not a golden. Runs only when TP_LAYOUT_SHOTS is set; see
// test/features/layout_shots/shot_harness.dart.
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/features/work_orders/data/work_order_item.dart';
import 'package:tyre_pulse/features/work_orders/data/work_order_repository.dart';
import 'package:tyre_pulse/features/work_orders/presentation/work_order_detail_screen.dart';
import 'package:tyre_pulse/features/work_orders/presentation/work_orders_list_screen.dart';
import 'package:tyre_pulse/features/work_orders/work_orders_providers.dart';

import '../layout_shots/shot_harness.dart';

final class _Repo implements WorkOrderRepository {
  static const List<WorkOrderItem> rows = <WorkOrderItem>[
    WorkOrderItem(
      id: 'wo-open',
      workOrderNo: 'WO-2025-0055',
      assetNo: 'WL207',
      workType: 'Alignment',
      description: 'Alignment check',
      status: 'Open',
      priority: 'Medium',
      site: 'Qiddiya G2',
      openedAt: '2026-08-28T08:00:00Z',
    ),
    WorkOrderItem(
      id: 'wo-progress',
      workOrderNo: 'WO-2025-0056',
      assetNo: 'TM514',
      workType: 'Inspection',
      description: 'Engine overheating',
      status: 'In Progress',
      priority: 'High',
      site: 'Qiddiya G2',
      country: 'Saudi Arabia',
      openedAt: '2026-08-28T08:00:00Z',
      startedAt: '2026-08-28T10:28:00Z',
    ),
    WorkOrderItem(
      id: 'wo-progress2',
      workOrderNo: 'WO-2025-0057',
      assetNo: 'MP083',
      workType: 'Tyre Change',
      description: 'Replace 2RO tyre, sidewall cut on the outer dual',
      status: 'In Progress',
      priority: 'Critical',
      site: 'NHC',
      openedAt: '2026-08-29T08:00:00Z',
      startedAt: '2026-08-29T09:00:00Z',
    ),
    WorkOrderItem(
      id: 'wo-completed',
      workOrderNo: 'WO-2025-0054',
      assetNo: 'PT118',
      workType: 'Tyre Change',
      description: 'Replace 2RO tyre',
      status: 'Completed',
      priority: 'Low',
      site: 'Qiddiya G2',
      openedAt: '2026-08-27T08:00:00Z',
      startedAt: '2026-08-27T09:00:00Z',
      completedAt: '2026-08-27T11:00:00Z',
    ),
  ];

  @override
  Future<Set<String>?> advanceStatus({
    required WorkspaceContext workspace,
    required WorkOrderItem current,
  }) async =>
      <String>{};

  @override
  Future<WorkOrderItem?> byId(String id) async =>
      rows.where((WorkOrderItem r) => r.id == id).firstOrNull;

  @override
  Future<Set<String>> create({
    required WorkspaceContext workspace,
    required CreateWorkOrderInput input,
  }) async =>
      <String>{};

  @override
  Future<String?> currentUserDisplayName(String userId) async => null;

  @override
  Future<List<WorkOrderItem>> listRecent({
    String? country,
    int limit = 300,
  }) async =>
      rows;
}

List<Override> _overrides() => <Override>[
      workOrderRepositoryProvider.overrideWithValue(_Repo()),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'work_orders_list',
    overrides: _overrides,
    home: () => const WorkOrdersListScreen(route: WorkOrdersRoute()),
  );
  layoutShot(
    'work_order_detail',
    overrides: _overrides,
    home: () => const WorkOrderDetailScreen(
      route: WorkOrderDetailRoute(workOrderId: WorkOrderId('wo-progress')),
    ),
    height: 1300,
  );
}
