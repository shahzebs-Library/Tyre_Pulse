import 'package:flutter/material.dart';
// The count screen's "Finish counting" action: shown only while counting is
// open, refuses with unsent lines and offline, confirms first, and sends ONE
// idempotency key per confirmed press.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/secure_read.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/inventory/data/count_draft_store.dart';
import 'package:tyre_pulse/features/inventory/data/inventory_audit_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/count_models.dart';
import 'package:tyre_pulse/features/inventory/domain/count_session.dart';
import 'package:tyre_pulse/features/inventory/inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/blind_count_screen.dart';

import 'shot_harness.dart';

const WorkspaceContext _ctx = WorkspaceContext(
  userId: 'u1',
  role: UserRole.known(RoleId.admin),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.admin)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
);

final class _Store extends SecureKeyValueStore {
  final Map<String, String> values = <String, String>{};

  @override
  int get readFailureCount => 0;

  @override
  Future<SecureRead> read(String key) async {
    final String? v = values[key];
    return v == null ? const SecureRead.absent() : SecureRead.ok(v);
  }

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

final class _Repo implements InventoryAuditRepository {
  final List<(String, String)> calls = <(String, String)>[];

  @override
  Future<Object?> completeCounting({
    required String auditId,
    required String idempotencyKey,
  }) async {
    calls.add((auditId, idempotencyKey));
    return <String, Object?>{'status': 'counting_completed'};
  }

  @override
  Future<AuditCounterView> counterView(String auditId) =>
      throw UnimplementedError();

  @override
  Future<List<InventoryAuditSummary>> myAudits() async =>
      const <InventoryAuditSummary>[];

  @override
  Future<CountSubmitResult> submit({
    required String auditId,
    required List<CountLine> lines,
    required String deviceId,
  }) =>
      throw UnimplementedError();

  @override
  Future<String> uploadPhoto({
    required String auditId,
    required String clientUuid,
    required String localPath,
  }) =>
      throw UnimplementedError();
}

AuditCounterView _view() => const AuditCounterView(
      audit: InventoryAuditSummary(
        id: 'aud-1',
        reference: 'AUD-9',
        status: 'in_progress',
      ),
      locations: <AuditLocation>[
        AuditLocation(id: 'L1', code: 'A-01', name: 'Rack A bin 01'),
        AuditLocation(id: 'L2', code: 'A-02', name: 'Rack A bin 02'),
        AuditLocation(id: 'L3', code: 'B-01', name: 'Rack B bin 01'),
      ],
      prompts: <AuditItemPrompt>[
        AuditItemPrompt(
          locationId: 'L1',
          itemId: 'i1',
          itemCode: 'FLT-01',
          description: 'Oil filter element',
          uom: 'EA',
        ),
        AuditItemPrompt(
          locationId: 'L1',
          itemId: 'i2',
          itemCode: 'BLT-12',
          description: 'Fan belt',
          uom: 'EA',
        ),
      ],
    );

CountLine _line(String id, String loc, CountLineState state, num q) =>
    CountLine(
      clientUuid: id,
      locationId: loc,
      scannedCode: 'FLT-01',
      countedAt: DateTime.utc(2026, 11, 20, 9),
      countedQty: q,
      state: state,
    );

void main() {
  setUpAll(loadShotFonts);
  testWidgets('blind count', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final _Store store = _Store();
    await CountDraftStore(store).save(
      CountSession(
        auditId: 'aud-1',
        userId: 'u1',
        startedAt: DateTime.utc(2026, 11, 20),
        lines: <CountLine>[
          _line('c1', 'L1', CountLineState.draft, 6),
          _line('c2', 'L2', CountLineState.submitted, 2),
        ],
      ),
    );
    await shoot(
      tester,
      name: 'inventory_blind_count',
      size: const Size(390, 1100),
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(_ctx),
        countDraftStoreProvider.overrideWithValue(CountDraftStore(store)),
        inventoryAuditRepositoryProvider.overrideWithValue(_Repo()),
        inventoryOnlineCheckProvider.overrideWithValue(() async => true),
        inventoryIdFactoryProvider.overrideWithValue(() => 'k'),
        auditCounterViewProvider
            .overrideWith((Ref ref, String id) async => _view()),
      ],
      home: () => const BlindCountScreen(auditId: 'aud-1'),
    );
  });
}
