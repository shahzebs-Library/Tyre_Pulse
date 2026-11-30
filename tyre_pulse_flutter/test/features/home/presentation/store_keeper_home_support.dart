/// Providers shared by the Store Keeper Home tests and review screenshots:
/// the real [HomeScreen] and the screens its store tools open, over fakes.
library;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/auth/auth_providers.dart';
import 'package:tyre_pulse/core/database/app_database_provider.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/module_registry.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/alerts/alerts_providers.dart';
import 'package:tyre_pulse/features/alerts/domain/tyre_alert.dart';
import 'package:tyre_pulse/features/home/domain/home_work.dart';
import 'package:tyre_pulse/features/home/home_providers.dart';
import 'package:tyre_pulse/features/home/presentation/home_screen.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_draft_summary.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';
import 'package:tyre_pulse/features/inventory/domain/transfer_models.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/physical_inventory_providers.dart';
import 'package:tyre_pulse/features/my_work/data/my_work_loader.dart';
import 'package:tyre_pulse/features/my_work/domain/my_work_item.dart';
import 'package:tyre_pulse/features/my_work/my_work_providers.dart';
import 'package:tyre_pulse/features/notifications/notifications_providers.dart';
import 'package:tyre_pulse/features/stock_count/data/store_item_repository.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

import '../../../core/auth/auth_test_support.dart' show FakeSecureStore;
import '../../../core/database/database_test_support.dart';

const AccessState keeper =
    AccessState(role: UserRole.known(RoleId.storeKeeper));
const AccessState keeperNoStock = AccessState(
  role: UserRole.known(RoleId.storeKeeper),
  grants: <ModuleKey, GrantEffect>{ModuleKey.stock: GrantEffect.revoke},
);
const AccessState keeperWhoInspects = AccessState(
  role: UserRole.known(RoleId.storeKeeper),
  grants: <ModuleKey, GrantEffect>{ModuleKey.inspect: GrantEffect.grant},
);

const AccessState keeperWhoInspectsNoStock = AccessState(
  role: UserRole.known(RoleId.storeKeeper),
  grants: <ModuleKey, GrantEffect>{
    ModuleKey.inspect: GrantEffect.grant,
    ModuleKey.stock: GrantEffect.revoke,
  },
);

/// A role with no Home plan that was given Stock Count.
const AccessState otherStoreRole = AccessState(
  role: UserRole.known(RoleId.fleetIncharge),
  grants: <ModuleKey, GrantEffect>{ModuleKey.stock: GrantEffect.grant},
);
const AccessState otherRoleNoStock =
    AccessState(role: UserRole.known(RoleId.fleetIncharge));
const AccessState superAdmin = AccessState(
  role: UserRole.known(RoleId.storeKeeper),
  isSuperAdmin: true,
);
const AccessState managerRole =
    AccessState(role: UserRole.known(RoleId.manager));
const AccessState tyreMan = AccessState(role: UserRole.known(RoleId.tyreMan));

AccessState asAccess(Object value) => value as AccessState;

const List<StockItem> keeperRows = <StockItem>[
  StockItem(
    id: 'line-a',
    site: 'DEMO YARD',
    description: 'Oil filter element',
    quantity: 6,
    minimum: 2,
    country: 'KSA',
    locationCode: 'A-01',
    itemCode: 'GC-OF-1',
  ),
  StockItem(
    id: 'line-b',
    site: 'DEMO YARD',
    description: 'Tyre valve cap',
    quantity: 1,
    minimum: 5,
    country: 'KSA',
    locationCode: 'B-07',
    itemCode: 'GC-VC-2',
  ),
];

/// Answers `inv_can` for the real Home reviewer check.
final class KeeperPermissionsRepo implements StoreItemRepository {
  KeeperPermissionsRepo({this.approver = false, this.fail = false});

  final bool approver;

  /// Flip to false to let a retry succeed.
  bool fail;

  @override
  Future<StoreItemPermissions> permissions() async {
    if (fail) throw StateError('offline');
    return StoreItemPermissions(
      canPropose: true,
      canTransfer: true,
      canApproveCorrections: approver,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Stops the physical inventory screen reaching a connectivity plugin.
void mockConnectivity() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (MethodCall call) async => <String>['wifi'],
    )
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (MethodCall call) async => null,
    );
}

HomeScreen keeperHome() => const HomeScreen(route: HomeRoute());

List<Override> keeperOverrides({
  AccessState access = keeper,
  bool approver = false,
  bool permissionsFail = false,
  bool accessFailed = false,
  KeeperPermissionsRepo? permissions,
}) {
  mockConnectivity();
  final DateTime now = DateTime(2026, 12, 1, 9, 30);
  final db = newMemoryDatabase();
  addTearDown(db.close);
  final WorkspaceContext workspace = WorkspaceContext(
    userId: 'user-1',
    role: access.role,
    effectivePermissions: access,
    countryScope: CountryScope.none,
    siteScope: SiteScope.none,
    legacySite: 'DEMO YARD',
    fullName: 'Store Keeper',
  );
  return <Override>[
    accessStateProvider.overrideWithValue(access),
    accessLoadFailedProvider.overrideWithValue(accessFailed),
    retryAccessLoadProvider.overrideWithValue(null),
    workspaceContextProvider.overrideWithValue(workspace),
    activeCountryProvider.overrideWithValue('KSA'),
    appDatabaseProvider.overrideWithValue(db),
    unreadNotificationsCountProvider.overrideWithValue(const AsyncData<int>(0)),
    homeHeaderClockProvider.overrideWithValue(() => now),
    homePendingSyncCountProvider.overrideWith((Ref ref) async => 0),
    homeLatestInspectionDraftProvider.overrideWith(
      (Ref ref) => Stream<InspectionDraftSummary?>.value(null),
    ),
    tyreAlertsProvider.overrideWith((Ref ref) async => const <TyreAlert>[]),
    homePendingInspectionApprovalsProvider.overrideWith(
      (Ref ref) async => const HomePendingApprovals(count: 0),
    ),
    myWorkClockProvider.overrideWithValue(() => now),
    myWorkSnapshotProvider.overrideWith(
      (Ref ref) async =>
          MyWorkSnapshot(items: const <MyWorkItem>[], loadedAt: now),
    ),
    homeRecentAssetsProvider
        .overrideWith((Ref ref) async => const <HomeRecentAsset>[]),
    stockItemsProvider.overrideWith((Ref ref) async => keeperRows),
    storeItemRepositoryProvider.overrideWithValue(
      permissions ??
          KeeperPermissionsRepo(approver: approver, fail: permissionsFail),
    ),
    // The screens the tiles open.
    openPhysicalSessionsProvider
        .overrideWith((Ref ref) async => const <PhysicalSession>[]),
    storeBrandsProvider.overrideWith((Ref ref) async => <String>[]),
    physicalCaptureOutboxProvider.overrideWithValue(
      PhysicalCaptureOutbox(
        FakeSecureStore(),
        readBytes: (String path) async => const PhotoMissing(),
      ),
    ),
    stockTransfersProvider
        .overrideWith((Ref ref) async => const <StockTransfer>[]),
    openCorrectionsProvider
        .overrideWith((Ref ref) async => const <StockCorrectionRequest>[]),
  ];
}
