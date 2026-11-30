import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/inventory/data/store_receipt_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/count_models.dart';
import 'package:tyre_pulse/features/inventory/domain/count_session.dart';
import 'package:tyre_pulse/features/inventory/domain/store_receipt.dart';
import 'package:tyre_pulse/features/inventory/domain/transfer_models.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/my_audits_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/store_receipt_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/transfers_screen.dart';

import 'shot_harness.dart';

final class _Receipts implements StoreReceiptRepository {
  @override
  Future<StoreReceiptBoard> board({String? search}) async =>
      const StoreReceiptBoard(
        lines: <OpenPoLine>[
          OpenPoLine(
            poLineId: 'pl-1',
            poNumber: 'PO-77',
            qtyOrdered: 10,
            qtyOpen: 6,
            site: 'NHC',
            supplier: 'Gulf Filters',
            itemCode: 'FLT-01',
            itemName: 'Oil filter element',
            uom: 'EA',
          ),
          OpenPoLine(
            poLineId: 'pl-2',
            poNumber: 'PO-81',
            qtyOrdered: 24,
            qtyOpen: 24,
            site: 'NHC',
            supplier: 'Tyre House',
            itemCode: 'TY-315',
            itemName: '315/80R22.5 drive tyre',
            uom: 'EA',
          ),
        ],
        locations: <ReceivingLocation>[
          ReceivingLocation(id: 'loc-1', code: 'WH1', site: 'NHC'),
        ],
        mine: <MyStoreReceipt>[
          MyStoreReceipt(
            id: 'r9',
            status: 'pending',
            poNumber: 'PO-70',
            itemCode: 'BLT-12',
            itemName: 'Fan belt',
            qtyReceived: 4,
            site: 'NHC',
          ),
          MyStoreReceipt(
            id: 'r8',
            status: 'approved',
            poNumber: 'PO-66',
            itemCode: 'GRS-1',
            itemName: 'Grease cartridge',
            qtyReceived: 12,
            site: 'NHC',
          ),
        ],
      );
  @override
  Future<void> uploadPhoto(String path, Uint8List bytes) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const WorkspaceContext _keeper = WorkspaceContext(
  userId: 'keeper-1',
  tenantId: 'org-1',
  role: UserRole.known(RoleId.storeKeeper),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.storeKeeper)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
);

void main() {
  setUpAll(loadShotFonts);

  testWidgets('inventory lists', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final List<Override> o = <Override>[
      workspaceContextProvider.overrideWithValue(_keeper),
      storeReceiptRepositoryProvider.overrideWithValue(_Receipts()),
      inventoryIdFactoryProvider.overrideWithValue(() => 'k'),
      inventoryOnlineCheckProvider.overrideWithValue(() async => true),
      myInventoryAuditsProvider.overrideWith(
        (Ref ref) async => <InventoryAuditSummary>[
          InventoryAuditSummary(
            id: 'a1',
            reference: 'AUD-7',
            status: 'assigned',
            auditType: 'cycle',
            site: 'NHC',
            dueAt: DateTime(2026, 12, 2),
            locationCount: 4,
          ),
          InventoryAuditSummary(
            id: 'a2',
            reference: 'AUD-9',
            status: 'in_progress',
            auditType: 'full',
            site: 'DIRIYAH-G1',
            dueAt: DateTime(2026, 11, 30),
            locationCount: 12,
          ),
        ],
      ),
      myCountDraftsProvider.overrideWith(
        (Ref ref) async => <String, CountSession>{},
      ),
      stockTransfersProvider.overrideWith(
        (Ref ref) async => <StockTransfer>[
          StockTransfer(
            id: 't1',
            reference: 'TRF-1',
            status: 'in_transit',
            fromLabel: 'WH-1',
            toLabel: 'NHC',
            dispatchedAt: DateTime(2026, 11, 28),
            lines: const <StockTransferLine>[
              StockTransferLine(
                id: 'l1',
                itemCode: 'FLT-01',
                description: 'Oil filter element',
                qtyDispatched: 6,
              ),
            ],
          ),
          StockTransfer(
            id: 't2',
            reference: 'TRF-2',
            status: 'completed',
            fromLabel: 'WH-2',
            toLabel: 'NHC',
            dispatchedAt: DateTime(2026, 11, 20),
          ),
        ],
      ),
    ];
    await shoot(
      tester,
      name: 'inventory_receipts',
      overrides: o,
      home: () => const StoreReceiptScreen(),
    );
    await shoot(
      tester,
      name: 'inventory_my_counts',
      overrides: o,
      home: () => const MyAuditsScreen(),
    );
    await shoot(
      tester,
      name: 'inventory_transfers',
      overrides: o,
      home: () => const TransfersScreen(),
    );
  });
}
